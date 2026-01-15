# Branch API Documentation

## Get All Branches

<div class="endpoint">
  <span class="badge badge-primary">GET</span> /api/branches
</div>

### Description

Fetch a list of gym branches.

- **Super Admin**: Can see all branches.
- **Other Users**: Can see branches they have access to.

### Headers

- `Authorization`: `Bearer <token>` (Required)

### Query Parameters

| Parameter | Type   | Required | Description                | Default |
| --------- | ------ | -------- | -------------------------- | ------- |
| `page`    | Number | No       | Page number for pagination | 1       |
| `limit`   | Number | No       | Number of items per page   | 10      |
| `search`  | String | No       | Search by name or address  |         |

### Success Response (200 OK)

```json
{
  "success": true,
  "message": "Branches fetched successfully",
  "pagination": {
    "page": 1,
    "limit": 10,
    "total": 5,
    "totalPages": 1
  },
  "data": [
    {
      "id": 1,
      "name": "Main Campus Gym",
      "code": "MAI123",
      "address": "123 University Road",
      "phone": "1234567890",
      "email": "gym@university.edu",
      "managerName": "Manager Name",
      "status": true,
      "priority": 0
    }
  ]
}
```

### Error Responses

- **401 Unauthorized**
  - Missing or invalid authentication token.

---

## Create Branch

<div class="endpoint">
  <span class="badge badge-success">POST</span> /api/branches
</div>

### Description

Create a new gym branch. **Super Admin only**.

### Headers

- `Authorization`: `Bearer <token>` (Required)
- `Content-Type`: `application/json`

### Request Body

| Field         | Type   | Required | Description                |
| ------------- | ------ | -------- | -------------------------- |
| `name`        | String | Yes      | Branch name                |
| `address`     | String | No       | Branch address/location    |
| `phone`       | String | No       | Contact phone number       |
| `email`       | String | No       | Branch email address       |
| `managerName` | String | No       | Name of the branch manager |

### Example Request

```json
{
  "name": "Downtown Branch",
  "address": "456 Main Street, Downtown",
  "phone": "9876543210",
  "email": "downtown@gym.com",
  "managerName": "John Doe"
}
```

### Success Response (201 Created)

```json
{
  "success": true,
  "message": "Branch created successfully",
  "data": {
    "id": 2,
    "name": "Downtown Branch",
    "location": "456 Main Street, Downtown",
    "contactNumber": "9876543210",
    "email": "downtown@gym.com",
    "managerName": "John Doe",
    "isActive": true,
    "createdAt": "2026-01-13T06:15:00.000Z"
  }
}
```

### Error Responses

- **400 Bad Request**
  - Name is required
  - Branch name already exists
- **401 Unauthorized**
  - Missing or invalid authentication token
- **403 Forbidden**
  - User is not a Super Admin

---

## Update Branch

<div class="endpoint">
  <span class="badge badge-warning">PUT</span> /api/branches/:id
</div>

### Description

Update an existing gym branch. **Super Admin only**.

### Headers

- `Authorization`: `Bearer <token>` (Required)
- `Content-Type`: `application/json`

### URL Parameters

- `id` (Number, Required): Branch ID

### Request Body

| Field         | Type    | Required | Description                |
| ------------- | ------- | -------- | -------------------------- |
| `name`        | String  | No       | Branch name                |
| `address`     | String  | No       | Branch address/location    |
| `phone`       | String  | No       | Contact phone number       |
| `email`       | String  | No       | Branch email address       |
| `managerName` | String  | No       | Name of the branch manager |
| `isActive`    | Boolean | No       | Branch active status       |

### Example Request

```json
{
  "name": "Downtown Branch - Updated",
  "address": "456 Main Street, Suite 100",
  "phone": "9876543210",
  "email": "downtown@gym.com",
  "managerName": "Jane Smith",
  "isActive": true
}
```

### Success Response (200 OK)

```json
{
  "success": true,
  "message": "Branch updated successfully",
  "data": {
    "id": 2,
    "name": "Downtown Branch - Updated",
    "location": "456 Main Street, Suite 100",
    "contactNumber": "9876543210",
    "email": "downtown@gym.com",
    "managerName": "Jane Smith",
    "isActive": true,
    "updatedAt": "2026-01-13T06:20:00.000Z"
  }
}
```

### Error Responses

- **400 Bad Request**
  - Invalid input data
- **401 Unauthorized**
  - Missing or invalid authentication token
- **403 Forbidden**
  - User is not a Super Admin
- **404 Not Found**
  - Branch not found

---

## Delete Branch

<div class="endpoint">
  <span class="badge badge-danger">DELETE</span> /api/branches/:id
</div>

### Description

Deactivate a gym branch (soft delete). **Super Admin only**.

### Headers

- `Authorization`: `Bearer <token>` (Required)

### URL Parameters

- `id` (Number, Required): Branch ID

### Success Response (200 OK)

```json
{
  "success": true,
  "message": "Branch deactivated successfully",
  "data": {
    "id": 2
  }
}
```

### Error Responses

- **400 Bad Request**
  - Cannot delete branch with active members
- **401 Unauthorized**
  - Missing or invalid authentication token
- **403 Forbidden**
  - User is not a Super Admin
- **404 Not Found**
  - Branch not found
