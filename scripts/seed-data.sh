#!/bin/bash

# Database seeding script for development environment
# This script populates the database with sample data for testing

set -e

echo "🌱 Starting database seeding..."

# Check if .env file exists
if [ ! -f .env ]; then
    echo "❌ Error: .env file not found"
    exit 1
fi

# Load environment variables
source .env

echo "📦 Installing dependencies..."
cd backend
npm install

echo "🔄 Running Prisma migrations..."
npx prisma migrate dev

echo "🌱 Seeding database with sample data..."
npx prisma db seed

echo "✅ Database seeding completed successfully!"
echo ""
echo "📊 Sample data created:"
echo "  - 1 Admin user (admin@example.com / Admin123!)"
echo "  - 2 Managers"
echo "  - 20 Employees"
echo "  - 3 Departments"
echo "  - Sample time entries (last 30 days)"
echo "  - Sample PTO requests"
echo "  - Sample announcements"
echo ""
echo "🔐 Admin Login:"
echo "  Email: admin@example.com"
echo "  Password: Admin123!"
echo ""
echo "👤 Sample Employee Login:"
echo "  Email: john.doe@example.com"
echo "  Password: Employee123!"
