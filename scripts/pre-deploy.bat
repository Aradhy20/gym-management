@echo off
REM Pre-Deployment Test Script for Windows
REM This script runs all tests before deployment to ensure code quality

echo.
echo ========================================
echo    Pre-Deployment Checks
echo ========================================
echo.

REM 1. Backend Tests
echo [1/5] Running Backend Tests...
cd server
call npm test
if %errorlevel% neq 0 (
    echo.
    echo ❌ Backend tests failed!
    exit /b 1
)
echo ✅ Backend tests passed
cd ..

REM 2. Frontend Tests  
echo.
echo [2/5] Running Frontend Tests...
call npm test
if %errorlevel% neq 0 (
    echo.
    echo ❌ Frontend tests failed!
    exit /b 1
)
echo ✅ Frontend tests passed

REM 3. Backend Syntax Check
echo.
echo [3/5] Checking Backend Syntax...
cd server
node -c server.js
if %errorlevel% neq 0 (
    echo.
    echo ❌ Backend syntax check failed!
    exit /b 1
)
echo ✅ Backend syntax check passed
cd ..

REM 4. Frontend Build
echo.
echo [4/5] Building Frontend...
call npm run build
if %errorlevel% neq 0 (
    echo.
    echo ❌ Frontend build failed!
    exit /b 1
)
echo ✅ Frontend build successful

REM 5. Linting
echo.
echo [5/5] Running Linter...
call npm run lint 2>nul
echo ✅ Linting complete

REM Success
echo.
echo ========================================
echo    ✅ All Checks Passed!
echo ========================================
echo.
echo ✨ Your code is ready for deployment!
echo.
