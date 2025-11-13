# frozen_string_literal: true

# Test Script for Invoice and Payment Models
# 
# This script tests the refactored models to ensure they work correctly.
# 
# To run this in a Rails environment:
#   1. Make sure you're in a Rails application directory
#   2. Run: rails runner test_models.rb
#
# Or copy the test code into Rails console:
#   rails console
#   (then paste the test code)

puts "=" * 80
puts "Testing Invoice and Payment Models"
puts "=" * 80
puts

# Test 1: Create an invoice
puts "Test 1: Creating an invoice for $200.00"
invoice = Invoice.create(invoice_total: 200.00)

if invoice.persisted?
  puts "✓ Invoice created successfully"
  puts "  - ID: #{invoice.id}"
  puts "  - Invoice total (cents): #{invoice.invoice_total}"
  puts "  - Invoice total (dollars): $#{invoice.invoice_total_in_dollars}"
  
  if invoice.invoice_total == 20000
    puts "  ✓ Dollar-to-cents conversion working correctly"
  else
    puts "  ✗ ERROR: Expected 20000 cents, got #{invoice.invoice_total}"
  end
else
  puts "✗ ERROR: Invoice creation failed"
  puts "  Errors: #{invoice.errors.full_messages.join(', ')}"
  exit 1
end
puts

# Test 2: Check initial invoice status
puts "Test 2: Checking initial invoice status"
amount_owed = invoice.amount_owed
fully_paid = invoice.fully_paid?

puts "  - Amount owed: $#{amount_owed}"
puts "  - Fully paid?: #{fully_paid}"

if amount_owed == 200.0
  puts "  ✓ Amount owed calculation correct"
else
  puts "  ✗ ERROR: Expected $200.0, got $#{amount_owed}"
end

if fully_paid == false
  puts "  ✓ fully_paid? returns false for unpaid invoice"
else
  puts "  ✗ ERROR: Expected false, got #{fully_paid}"
end
puts

# Test 3: Record a payment
puts "Test 3: Recording a payment of $100.00 via charge"
begin
  payment1 = invoice.record_payment(100.00, :charge)
  
  if payment1.persisted?
    puts "  ✓ Payment created successfully"
    puts "    - ID: #{payment1.id}"
    puts "    - Amount (cents): #{payment1.amount}"
    puts "    - Amount (dollars): $#{payment1.amount_in_dollars}"
    puts "    - Payment method: #{payment1.payment_method}"
    
    if payment1.amount == 10000
      puts "    ✓ Dollar-to-cents conversion working"
    else
      puts "    ✗ ERROR: Expected 10000 cents, got #{payment1.amount}"
    end
    
    if payment1.payment_method == :charge
      puts "    ✓ Payment method conversion working"
    else
      puts "    ✗ ERROR: Expected :charge, got #{payment1.payment_method}"
    end
  else
    puts "  ✗ ERROR: Payment creation failed"
    puts "    Errors: #{payment1.errors.full_messages.join(', ')}"
  end
rescue => e
  puts "  ✗ ERROR: #{e.class}: #{e.message}"
end
puts

# Test 4: Check updated invoice status
puts "Test 4: Checking invoice status after payment"
amount_owed = invoice.reload.amount_owed
fully_paid = invoice.fully_paid?

puts "  - Amount owed: $#{amount_owed}"
puts "  - Fully paid?: #{fully_paid}"

if amount_owed == 100.0
  puts "  ✓ Amount owed calculation correct after payment"
else
  puts "  ✗ ERROR: Expected $100.0, got $#{amount_owed}"
end

if fully_paid == false
  puts "  ✓ fully_paid? returns false for partially paid invoice"
else
  puts "  ✗ ERROR: Expected false, got #{fully_paid}"
end
puts

# Test 5: Record another payment
puts "Test 5: Recording another payment of $50.00 via check"
begin
  payment2 = invoice.record_payment(50.00, :check)
  
  if payment2.persisted? && payment2.payment_method == :check
    puts "  ✓ Payment created with correct method"
  else
    puts "  ✗ ERROR: Payment creation or method failed"
  end
rescue => e
  puts "  ✗ ERROR: #{e.class}: #{e.message}"
end
puts

