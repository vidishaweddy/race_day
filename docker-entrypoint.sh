#!/usr/bin/env bash

set -e

# Remove a potentially pre-existing server.pid for Rails.
rm -f /app/tmp/pids/server.pid

# Wait for PostgreSQL to be ready
until pg_isready -h db -U postgres; do
  echo "Waiting for PostgreSQL..."
  sleep 2
done

# Create and migrate database
bundle exec rails db:create 2>/dev/null || true
bundle exec rails db:migrate 2>/dev/null || true

# Build Tailwind CSS (force rebuild to ensure it's fresh)
echo "Building Tailwind CSS..."
bundle exec rails tailwindcss:build --trace

# Verify the CSS file was created
if [ -f "/app/app/assets/builds/tailwind.css" ]; then
  echo "✓ Tailwind CSS built successfully"
else
  echo "⚠ Warning: Tailwind CSS file not found"
fi

# Then exec the container's main process (what's set as CMD in the Dockerfile).
exec "$@"
