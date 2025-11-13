# Docker Commands Quick Reference

## 🚀 Getting Started

```bash
# Start everything (first time)
docker-compose up --build

# Start in background
docker-compose up -d

# View logs
docker-compose logs -f
```

## 🧪 Testing

```bash
# Open Rails console
docker-compose exec web rails console

# Run automated tests
docker-compose exec web rails runner test_models.rb

# Run migrations manually
docker-compose exec web rails db:migrate
```

## 📊 Status & Logs

```bash
# Check running containers
docker-compose ps

# View web logs
docker-compose logs -f web

# View database logs
docker-compose logs -f db
```

## 🔄 Restart & Rebuild

```bash
# Restart web service
docker-compose restart web

# Restart everything
docker-compose restart

# Rebuild and restart
docker-compose up --build
```

## 🛑 Stop & Clean

```bash
# Stop containers (keep data)
docker-compose stop

# Stop and remove containers (keep data)
docker-compose down

# Stop and remove everything including data
docker-compose down -v
```

## 🐛 Debugging

```bash
# Execute bash in container
docker-compose exec web bash

# Check database connection
docker-compose exec web rails db:version

# View container environment
docker-compose exec web env
```

## 📝 Quick Test in Console

```ruby
# Create invoice
invoice = Invoice.create(invoice_total: 200.00)

# Record payments
invoice.record_payment(100.00, :charge)
invoice.record_payment(50.00, :check)
invoice.record_payment(50.00, :cash)

# Check status
invoice.reload
puts "Owed: $#{invoice.amount_owed}"
puts "Paid? #{invoice.fully_paid?}"
```

## 🔗 Access Points

- **Web App**: http://localhost:3000
- **Database**: localhost:5432 (if needed)
- **Rails Console**: `docker-compose exec web rails console`

