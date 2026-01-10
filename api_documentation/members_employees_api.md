# Members and Employees API Documentation

## 1. Members Management

### 1.1 Get Members List

Retrieves a paginated list of members. Supports filtering by name, ID, mobile number, member type, and active status.

**Endpoint:** `GET /api/members`  
**Authentication:** Required (Bearer Token)

#### Query Parameters

| Parameter    | Type    | Required | Default | Description                                                      |
| :----------- | :------ | :------- | :------ | :--------------------------------------------------------------- |
| `page`       | Integer | No       | `1`     | Page number for pagination.                                      |
| `limit`      | Integer | No       | `10`    | Number of records per page.                                      |
| `search`     | String  | No       | -       | Search term for Name, Email, or Phone.                           |
| `memberType` | String  | No       | -       | Filter by member type (e.g., `Student`, `Employee`, `Relative`). |
| `gender`     | String  | No       | -       | Filter by gender (`Male`, `Female`, `Other`).                    |
| `isActive`   | Boolean | No       | -       | Filter by status (`true` for active, `false` for inactive).      |
| `branchId`   | Integer | No       | -       | Filter members by a specific branch (Admin/Super Admin only).    |

#### Response Structure

```json
{
  "success": true,
  "message": "Success",
  "data": [
    {
      "id": 1,
      "email": "john.doe@example.com",
      "firstName": "John",
      "lastName": "Doe",
      "phone": "9876543210",
      "memberType": "Student",
      "universityCode": "TMU123456",
      "homeBranchId": 1,
      "branchName": "Main Branch",
      "isActive": true,
      "profilePhotoUrl": "/uploads/..."
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 50,
    "totalPages": 5
  }
}
```

---

## 2. Employee Management

### 2.1 Get Employee List

Retrieves a list of employees (Trainers, Branch Managers).

**Endpoint:** `GET /api/employees`  
**Authentication:** Required (Bearer Token)

#### Query Parameters

| Parameter   | Type    | Required | Default      | Description                  |
| :---------- | :------ | :------- | :----------- | :--------------------------- |
| `page`      | Integer | No       | `1`          | Page number.                 |
| `limit`     | Integer | No       | `10`         | Records per page.            |
| `search`    | String  | No       | -            | Search by Name or Email.     |
| `sortBy`    | String  | No       | `created_at` | Field to sort by.            |
| `sortOrder` | String  | No       | `desc`       | Sort order: `asc` or `desc`. |
| `isActive`  | Boolean | No       | -            | Filter by active status.     |

#### Response Structure

```json
{
  "success": true,
  "message": "Employees retrieved successfully",
  "data": [
    {
      "id": 5,
      "first_name": "Alice",
      "last_name": "Smith",
      "email": "alice.smith@gym.com",
      "phone": "9988776655",
      "role": "trainer",
      "home_branch_id": 1,
      "branch_name": "Main Gym",
      "is_active": true
    }
  ],
  "pagination": { ... }
}
```

### 2.2 Add Employee

Registers a new employee (Trainer or Branch Manager).

**Endpoint:** `POST /api/employees`  
**Authentication:** Required (Bearer Token)

#### Request Body (JSON)

| Field          | Type    | Required | Description                                             |
| :------------- | :------ | :------- | :------------------------------------------------------ |
| `firstName`    | String  | Yes      | Employee's first name.                                  |
| `lastName`     | String  | No       | Employee's last name.                                   |
| `email`        | String  | Yes      | Unique email address.                                   |
| `password`     | String  | Yes      | Login password.                                         |
| `phone`        | String  | No       | Indian mobile number (10 digits).                       |
| `role`         | String  | Yes      | Role name: `trainer` or `branch_manager`.               |
| `homeBranchId` | Integer | No       | ID of the primary branch.                               |
| `isActive`     | Boolean | No       | Default `true`. Set `false` to create inactive account. |

#### Example Request

```json
{
  "firstName": "Rahul",
  "lastName": "Verma",
  "email": "rahul.trainer@gym.com",
  "password": "SecurePassword123",
  "phone": "9876543210",
  "role": "trainer",
  "homeBranchId": 1
}
```

#### Success Response (201 Created)

```json
{
  "success": true,
  "message": "Employee created successfully",
  "data": {
    "id": 10,
    "first_name": "Rahul",
    "last_name": "Verma",
    "email": "rahul.trainer@gym.com",
    "role": "trainer"
  }
}
```

#### Error Response (400 Bad Request)

```json
{
  "success": false,
  "message": "Email already registered"
}
```
