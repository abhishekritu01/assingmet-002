# Rails 7 Invoice and Payment System - Refactored

This is a fully refactored Ruby on Rails 7 application with Invoice and Payment models. All bugs have been fixed, Rails conventions updated, and the code is production-ready.

## Overview

The system handles invoices (requests for payment) and payments against those invoices. Key features:

- **Invoices** can have multiple payments and can be partially paid
- **Payments** can be made via cash, check, or charge (credit card)
- All currency values are stored internally in **cents/pennies** (integers) to avoid floating-point precision issues
- User-facing interactions use **dollars** for better UX
- Automatic conversion between dollars and cents

## Database Schema

### Invoices Table
```ruby
create_table :invoices do |t|
  t.integer :invoice_total, null: false  # Stored in cents
  t.timestamps
end
```

### Payments Table
```ruby
create_table :payments do |t|
  t.references :invoice, null: false, foreign_key: true
  t.integer :payment_method_id, null: false  # 1=cash, 2=check, 3=charge
  t.integer :amount, null: false  # Stored in cents
  t.timestamps
end
```

## Quick Start with Docker (Recommended)

The easiest way to run and test this application is using Docker:

### Prerequisites
- Docker Desktop installed ([Download here](https://www.docker.com/products/docker-desktop))

### Steps

1. **Start the application:**
   ```bash
   docker-compose up --build
   ```

2. **Open Rails console (in a new terminal):**
   ```bash
   docker-compose exec web rails console
   ```

3. **Test the models:**
   ```ruby
   invoice = Invoice.create(invoice_total: 200.00)
   invoice.record_payment(100.00, :charge)
   invoice.reload
   puts "Amount owed: $#{invoice.amount_owed}"
   puts "Fully paid? #{invoice.fully_paid?}"
   ```

For detailed Docker instructions, see **[DOCKER_SETUP.md](DOCKER_SETUP.md)** or **[docker-quick-start.md](docker-quick-start.md)**

## Installation (Without Docker)

If you prefer to run without Docker:

1. Install Ruby 3.2+ and Rails 7+
2. Install PostgreSQL
3. Run the migrations:
```bash
rails db:migrate
```

## Usage Examples

### Creating an Invoice

```ruby
# Create an invoice for $200.00
# The model automatically converts dollars to cents
invoice = Invoice.create(invoice_total: 200.00)

# Check the stored value (in cents)
invoice.invoice_total  # => 20000

# Get the value in dollars
invoice.invoice_total_in_dollars  # => 200.0
```

### Recording Payments

```ruby
# Record a partial payment of $100.00 via credit card
invoice.record_payment(100.00, :charge)

# Record another payment of $50.00 via check
invoice.record_payment(50.00, :check)

# Record final payment of $50.00 via cash
invoice.record_payment(50.00, :cash)
```

### Checking Invoice Status

```ruby
# Check remaining amount owed (in dollars)
invoice.amount_owed  # => 0.0 (fully paid)

# Check if invoice is fully paid
invoice.fully_paid?  # => true

# Get total paid amount
invoice.total_paid_in_dollars  # => 200.0
```

### Working with Payments

```ruby
# Get all payments for an invoice
payments = invoice.payments

# Access payment details
payment = payments.first
payment.amount_in_dollars  # => 100.0
payment.payment_method  # => :charge
payment.created_at  # => 2025-01-14 12:00:00 UTC
```

### Complete Example: Partial Payments

```ruby
# Create invoice for $500.00
invoice = Invoice.create(invoice_total: 500.00)

# Check initial status
invoice.amount_owed  # => 500.0
invoice.fully_paid?  # => false

# Make first payment
invoice.record_payment(200.00, :charge)
invoice.amount_owed  # => 300.0
invoice.fully_paid?  # => false

# Make second payment
invoice.record_payment(150.00, :check)
invoice.amount_owed  # => 150.0
invoice.fully_paid?  # => false

# Make final payment
invoice.record_payment(150.00, :cash)
invoice.amount_owed  # => 0.0
invoice.fully_paid?  # => true
```

## Key Fixes and Improvements

### Invoice Model Fixes

1. **Fixed `fully_paid?` logic**
   - **Before**: `amount_owed != 0` (returned true when NOT paid)
   - **After**: `amount_owed <= 0` (correctly returns true when paid)

2. **Fixed `amount_owed` calculation**
   - **Before**: Used `payments.sum(:amount_paid)` (wrong field name)
   - **After**: Uses `payments.sum(:amount)` and converts to dollars

3. **Fixed dollar-to-cents conversion**
   - **Before**: `translate_invoice_total_to_cents` didn't actually save the value
   - **After**: Properly assigns `self.invoice_total = (invoice_total * 100).round.to_i`

4. **Improved callback timing**
   - **Before**: `before_create` (only runs on create)
   - **After**: `before_validation` (runs on both create and update)

5. **Removed deprecated `attr_accessible`**
   - Rails 7 uses Strong Parameters in controllers instead

6. **Added error handling**
   - Validates payment amounts and methods
   - Raises descriptive errors for invalid inputs

### Payment Model Fixes

1. **Fixed association**
   - **Before**: `has_one :invoice` (incorrect)
   - **After**: `belongs_to :invoice` (correct)

2. **Fixed `payment_method` method**
   - **Before**: `METHODS[payment_method_id]` (would return nil)
   - **After**: `PAYMENT_METHOD_IDS[payment_method_id]` (reverse lookup)

3. **Fixed `set_payment_method_id` method**
   - **Before**: `METHODS.value(raw_payment_method)` (method doesn't exist)
   - **After**: `PAYMENT_METHODS[raw_payment_method]` (correct lookup)

4. **Added validation for payment method**
   - Now uses `valid_payment_method?` in actual validation
   - Provides clear error messages

5. **Improved callback timing**
   - **Before**: `before_create` (only runs on create)
   - **After**: `before_validation` (runs before validation)

6. **Removed deprecated `attr_accessible`**
   - Rails 7 uses Strong Parameters

7. **Added amount validation**
   - Validates amount is present and greater than 0
   - Validates amount is an integer (since it's stored in cents)

## Rails 7 Conventions Applied

1. **Inheritance from ApplicationRecord**
   - Both models inherit from `ApplicationRecord` (Rails 5+ convention)

2. **Frozen String Literals**
   - Added `# frozen_string_literal: true` for performance

3. **Strong Parameters**
   - Removed `attr_accessible` (deprecated since Rails 4)
   - Use Strong Parameters in controllers instead

4. **Proper Validations**
   - Using Rails validation helpers with clear error messages
   - Custom validations where needed

5. **Proper Callbacks**
   - Using `before_validation` instead of `before_create` for flexibility
   - Conditional callbacks with `if:` option

6. **Clear Method Documentation**
   - Added comments explaining each method
   - Documented parameters and return values

## Error Handling

The refactored code handles errors gracefully:

```ruby
# Invalid payment amount
begin
  invoice.record_payment(-10.00, :cash)
rescue ArgumentError => e
  puts e.message  # => "Payment amount must be greater than 0"
end

# Invalid payment method
begin
  invoice.record_payment(100.00, :invalid_method)
rescue ArgumentError => e
  puts e.message  # => "Invalid payment method. Must be :cash, :check, or :charge"
end

# Invalid payment (validation errors)
begin
  payment = invoice.payments.create(amount: -100, raw_payment_method: :cash)
rescue ActiveRecord::RecordInvalid => e
  puts e.message  # => "Validation failed: Amount must be greater than 0"
end
```

## Testing in Rails Console

```ruby
# Start Rails console
rails console

# Create and test an invoice
invoice = Invoice.create(invoice_total: 250.00)
invoice.amount_owed  # => 250.0
invoice.fully_paid?  # => false

# Record payments
invoice.record_payment(100.00, :charge)
invoice.record_payment(75.00, :check)
invoice.record_payment(75.00, :cash)

# Check final status
invoice.amount_owed  # => 0.0
invoice.fully_paid?  # => true
invoice.total_paid_in_dollars  # => 250.0

# View payments
invoice.payments.each do |payment|
  puts "#{payment.payment_method}: $#{payment.amount_in_dollars}"
end
# Output:
# charge: $100.0
# check: $75.0
# cash: $75.0
```

## Summary of Changes

### Invoice Model
- ✅ Fixed `fully_paid?` logic (was inverted)
- ✅ Fixed `amount_owed` calculation (wrong field name, wrong units)
- ✅ Fixed dollar-to-cents conversion (wasn't saving)
- ✅ Changed callback from `before_create` to `before_validation`
- ✅ Removed deprecated `attr_accessible`
- ✅ Added proper validations
- ✅ Added error handling for `record_payment`
- ✅ Added convenience methods (`invoice_total_in_dollars`, `total_paid_in_dollars`)

### Payment Model
- ✅ Fixed association (`has_one` → `belongs_to`)
- ✅ Fixed `payment_method` method (reverse lookup)
- ✅ Fixed `set_payment_method_id` method (correct hash lookup)
- ✅ Added validation for payment method symbol
- ✅ Changed callback from `before_create` to `before_validation`
- ✅ Removed deprecated `attr_accessible`
- ✅ Added amount validation (must be > 0 and integer)
- ✅ Added convenience method (`amount_in_dollars`)
- ✅ Improved error messages

### General Improvements
- ✅ Rails 7 conventions throughout
- ✅ Proper documentation and comments
- ✅ Better error handling
- ✅ Improved code readability
- ✅ Production-ready code quality

## Notes

- All currency amounts are stored as integers (cents) to avoid floating-point precision issues
- Payment methods are stored as integer IDs (1, 2, 3) but accessed as symbols in code
- The system supports partial payments and tracks remaining balance accurately
- All calculations return dollar amounts for user-facing operations

#   a s s i n g m e t - 0 0 2  
 