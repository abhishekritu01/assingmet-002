# How to Test the Invoice and Payment Models

This guide explains multiple ways to test and verify that the refactored models are working correctly.

## Option 1: Using Rails Console (Recommended)

This is the easiest way to test if you have a Rails application set up.

### Step 1: Set up the database (if not already done)

```bash
# Create the database
rails db:create

# Run migrations
rails db:migrate
```

### Step 2: Open Rails console

```bash
rails console
# or
rails c
```

### Step 3: Run test commands

Copy and paste these commands one by one into the console:

```ruby
# Create an invoice
invoice = Invoice.create(invoice_total: 200.00)

# Check it was created correctly
invoice.invoice_total  # Should return 20000 (cents)
invoice.invoice_total_in_dollars  # Should return 200.0

# Check initial status
invoice.amount_owed  # Should return 200.0
invoice.fully_paid?  # Should return false

# Record a payment
payment1 = invoice.record_payment(100.00, :charge)
payment1.amount_in_dollars  # Should return 100.0
payment1.payment_method  # Should return :charge

# Check updated status
invoice.reload
invoice.amount_owed  # Should return 100.0
invoice.fully_paid?  # Should return false

# Record another payment
invoice.record_payment(50.00, :check)
invoice.record_payment(50.00, :cash)

# Check final status
invoice.reload
invoice.amount_owed  # Should return 0.0
invoice.fully_paid?  # Should return true
invoice.total_paid_in_dollars  # Should return 200.0

# Test error handling
begin
  invoice.record_payment(-10.00, :cash)
rescue ArgumentError => e
  puts e.message  # Should show error about amount
end

begin
  invoice.record_payment(100.00, :invalid)
rescue ArgumentError => e
  puts e.message  # Should show error about payment method
end
```

## Option 2: Using Rails Runner

If you have a Rails application, you can run the test script:

```bash
rails runner test_models.rb
```

This will run all automated tests and show you the results.

## Option 3: Manual Testing in Rails Console (Quick Check)

Quick 5-minute test to verify everything works:

```ruby
# In Rails console (rails c)

# 1. Create invoice
invoice = Invoice.create(invoice_total: 500.00)
puts "Created invoice: $#{invoice.invoice_total_in_dollars}"
puts "Amount owed: $#{invoice.amount_owed}"
puts "Fully paid? #{invoice.fully_paid?}"

# 2. Make payments
invoice.record_payment(200.00, :charge)
invoice.record_payment(150.00, :check)
invoice.record_payment(150.00, :cash)

# 3. Check final status
invoice.reload
puts "\nAfter payments:"
puts "Amount owed: $#{invoice.amount_owed}"
puts "Fully paid? #{invoice.fully_paid?}"
puts "Total paid: $#{invoice.total_paid_in_dollars}"

# 4. Verify payments
puts "\nPayments:"
invoice.payments.each do |p|
  puts "  - $#{p.amount_in_dollars} via #{p.payment_method}"
end
```

Expected output:
```
Created invoice: $500.0
Amount owed: $500.0
Fully paid? false

After payments:
Amount owed: $0.0
Fully paid? true
Total paid: $500.0

Payments:
  - $200.0 via charge
  - $150.0 via check
  - $150.0 via cash
```

## Option 4: Create a Simple Test File

Create a file `quick_test.rb` in your project root:

```ruby
# quick_test.rb
require_relative 'config/environment'

invoice = Invoice.create(invoice_total: 100.00)
puts "✓ Invoice created: $#{invoice.invoice_total_in_dollars}"

invoice.record_payment(50.00, :cash)
puts "✓ Payment recorded"

invoice.reload
puts "✓ Amount owed: $#{invoice.amount_owed}"
puts "✓ Fully paid? #{invoice.fully_paid?}"

invoice.record_payment(50.00, :check)
invoice.reload
puts "✓ Fully paid? #{invoice.fully_paid?}"
```

Then run:
```bash
rails runner quick_test.rb
```

## Option 5: Using RSpec (If you have RSpec installed)

If your Rails app uses RSpec, you can create a spec file:

```ruby
# spec/models/invoice_spec.rb
require 'rails_helper'

RSpec.describe Invoice, type: :model do
  describe '#fully_paid?' do
    it 'returns false for unpaid invoice' do
      invoice = Invoice.create(invoice_total: 100.00)
      expect(invoice.fully_paid?).to be false
    end

    it 'returns true for fully paid invoice' do
      invoice = Invoice.create(invoice_total: 100.00)
      invoice.record_payment(100.00, :cash)
      invoice.reload
      expect(invoice.fully_paid?).to be true
    end
  end

  describe '#amount_owed' do
    it 'calculates remaining balance correctly' do
      invoice = Invoice.create(invoice_total: 200.00)
      invoice.record_payment(50.00, :check)
      invoice.reload
      expect(invoice.amount_owed).to eq(150.0)
    end
  end

  describe '#record_payment' do
    it 'creates a payment with correct amount' do
      invoice = Invoice.create(invoice_total: 100.00)
      payment = invoice.record_payment(50.00, :charge)
      expect(payment.amount).to eq(5000)  # 50.00 * 100
      expect(payment.payment_method).to eq(:charge)
    end
  end
end
```

Then run:
```bash
rspec spec/models/invoice_spec.rb
```

## What to Look For (Success Indicators)

✅ **Invoice Creation:**
- `invoice.invoice_total` returns integer in cents (e.g., 20000 for $200.00)
- `invoice.invoice_total_in_dollars` returns float in dollars (e.g., 200.0)

✅ **Initial Status:**
- `invoice.amount_owed` returns the full invoice amount in dollars
- `invoice.fully_paid?` returns `false` for new invoices

✅ **Payment Recording:**
- `record_payment` creates a payment successfully
- Payment amount is stored in cents
- Payment method is correctly converted from symbol to ID

✅ **Status Updates:**
- `amount_owed` decreases after each payment
- `fully_paid?` returns `true` when balance is $0.00
- `total_paid_in_dollars` shows sum of all payments

✅ **Error Handling:**
- Negative amounts raise `ArgumentError`
- Invalid payment methods raise `ArgumentError`
- Validation errors are shown clearly

✅ **Associations:**
- `invoice.payments` returns all payments for the invoice
- `payment.invoice` returns the associated invoice

## Troubleshooting

### "uninitialized constant Invoice"
- Make sure you're in a Rails application directory
- Run `rails console` from the project root
- Check that `app/models/invoice.rb` exists

### "Table 'invoices' doesn't exist"
- Run migrations: `rails db:migrate`
- Check that migration files exist in `db/migrate/`

### "NoMethodError: undefined method"
- Make sure you've restarted Rails console after creating/editing models
- Exit and restart: `exit` then `rails console`

### Database connection errors
- Check `config/database.yml` is configured
- Run `rails db:create` if database doesn't exist

## Quick Verification Checklist

- [ ] Can create an invoice with dollar amount
- [ ] Invoice total is stored in cents
- [ ] `amount_owed` returns correct dollar amount
- [ ] `fully_paid?` returns false for unpaid invoice
- [ ] Can record a payment
- [ ] Payment amount is stored in cents
- [ ] Payment method is correctly stored and retrieved
- [ ] `amount_owed` decreases after payment
- [ ] `fully_paid?` returns true when balance is $0
- [ ] Error handling works for invalid inputs
- [ ] Associations work (invoice.payments, payment.invoice)

If all items are checked, your models are working correctly! 🎉

