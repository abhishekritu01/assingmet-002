# frozen_string_literal: true

# Invoice Model
# 
# Represents an invoice (request for payment) that can receive multiple payments.
# All currency values are stored internally in cents/pennies but accept and
# display amounts in dollars for user interactions.
#
# Key Features:
# - Stores invoice_total in cents (integer) in the database
# - Accepts invoice_total in dollars during creation
# - Tracks multiple payments against the invoice
# - Calculates remaining balance in dollars
# - Supports partial payments
#
class Invoice < ApplicationRecord
  # Associations
  # Changed: Proper has_many association (was already correct, but ensuring it's explicit)
  has_many :payments, dependent: :destroy

  # Validations
  validates :invoice_total, presence: true, numericality: { greater_than: 0 }

  # Callbacks
  # Changed: Using before_validation instead of before_create to ensure conversion
  # happens before validation and can be used for both create and update operations
  # Fixed: Actually assigns the converted value (was missing self.invoice_total = ...)
  before_validation :convert_invoice_total_to_cents, if: :invoice_total_changed?

  # Public Methods

  # Returns true if the invoice is fully paid, false otherwise
  # Fixed: Logic was inverted - was returning true when amount_owed != 0
  # Now correctly returns true when amount_owed == 0 (or less, to handle overpayments)
  def fully_paid?
    amount_owed <= 0
  end

  # Returns the remaining amount owed in dollars (as a float)
  # Fixed: Was using payments.sum(:amount_paid) but payments have :amount field
  # Fixed: Was returning cents, now converts to dollars
  # Fixed: Handles nil invoice_total gracefully
  def amount_owed
    return 0.0 if invoice_total.nil?

    total_paid = payments.sum(:amount) || 0
    remaining_cents = invoice_total - total_paid
    remaining_cents / 100.0
  end

  # Records a payment against this invoice
  #
  # @param amount_in_dollars [Float, BigDecimal] Payment amount in dollars
  # @param payment_method_symbol [Symbol] Payment method (:cash, :check, or :charge)
  # @return [Payment] The created payment record
  # @raise [ActiveRecord::RecordInvalid] If payment is invalid
  #
  # Fixed: Parameter name changed from amount_paid to amount_in_dollars for clarity
  # Fixed: Parameter name changed from payment_method to payment_method_symbol for clarity
  # Fixed: Now properly handles errors and returns the payment object
  def record_payment(amount_in_dollars, payment_method_symbol)
    # Validate amount is positive
    raise ArgumentError, "Payment amount must be greater than 0" if amount_in_dollars <= 0

    # Validate payment method
    unless [:cash, :check, :charge].include?(payment_method_symbol)
      raise ArgumentError, "Invalid payment method. Must be :cash, :check, or :charge"
    end

    # Convert dollars to cents and create payment
    amount_in_cents = (amount_in_dollars * 100).to_i
    payments.create!(
      amount: amount_in_cents,
      raw_payment_method: payment_method_symbol
    )
  end

  # Returns the invoice total in dollars (for display purposes)
  # Added: Convenience method to get invoice total in dollars
  def invoice_total_in_dollars
    return 0.0 if invoice_total.nil?
    invoice_total / 100.0
  end

  # Returns the total amount paid in dollars
  # Added: Convenience method to get total paid in dollars
  def total_paid_in_dollars
    payments.sum(:amount) / 100.0
  end

  private

  # Converts invoice_total from dollars to cents before saving
  # Fixed: Now actually assigns the converted value
  # Changed: Only converts if invoice_total is a Float/BigDecimal (dollar value)
  # If it's already an integer, assumes it's already in cents
  def convert_invoice_total_to_cents
    return if invoice_total.nil?

    # If invoice_total is already an integer, assume it's already in cents
    # This allows flexibility for testing or direct database operations
    if invoice_total.is_a?(Integer)
      self.invoice_total = invoice_total
    else
      # Convert dollars to cents and round to avoid floating point issues
      self.invoice_total = (invoice_total * 100).round.to_i
    end
  end
end

