# frozen_string_literal: true

# Usage Examples for Invoice and Payment Models
# 
# This file demonstrates how to use the refactored Invoice and Payment models
# in a Rails 7 application. Copy and paste these examples into your Rails console
# or use them as reference in your application code.

# ============================================================================
# BASIC INVOICE CREATION
# ============================================================================

# Create an invoice for $200.00
# Note: The model accepts dollars but stores in cents automatically
invoice = Invoice.create(invoice_total: 200.00)

# Verify the conversion
puts "Invoice total in cents: #{invoice.invoice_total}"  # => 20000
puts "Invoice total in dollars: #{invoice.invoice_total_in_dollars}"  # => 200.0

# ============================================================================
# CHECKING INVOICE STATUS
# ============================================================================

# Check initial status
puts "Amount owed: $#{invoice.amount_owed}"  # => $200.0
puts "Fully paid? #{invoice.fully_paid?}"  # => false

# ============================================================================
# RECORDING PAYMENTS
# ============================================================================

# Record a payment of $100.00 via credit card
payment1 = invoice.record_payment(100.00, :charge)
puts "Payment 1 created: $#{payment1.amount_in_dollars} via #{payment1.payment_method}"

# Record another payment of $50.00 via check
payment2 = invoice.record_payment(50.00, :check)
puts "Payment 2 created: $#{payment2.amount_in_dollars} via #{payment2.payment_method}"

# Record final payment of $50.00 via cash
payment3 = invoice.record_payment(50.00, :cash)
puts "Payment 3 created: $#{payment3.amount_in_dollars} via #{payment3.payment_method}"

# ============================================================================
# CHECKING UPDATED STATUS
# ============================================================================

# Check updated status
puts "Amount owed: $#{invoice.amount_owed}"  # => $0.0
puts "Fully paid? #{invoice.fully_paid?}"  # => true
puts "Total paid: $#{invoice.total_paid_in_dollars}"  # => $200.0

# ============================================================================
# PARTIAL PAYMENTS EXAMPLE
# ============================================================================

# Create a new invoice for $500.00
invoice2 = Invoice.create(invoice_total: 500.00)

# Make partial payments
invoice2.record_payment(200.00, :charge)
puts "After first payment: $#{invoice2.amount_owed} owed"  # => $300.0

invoice2.record_payment(150.00, :check)
puts "After second payment: $#{invoice2.amount_owed} owed"  # => $150.0

invoice2.record_payment(150.00, :cash)
puts "After final payment: $#{invoice2.amount_owed} owed"  # => $0.0
puts "Fully paid? #{invoice2.fully_paid?}"  # => true

# ============================================================================
# WORKING WITH PAYMENTS
# ============================================================================

# Get all payments for an invoice
payments = invoice.payments
puts "Total payments: #{payments.count}"

# Iterate through payments
payments.each do |payment|
  puts "  - $#{payment.amount_in_dollars} via #{payment.payment_method} on #{payment.created_at}"
end

# ============================================================================
# ERROR HANDLING EXAMPLES
# ============================================================================

# Invalid payment amount (negative)
begin
  invoice.record_payment(-10.00, :cash)
rescue ArgumentError => e
  puts "Error: #{e.message}"  # => "Payment amount must be greater than 0"
end

# Invalid payment method
begin
  invoice.record_payment(100.00, :invalid_method)
rescue ArgumentError => e
  puts "Error: #{e.message}"  # => "Invalid payment method. Must be :cash, :check, or :charge"
end

# Invalid payment via direct creation (validation errors)
begin
  payment = invoice.payments.create!(
    amount: -100,
    raw_payment_method: :cash
  )
rescue ActiveRecord::RecordInvalid => e
  puts "Validation error: #{e.message}"
end

# ============================================================================
# ADVANCED USAGE
# ============================================================================

# Create invoice with multiple payments in sequence
invoice3 = Invoice.create(invoice_total: 1000.00)

# Record multiple payments
[100.00, 200.00, 300.00, 400.00].each_with_index do |amount, index|
  methods = [:cash, :check, :charge]
  invoice3.record_payment(amount, methods[index % 3])
  puts "Payment #{index + 1}: $#{amount} - Remaining: $#{invoice3.amount_owed}"
end

# Final check
puts "\nFinal Status:"
puts "  Invoice Total: $#{invoice3.invoice_total_in_dollars}"
puts "  Total Paid: $#{invoice3.total_paid_in_dollars}"
puts "  Amount Owed: $#{invoice3.amount_owed}"
puts "  Fully Paid: #{invoice3.fully_paid?}"

# ============================================================================
# QUERYING PAYMENTS
# ============================================================================

# Find all payments by method
cash_payments = Payment.where(payment_method_id: Payment::PAYMENT_METHODS[:cash])
puts "Cash payments: #{cash_payments.count}"

# Find payments for a specific invoice
invoice_payments = invoice.payments.order(created_at: :desc)
puts "Payments for invoice ##{invoice.id}: #{invoice_payments.count}"

# ============================================================================
# NOTES
# ============================================================================

# 1. All amounts are stored in cents (integers) in the database
# 2. All user-facing methods return dollar amounts (floats)
# 3. Payment methods are stored as integer IDs but accessed as symbols
# 4. The system automatically handles dollar-to-cent conversions
# 5. All validations ensure data integrity