# Test 6: Record final payment
puts "Test 6: Recording final payment of $50.00 via cash"
begin
  payment3 = invoice.record_payment(50.00, :cash)
  
  if payment3.persisted? && payment3.payment_method == :cash
    puts "  ✓ Payment created with correct method"
  else
    puts "  ✗ ERROR: Payment creation or method failed"
  end
rescue => e
  puts "  ✗ ERROR: #{e.class}: #{e.message}"
end
puts

# Test 7: Verify invoice is fully paid
puts "Test 7: Verifying invoice is fully paid"
invoice.reload
amount_owed = invoice.amount_owed
fully_paid = invoice.fully_paid?
total_paid = invoice.total_paid_in_dollars

puts "  - Amount owed: $#{amount_owed}"
puts "  - Fully paid?: #{fully_paid}"
puts "  - Total paid: $#{total_paid}"

if amount_owed == 0.0
  puts "  ✓ Amount owed is $0.0"
else
  puts "  ✗ ERROR: Expected $0.0, got $#{amount_owed}"
end

if fully_paid == true
  puts "  ✓ fully_paid? returns true for fully paid invoice"
else
  puts "  ✗ ERROR: Expected true, got #{fully_paid}"
end

if total_paid == 200.0
  puts "  ✓ Total paid calculation correct"
else
  puts "  ✗ ERROR: Expected $200.0, got $#{total_paid}"
end
puts

# Test 8: Test error handling - invalid payment amount
puts "Test 8: Testing error handling - invalid payment amount"
begin
  invoice.record_payment(-10.00, :cash)
  puts "  ✗ ERROR: Should have raised ArgumentError for negative amount"
rescue ArgumentError => e
  if e.message.include?("must be greater than 0")
    puts "  ✓ Correctly raises ArgumentError for negative amount"
  else
    puts "  ✗ ERROR: Wrong error message: #{e.message}"
  end
rescue => e
  puts "  ✗ ERROR: Wrong exception type: #{e.class}"
end
puts

# Test 9: Test error handling - invalid payment method
puts "Test 9: Testing error handling - invalid payment method"
begin
  invoice.record_payment(100.00, :invalid_method)
  puts "  ✗ ERROR: Should have raised ArgumentError for invalid method"
rescue ArgumentError => e
  if e.message.include?("Invalid payment method")
    puts "  ✓ Correctly raises ArgumentError for invalid payment method"
  else
    puts "  ✗ ERROR: Wrong error message: #{e.message}"
  end
rescue => e
  puts "  ✗ ERROR: Wrong exception type: #{e.class}"
end
puts

# Test 10: Test associations
puts "Test 10: Testing associations"
invoice.reload
payment_count = invoice.payments.count

puts "  - Invoice has #{payment_count} payments"

if payment_count == 3
  puts "  ✓ Association working correctly"
else
  puts "  ✗ ERROR: Expected 3 payments, got #{payment_count}"
end

# Test that payments belong to invoice
invoice.payments.each do |payment|
  if payment.invoice_id == invoice.id
    puts "  ✓ Payment ##{payment.id} correctly belongs to invoice"
  else
    puts "  ✗ ERROR: Payment ##{payment.id} has wrong invoice_id"
  end
end
puts

# Test 11: Test all payment methods
puts "Test 11: Testing all payment methods"
new_invoice = Invoice.create(invoice_total: 30.00)

[:cash, :check, :charge].each do |method|
  payment = new_invoice.record_payment(10.00, method)
  if payment.payment_method == method
    puts "  ✓ Payment method #{method} working correctly"
  else
    puts "  ✗ ERROR: Payment method #{method} failed"
  end
end
puts

# Summary
puts "=" * 80
puts "Test Summary"
puts "=" * 80
puts "All tests completed!"
puts
puts "To verify manually in Rails console:"
puts "  rails console"
puts "  invoice = Invoice.create(invoice_total: 200.00)"
puts "  invoice.record_payment(100.00, :charge)"
puts "  invoice.amount_owed  # Should return 100.0"
puts "  invoice.fully_paid?  # Should return false"
puts "  invoice.record_payment(100.00, :cash)"
puts "  invoice.fully_paid?  # Should return true"
puts "=" * 80

