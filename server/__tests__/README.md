# Test Suite Documentation

This document provides an overview of all test suites in the gym management system.

## Test Coverage

### 1. Authentication Tests (`auth.test.js`)

Tests authentication and authorization functionality:

- ✅ User login with valid credentials
- ✅ Invalid password rejection
- ✅ Non-existent user handling
- ✅ Inactive user rejection
- ✅ Token refresh mechanism
- ✅ Invalid token handling

### 2. Branch Tests (`branches.test.js`)

Tests gym branch management:

- ✅ Create new branches
- ✅ Duplicate branch code validation
- ✅ Required field validation
- ✅ List all branches
- ✅ Filter active branches
- ✅ Get branch by ID
- ✅ Update branch details
- ✅ Invalid data rejection

### 3. Member Tests (`members.test.js`)

Tests member management functionality:

- ✅ Create new members
- ✅ Duplicate email validation
- ✅ Required field validation
- ✅ Paginated member listing
- ✅ Search members by name
- ✅ Authentication requirements

### 4. Package Tests (`packages.test.js`)

Tests membership package management:

- ✅ Create new packages
- ✅ Required field validation
- ✅ Negative price rejection
- ✅ Invalid duration rejection
- ✅ Paginated package listing
- ✅ Search and filter packages
- ✅ Get package by ID
- ✅ Update package details

### 5. Subscription Tests (`subscriptions.test.js`)

Tests subscription management (if exists)

### 6. Payment & Invoice Tests (`payments.test.js`) **NEW**

Tests financial transaction management:

- ✅ Record payments successfully
- ✅ Reject payments exceeding balance
- ✅ Validate required payment fields
- ✅ Reject negative amounts
- ✅ Paginated payment listing
- ✅ Filter by date range
- ✅ Filter by payment method
- ✅ Generate invoices for subscriptions
- ✅ Invalid subscription handling
- ✅ Invoice listing and search
- ✅ Get invoice details by ID
- ✅ Earnings statistics (today, week, month)
- ✅ Revenue reporting with filters

**Coverage:** 8 test suites, 30+ test cases

### 7. Employee Tests (`employees.test.js`) **NEW**

Tests employee/staff management:

- ✅ Create new employees
- ✅ Duplicate email validation
- ✅ Required field validation
- ✅ Email format validation
- ✅ Paginated employee listing
- ✅ Search by name
- ✅ Filter by branch
- ✅ Filter by role
- ✅ Get employee details by ID
- ✅ Update employee information
- ✅ Update employee status
- ✅ Invalid email rejection
- ✅ Authentication requirements

**Coverage:** 4 test suites, 15+ test cases

### 8. Attendance Tests (`attendance.test.js`) **NEW**

Tests attendance tracking and biometric integration:

- ✅ Paginated attendance logs
- ✅ Filter by date range
- ✅ Filter by user
- ✅ Filter by branch
- ✅ Filter by device
- ✅ Search by member name
- ✅ Attendance analytics
- ✅ Analytics by date range
- ✅ Analytics by branch
- ✅ Hourly distribution
- ✅ Manual sync trigger
- ✅ Sync all devices
- ✅ Invalid device handling
- ✅ Duplicate check-in handling
- ✅ Check-out after check-in

**Coverage:** 4 test suites, 17+ test cases

### 9. Dashboard Tests (`dashboard.test.js`) **NEW**

Tests dashboard analytics and reporting:

- ✅ Dashboard statistics overview
- ✅ Member statistics
- ✅ Revenue statistics (today, week, month)
- ✅ Attendance statistics
- ✅ Filter stats by branch
- ✅ Expiring memberships list
- ✅ Filter by days parameter
- ✅ Member details in expiring list
- ✅ Pending payments list
- ✅ Balance validation
- ✅ Pagination support
- ✅ Revenue trend data
- ✅ Multiple time ranges (today, week, month, year)
- ✅ Correct data format
- ✅ Recent activities feed
- ✅ Activity limit
- ✅ Activity type and timestamp
- ✅ Performance benchmarks

**Coverage:** 6 test suites, 18+ test cases

## Running Tests

### Run All Tests

```bash
npm test
```

### Run Specific Test Suite

```bash
# Authentication tests
npm test -- __tests__/auth.test.js

# Branch tests
npm test -- __tests__/branches.test.js

# Member tests
npm test -- __tests__/members.test.js

# Package tests
npm test -- __tests__/packages.test.js

# Payment & Invoice tests
npm test -- __tests__/payments.test.js

# Employee tests
npm test -- __tests__/employees.test.js

# Attendance tests
npm test -- __tests__/attendance.test.js

# Dashboard tests
npm test -- __tests__/dashboard.test.js
```

### Run Tests in Watch Mode

```bash
npm test -- --watch
```

### Run Tests with Coverage

```bash
npm test -- --coverage
```

## Test Database

All tests use a separate test database (`gym_erp_test`) to avoid affecting production or development data.

### Setup

The test database is automatically set up before tests run using:

- Environment: `NODE_ENV=test`
- Database: Configured in `.env.test`
- Migrations: Auto-applied via `tests/setup.js`

### Cleanup

Each test suite includes:

- `beforeAll()`: Sets up test data
- `afterAll()`: Cleans up test data
- Isolated test data per suite

## Test Structure

Each test file follows this pattern:

```javascript
describe("Feature API", () => {
  let authToken;
  let testData;

  beforeAll(async () => {
    // Setup: Create test data and authenticate
  });

  afterAll(async () => {
    // Cleanup: Remove test data
  });

  describe("Endpoint Group", () => {
    it("should test specific behavior", async () => {
      // Arrange, Act, Assert
    });
  });
});
```

## Best Practices

1. **Isolation**: Each test suite is independent
2. **Authentication**: Tests use real JWT tokens
3. **Data Cleanup**: All test data is removed after tests
4. **Validation**: Tests cover both success and error cases
5. **Edge Cases**: Tests include boundary conditions
6. **Performance**: Dashboard tests include performance benchmarks

## Coverage Goals

- **Unit Tests**: Controller logic, validation, error handling
- **Integration Tests**: API endpoints, database operations
- **Edge Cases**: Invalid inputs, boundary conditions
- **Security**: Authentication, authorization
- **Performance**: Response times, query optimization

## Total Test Coverage

- **Test Suites**: 9 (including existing)
- **Test Cases**: 100+ across all suites
- **API Endpoints**: 40+ endpoints covered
- **Controllers**: 8 controllers tested

## Future Enhancements

Consider adding tests for:

- Biometric device integration
- RBAC (Role-Based Access Control)
- Workout and diet plan management
- Report generation
- Shift management
- Validation controller
