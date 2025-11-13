# Docker Quick Start Guide

## 🚀 Get Started in 3 Steps

### Step 1: Start Docker Containers

```bash
docker-compose up --build
```

Wait for:
- ✅ Database to be ready
- ✅ Migrations to run
- ✅ Rails server to start

You'll see: `Listening on tcp://0.0.0.0:3000`

### Step 2: Open Rails Console (in a new terminal)

```bash
docker-compose exec web rails console
```

### Step 3: Run This Test Code

Copy and paste into the console:

```ruby
# Create invoice
invoice = Invoice.create(invoice_total: 200.00)
puts "✓ Invoice: $#{invoice.invoice_total_in_dollars}"

# Record payments
invoice.record_payment(100.00, :charge)
invoice.record_payment(50.00, :check)
invoice.record_payment(50.00, :cash)

# Check status
invoice.reload
puts "✓ Amount owed: $#{invoice.amount_owed}"
puts "✓ Fully paid? #{invoice.fully_paid?}"
puts "✓ Total paid: $#{invoice.total_paid_in_dollars}"
```

## Expected Output

```
✓ Invoice: $200.0
✓ Amount owed: $0.0
✓ Fully paid? true
✓ Total paid: $200.0
```

## 🛑 Stop Containers

Press `Ctrl+C` or run:
```bash
docker-compose down
```

## 📚 More Information

See `DOCKER_SETUP.md` for detailed documentation.

