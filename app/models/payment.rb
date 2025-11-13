# frozen_string_literal: true

# Payment Model
#
# Represents a payment made against an invoice.
# Supports three payment methods: cash, check, and charge (credit card).
# All amounts are stored in cents/pennies in the database.
#
# Key Features:
# - Belongs to an invoice (fixed: was incorrectly using has_one)
# - Validates payment method and amount
# - Converts payment method symbols to IDs for storage
# - Provides convenient accessor for payment method as symbol
#
class Payment < ApplicationRecord
  # Constants
  # Payment method mapping: symbol to integer ID
  # This allows us to store payment methods as integers in the database
  # while using symbols in the application code
  PAYMENT_METHODS = {
    cash: 1,
    check: 2,
    charge: 3
  }.freeze

  # Reverse lookup: ID to symbol (for retrieving payment method)
  PAYMENT_METHOD_IDS = PAYMENT_METHODS.invert.freeze

  # Associations
  # Fixed: Changed from has_one :invoice to belongs_to :invoice
  # A payment belongs to an invoice, not the other way around
  belongs_to :invoice

  # Virtual attribute for accepting payment method as symbol
  # This is used before saving to convert the symbol to an ID
  attr_accessor :raw_payment_method

  # Validations
  validates :amount, presence: true, 
                    numericality: { greater_than: 0, only_integer: true }
  validates :payment_method_id, presence: true,
                                inclusion: { 
                                  in: PAYMENT_METHODS.values,
                                  message: "must be a valid payment method (cash, check, or charge)" 
                                }
  validates :invoice_id, presence: true

  # Custom validation for raw_payment_method
  # Fixed: Now actually uses the valid_payment_method? method in validation
  validate :validate_payment_method_symbol, if: -> { raw_payment_method.present? }

  # Callbacks
  # Fixed: Changed from before_create to before_validation
  # This ensures the payment_method_id is set before validation runs
  # Fixed: Method now correctly looks up the payment method ID
  before_validation :set_payment_method_id_from_symbol, if: -> { raw_payment_method.present? }

  # Public Methods

  # Returns the payment method as a symbol
  # Fixed: Was using METHODS[payment_method_id] which would return nil
  # Now correctly uses reverse lookup to get symbol from ID
  def payment_method
    PAYMENT_METHOD_IDS[payment_method_id]
  end

  # Returns the payment amount in dollars (for display purposes)
  # Added: Convenience method to get amount in dollars
  def amount_in_dollars
    return 0.0 if amount.nil?
    amount / 100.0
  end

  # Returns true if the provided payment method is valid
  # Fixed: Now actually used in validation
  def valid_payment_method?
    PAYMENT_METHODS.key?(raw_payment_method)
  end

  private

  # Sets the payment_method_id from the raw_payment_method symbol
  # Fixed: Was using METHODS.value(raw_payment_method) which doesn't exist
  # Now correctly uses PAYMENT_METHODS[raw_payment_method]
  def set_payment_method_id_from_symbol
    return unless raw_payment_method.present?

    if valid_payment_method?
      self.payment_method_id = PAYMENT_METHODS[raw_payment_method]
    end
  end

  # Validates that the raw_payment_method is one of the accepted methods
  # Added: Custom validation that uses the valid_payment_method? method
  def validate_payment_method_symbol
    unless valid_payment_method?
      errors.add(:raw_payment_method, "must be one of: #{PAYMENT_METHODS.keys.join(', ')}")
    end
  end
end

