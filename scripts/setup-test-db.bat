@echo off
REM Automated Test Database Setup Script for Windows

echo.
echo ========================================
echo   Test Database Setup
echo ========================================
echo.

cd server

echo [1/2] Creating test database...
node scripts/setup-test-db.js

if %errorlevel% neq 0 (
    echo.
    echo ❌ Failed to setup test database!
    exit /b 1
)

echo.
echo ========================================
echo   ✅ Setup Complete!
echo ========================================
echo.
echo You can now run tests with: npm test
echo.
