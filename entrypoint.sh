#!/bin/bash
set -e

# Remove a potentially pre-existing server.pid for Rails
rm -f tmp/pids/server.pid

# Wait for database to be ready
echo "Waiting for database..."
until pg_isready -h db -U rails_user -d invoice_payment_development; do
  sleep 2
done

echo "Database is ready!"




# Run database setup
echo "Setting up database..."
bundle exec rails db:create || true
bundle exec rails db:migrate || true

# Execute the main process
exec "$@"

