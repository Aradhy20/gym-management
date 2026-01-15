#!/bin/bash

# Pre-Deployment Test Script
# This script runs all tests before deployment to ensure code quality

set -e  # Exit on any error

echo "🚀 Starting Pre-Deployment Checks..."
echo ""

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# 1. Backend Tests
echo "📦 Running Backend Tests..."
cd server
if npm test; then
    print_success "Backend tests passed"
else
    print_error "Backend tests failed"
    exit 1
fi
cd ..

# 2. Frontend Tests
echo ""
echo "🎨 Running Frontend Tests..."
if npm test; then
    print_success "Frontend tests passed"
else
    print_error "Frontend tests failed"
    exit 1
fi

# 3. Backend Build Check (if applicable)
echo ""
echo "🔨 Checking Backend..."
cd server
if node -c server.js; then
    print_success "Backend syntax check passed"
else
    print_error "Backend syntax check failed"
    exit 1
fi
cd ..

# 4. Frontend Build
echo ""
echo "🏗️  Building Frontend..."
if npm run build; then
    print_success "Frontend build successful"
else
    print_error "Frontend build failed"
    exit 1
fi

# 5. Linting (optional)
echo ""
echo "🔍 Running Linter..."
if npm run lint 2>/dev/null || true; then
    print_success "Linting complete"
else
    print_warning "Linting skipped or failed (non-blocking)"
fi

# Success
echo ""
echo "================================================"
print_success "All pre-deployment checks passed!"
echo "================================================"
echo ""
echo "✨ Your code is ready for deployment!"
