# Docker Setup Guide for Invoice & Payment Rails Application

This guide explains how to run and test the Rails Invoice and Payment application using Docker.

## Prerequisites

- **Docker** (version 20.10 or higher)
- **Docker Compose** (version 2.0 or higher)

To check if you have Docker installed:
```bash
docker --version
docker-compose --version
```

If not installed, download from: https://www.docker.com/products/docker-desktop

## Quick Start

### 1. Build and Start Containers

```bash
# Build and start all services (database + Rails app)
docker-compose up --build
```

This will:
- Build the Rails application image
- Start PostgreSQL database
- Start Rails server
- Run database migrations automatically

### 2. Access the Application

Once containers are running, you can:

- **Web Interface**: Open http://localhost:3000 in your browser
- **Rails Console**: Open a new terminal and run:
  ```bash
  docker-compose exec web rails console
  ```

### 3. Stop Containers

Press `Ctrl+C` in the terminal where `docker-compose up` is running, or:

```bash
docker-compose down
```

## Detailed Usage

### Starting the Application

```bash
# Start in foreground (see logs)
docker-compose up

# Start in background (detached mode)
docker-compose up -d

# Rebuild containers (after code changes)
docker-compose up --build
```

### Accessing Rails Console

```bash
# Open Rails console
docker-compose exec web rails console

# Or use shorthand
docker-compose exec web rails c
```

### Running Database Migrations

Migrations run automatically on container start, but you can run them manually:

```bash
docker-compose exec web rails db:migrate
```

### Running Tests

```bash
# Run the test script
docker-compose exec web rails runner test_models.rb

# Or run in console
docker-compose exec web rails console
# Then paste test code
```

### Viewing Logs

```bash
# View all logs
docker-compose logs

# View logs for specific service
docker-compose logs web
docker-compose logs db

# Follow logs (like tail -f)
docker-compose logs -f web
```

### Stopping and Cleaning Up

```bash
# Stop containers (keeps data)
docker-compose stop

# Stop and remove containers (keeps volumes/data)
docker-compose down

# Stop and remove everything including volumes (deletes database)
docker-compose down -v
```

## Testing the Application

### Method 1: Quick Test in Rails Console

1. **Open Rails console:**
   ```bash
   docker-compose exec web rails console
   ```

2. **Run this test code:**
   ```ruby
   # Create invoice
   invoice = Invoice.create(invoice_total: 200.00)
   puts "Invoice created: $#{invoice.invoice_total_in_dollars}"
   puts "Amount owed: $#{invoice.amount_owed}"
   puts "Fully paid? #{invoice.fully_paid?}"

   # Record payments
   invoice.record_payment(100.00, :charge)
   invoice.record_payment(50.00, :check)
   invoice.record_payment(50.00, :cash)

   # Check final status
   invoice.reload
   puts "After payments:"
   puts "Amount owed: $#{invoice.amount_owed}"
   puts "Fully paid? #{invoice.fully_paid?}"
   puts "Total paid: $#{invoice.total_paid_in_dollars}"

   # List payments
   invoice.payments.each do |p|
     puts "  - $#{p.amount_in_dollars} via #{p.payment_method}"
   end
   ```

### Method 2: Automated Test Script

```bash
# Run the automated test script
docker-compose exec web rails runner test_models.rb
```

This will run comprehensive tests and show detailed results.

### Method 3: Step-by-Step Manual Test

```bash
# Open console
docker-compose exec web rails console

# Then run commands one by one:
invoice = Invoice.create(invoice_total: 500.00)
invoice.amount_owed
invoice.fully_paid?
invoice.record_payment(200.00, :charge)
invoice.reload
invoice.amount_owed
invoice.fully_paid?
```

## Docker Services

The `docker-compose.yml` defines two services:

### 1. Database Service (`db`)
- **Image**: PostgreSQL 15
- **Port**: 5432 (mapped to host)
- **Database**: `invoice_payment_development`
- **Credentials**: 
  - Username: `rails_user`
  - Password: `rails_password`

### 2. Web Service (`web`)
- **Image**: Built from Dockerfile
- **Port**: 3000 (mapped to host)
- **Dependencies**: Waits for database to be healthy

## File Structure

```
.
├── Dockerfile              # Rails application container definition
├── docker-compose.yml      # Multi-container setup
├── .dockerignore          # Files to exclude from Docker build
├── entrypoint.sh          # Startup script (runs migrations)
├── Gemfile               # Ruby dependencies
├── config/
│   ├── database.yml      # Database configuration
│   └── application.rb    # Rails application config
└── app/
    └── models/           # Invoice and Payment models
```

## Common Commands Reference

| Command | Description |
|---------|-------------|
| `docker-compose up` | Start all services |
| `docker-compose up -d` | Start in background |
| `docker-compose up --build` | Rebuild and start |
| `docker-compose down` | Stop and remove containers |
| `docker-compose down -v` | Stop and remove everything including data |
| `docker-compose exec web rails console` | Open Rails console |
| `docker-compose exec web rails db:migrate` | Run migrations |
| `docker-compose logs -f web` | View application logs |
| `docker-compose ps` | List running containers |
| `docker-compose restart web` | Restart Rails app |

## Troubleshooting

### Port Already in Use

If port 3000 or 5432 is already in use:

1. **Change ports in `docker-compose.yml`:**
   ```yaml
   ports:
     - "3001:3000"  # Use 3001 instead of 3000
   ```

2. **Or stop the conflicting service:**
   ```bash
   # Find what's using the port (Windows)
   netstat -ano | findstr :3000
   ```

### Database Connection Errors

If you see database connection errors:

1. **Check database is running:**
   ```bash
   docker-compose ps
   ```

2. **Check database logs:**
   ```bash
   docker-compose logs db
   ```

3. **Restart services:**
   ```bash
   docker-compose restart
   ```

### Container Won't Start

1. **Check logs:**
   ```bash
   docker-compose logs web
   ```

2. **Rebuild containers:**
   ```bash
   docker-compose down
   docker-compose up --build
   ```

### Changes Not Reflecting

The code is mounted as a volume, so changes should reflect immediately. If not:

1. **Restart the web service:**
   ```bash
   docker-compose restart web
   ```

2. **Or restart everything:**
   ```bash
   docker-compose restart
   ```

### Permission Errors (Linux/Mac)

If you get permission errors:

```bash
# Fix entrypoint script permissions
chmod +x entrypoint.sh
```

## Development Workflow

1. **Start containers:**
   ```bash
   docker-compose up -d
   ```

2. **Make code changes** in your editor (files are synced)

3. **Test in console:**
   ```bash
   docker-compose exec web rails console
   ```

4. **View logs if needed:**
   ```bash
   docker-compose logs -f web
   ```

5. **Stop when done:**
   ```bash
   docker-compose down
   ```

## Production Considerations

For production, you would:

1. Use environment variables for sensitive data
2. Set up proper secrets management
3. Use a production-grade database
4. Configure proper logging
5. Set up monitoring
6. Use multi-stage Docker builds
7. Configure SSL/TLS

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Rails on Docker Guide](https://docs.docker.com/samples/rails/)

## Quick Test Checklist

After starting containers, verify:

- [ ] Containers are running: `docker-compose ps`
- [ ] Web accessible: http://localhost:3000
- [ ] Can open console: `docker-compose exec web rails console`
- [ ] Can create invoice: `Invoice.create(invoice_total: 100.00)`
- [ ] Can record payment: `invoice.record_payment(50.00, :cash)`
- [ ] Calculations work: `invoice.amount_owed` returns correct value

If all items check, your Docker setup is working! 🎉

