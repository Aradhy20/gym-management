#!/bin/bash

# Automated Test Database Setup Script for Linux/Mac

echo ""
echo "========================================"
echo "  Test Database Setup"
echo "========================================"
echo ""

cd server

echo "[1/2] Creating test database..."
node scripts/setup-test-db.js

if [ $? -ne 0 ]; then
    echo ""
    echo "❌ Failed to setup test database!"
    exit 1
fi

echo ""
echo "========================================"
echo "  ✅ Setup Complete!"
echo "========================================"
echo ""
echo "You can now run tests with: npm test"
echo ""
