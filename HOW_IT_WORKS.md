# How the Docker Setup Works

This document explains how the Docker setup works and how all the pieces fit together.

## Architecture Overview

```
┌─────────────────────────────────────────┐
│         Docker Compose                  │
│                                         │
│  ┌──────────────┐    ┌──────────────┐  │
│  │   Web App    │───▶│  PostgreSQL  │  │
│  │  (Rails)     │    │   Database   │  │
│  │  Port: 3000  │    │  Port: 5432  │  │
│  └──────────────┘    └──────────────┘  │
│         │                    │          │
└─────────┼────────────────────┼──────────┘
          │                    │
          ▼                    ▼
    http://localhost:3000  (internal only)
```

## Components Breakdown

### 1. Dockerfile

**Purpose**: Defines how to build the Rails application container.

**What it does**:
- Starts with Ruby 3.2 base image
- Installs system dependencies (Node.js, PostgreSQL client, build tools)
- Sets working directory to `/app`
- Installs Ruby gems from Gemfile
- Copies application code
- Exposes port 3000
- Sets entrypoint script

**Key lines**:
```dockerfile
FROM ruby:3.2                    # Base image
WORKDIR /app                     # Working directory
COPY Gemfile Gemfile.lock* ./    # Copy dependency files
RUN bundle install               # Install gems
COPY . .                         # Copy application code
EXPOSE 3000                      # Expose web server port
```

### 2. docker-compose.yml

**Purpose**: Orchestrates multiple containers (Rails app + Database).

**Services defined**:

#### Database Service (`db`)
- Uses PostgreSQL 15 image
- Creates persistent volume for data
- Sets up database credentials
- Exposes port 5432 (for debugging)
- Health check to ensure it's ready

#### Web Service (`web`)
- Builds from Dockerfile
- Runs Rails server
- Mounts code directory (for live code changes)
- Depends on database being healthy
- Exposes port 3000

**Key features**:
- **Volumes**: Code is mounted so changes reflect immediately
- **Depends_on**: Waits for database to be ready
- **Environment variables**: Database connection string

### 3. entrypoint.sh

**Purpose**: Startup script that runs before the main command.

**What it does**:
1. Removes old server.pid file (if exists)
2. Waits for database to be ready
3. Creates database (if doesn't exist)
4. Runs migrations
5. Executes the main command (Rails server)

**Why it's needed**:
- Ensures database is ready before Rails starts
- Automatically sets up database schema
- Handles container restarts gracefully

### 4. Database Configuration (config/database.yml)

**Purpose**: Tells Rails how to connect to PostgreSQL.

**Key settings**:
- **Adapter**: postgresql
- **Host**: `db` (Docker service name)
- **Database**: `invoice_payment_development`
- **Credentials**: Set in docker-compose.yml

**Why `host: db`?**
- In Docker Compose, services can reference each other by name
- `db` is the service name in docker-compose.yml
- Docker's internal DNS resolves `db` to the database container's IP

### 5. Application Models

#### Invoice Model (`app/models/invoice.rb`)
- Stores invoice total in cents
- Converts dollars to cents automatically
- Tracks payments
- Calculates remaining balance

#### Payment Model (`app/models/payment.rb`)
- Belongs to an invoice
- Stores amount in cents
- Converts payment method symbols to IDs

## Startup Sequence

When you run `docker-compose up`, here's what happens:

```
1. Docker Compose reads docker-compose.yml
   ↓
2. Starts PostgreSQL container (db service)
   ↓
3. Waits for database health check to pass
   ↓
4. Builds Rails application image (if needed)
   ↓
5. Starts Rails container (web service)
   ↓
6. Runs entrypoint.sh script:
   - Waits for database
   - Creates database
   - Runs migrations
   ↓
7. Starts Rails server on port 3000
   ↓
8. Application is ready!
```

## How Testing Works

### In Rails Console

```bash
docker-compose exec web rails console
```

**What happens**:
- Opens a new process in the running `web` container
- Loads Rails environment
- Connects to the same database as the web server
- You can interact with models directly

### With Test Script

```bash
docker-compose exec web rails runner test_models.rb
```

**What happens**:
- Runs Ruby code in Rails context
- Executes test_models.rb
- Shows output
- Exits when done

## Data Persistence

### Volumes

Docker Compose creates two volumes:

1. **postgres_data**: Database files
   - Persists even when containers stop
   - Located in Docker's volume storage
   - To delete: `docker-compose down -v`

2. **bundle_cache**: Ruby gems
   - Speeds up container rebuilds
   - Gems don't need to reinstall every time

### Code Volume

The application code is mounted as a volume:
```yaml
volumes:
  - .:/app
```

**Benefits**:
- Code changes reflect immediately
- No need to rebuild container for code changes
- Edit files on your host machine

## Network Communication

### Internal Network

Docker Compose creates an internal network:
- Containers can talk to each other by service name
- `web` container connects to `db` using hostname `db`
- Ports are only exposed to host if specified

### Port Mapping

```yaml
ports:
  - "3000:3000"  # host:container
```

- **Left side (3000)**: Port on your computer
- **Right side (3000)**: Port inside container
- Access via: http://localhost:3000

## Environment Variables

Set in docker-compose.yml:
```yaml
environment:
  DATABASE_URL: postgresql://rails_user:rails_password@db:5432/invoice_payment_development
  RAILS_ENV: development
```

**Used by**:
- Rails to connect to database
- Application configuration
- Can be overridden for different environments

## File Structure in Container

```
/app/                          # Working directory
├── app/
│   └── models/
│       ├── invoice.rb
│       └── payment.rb
├── config/
│   ├── database.yml
│   └── application.rb
├── db/
│   └── migrate/
│       ├── 20250114000001_create_invoices.rb
│       └── 20250114000002_create_payments.rb
├── Gemfile
└── entrypoint.sh
```

## Common Operations Explained

### `docker-compose up --build`
- Builds images if needed
- Creates containers
- Starts all services
- Shows logs

### `docker-compose exec web rails console`
- Executes command in running container
- `exec`: Run command in existing container
- `web`: Service name
- `rails console`: Command to run

### `docker-compose down`
- Stops containers
- Removes containers
- Keeps volumes (data persists)

### `docker-compose down -v`
- Everything from `down`
- Plus removes volumes (deletes database)

## Troubleshooting Concepts

### Container Won't Start
- Check logs: `docker-compose logs web`
- Database might not be ready
- Port might be in use

### Changes Not Reflecting
- Code is mounted, should update automatically
- If not, restart: `docker-compose restart web`
- Or rebuild: `docker-compose up --build`

### Database Connection Errors
- Database container might not be running
- Check: `docker-compose ps`
- Wait for health check to pass

## Security Notes

**Development Only**: This setup is for development:
- Database credentials are in plain text
- No SSL/TLS
- Ports exposed to host

**For Production**: You would:
- Use secrets management
- Enable SSL
- Restrict network access
- Use environment variables for sensitive data
- Set up proper backups

## Summary

The Docker setup provides:
- ✅ Isolated environment (no conflicts with local setup)
- ✅ Easy database management (automatic setup)
- ✅ Consistent environment (same for everyone)
- ✅ Easy cleanup (just delete containers)
- ✅ Portability (works on any machine with Docker)

All you need is Docker installed, and you can run the entire Rails application with one command!

