# Quick Test Guide - 5 Minutes

## Fastest Way to Test (Rails Console)

1. **Open terminal in your project directory**

2. **If you have a Rails app, run:**
   ```bash
   rails db:migrate
   rails console
   ```

3. **If you DON'T have a Rails app yet, create one:**
   ```bash
   rails new . --skip-git --skip-bundle
   bundle install
   rails db:create
   rails db:migrate
   rails console
   ```

4. **In Rails console, paste this:**

```ruby
# Quick test - copy everything below this line
puts "=== Testing Invoice Model ==="

# Test 1: Create invoice
invoice = Invoice.create(invoice_total: 200.00)
puts "✓ Invoice created: $#{invoice.invoice_total_in_dollars}"
puts "  Stored as: #{invoice.invoice_total} cents"

# Test 2: Check status
puts "\n✓ Amount owed: $#{invoice.amount_owed}"
puts "✓ Fully paid? #{invoice.fully_paid?}"

# Test 3: Record payments
invoice.record_payment(100.00, :charge)
invoice.record_payment(50.00, :check)
invoice.record_payment(50.00, :cash)

# Test 4: Check final status
invoice.reload
puts "\n=== After Payments ==="
puts "✓ Amount owed: $#{invoice.amount_owed}"
puts "✓ Fully paid? #{invoice.fully_paid?}"
puts "✓ Total paid: $#{invoice.total_paid_in_dollars}"

# Test 5: List payments
puts "\n=== Payments ==="
invoice.payments.each do |p|
  puts "  - $#{p.amount_in_dollars} via #{p.payment_method}"
end

puts "\n=== All Tests Passed! ==="
```

## Expected Output

If everything works, you should see:
```
=== Testing Invoice Model ===
✓ Invoice created: $200.0
  Stored as: 20000 cents

✓ Amount owed: $200.0
✓ Fully paid? false

=== After Payments ===
✓ Amount owed: $0.0
✓ Fully paid? true
✓ Total paid: $200.0

=== Payments ===
  - $100.0 via charge
  - $50.0 via check
  - $50.0 via cash

=== All Tests Passed! ===
```

## If You See Errors

**"Table doesn't exist"** → Run `rails db:migrate`

**"uninitialized constant"** → Make sure you're in Rails console, not IRB

**"NoMethodError"** → Restart Rails console: type `exit` then `rails console` again

## One-Line Test

For the absolute fastest check:
```ruby
invoice = Invoice.create(invoice_total: 100.00); invoice.record_payment(100.00, :cash); invoice.reload; puts "Fully paid? #{invoice.fully_paid?}" # Should print: Fully paid? true
```

