# Packages and Subscriptions API Documentation

This document outlines the API endpoints for managing Packages and Subscriptions in the University Gym ERP system. All endpoints require a valid Bearer Token (`Authorization: Bearer <token>`).

## Base URL

`http://localhost:5000/api` (Development)
`https://gym.tmu.ac.in/api` (Production)

---

## 1. Packages API

Manage gym membership packages (plans).

### 1.1 Get All Packages (List)

Retrieves a paginated list of packages.

**Endpoint:** `GET /packages`

**Query Parameters:**
| Parameter | Type | Description | Default |
| :--- | :--- | :--- | :--- |
| `page` | `integer` | Page number | 1 |
| `limit` | `integer` | Items per page | 10 |
| `search` | `string` | Search by package name | - |
| `branchId` | `integer` | Filter by Branch ID (Super Admin only) | - |

**Response (200 OK):**

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Standard Monthly",
      "description": "Access to gym floor",
      "basePrice": 1000,
      "durationDays": 30,
      "branchId": 2,
      "branchName": "Main Campus Gym",
      "status": true,
      "createdAt": "2024-01-01T10:00:00.000Z"
    }
  ],
  "pagination": { ... }
}
```

### 1.2 Get Package by ID

Retrieves details of a specific package.

**Endpoint:** `GET /packages/:id`

**Response (200 OK):**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "name": "Standard Monthly",
    "description": "Access to gym floor",
    "price": 1000,
    "durationMonths": 1,
    "branchId": 2,
    "branchName": "Main Campus Gym",
    "isActive": true,
    "stats": {
      "totalSubscriptions": 150
    }
  }
}
```

### 1.3 Create Package

Creates a new membership package.

**Endpoint:** `POST /packages`

**Request Body:**
| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `name` | `string` | Yes | Name of the package |
| `description` | `string` | No | Description/Features |
| `basePrice` | `number` | Yes | Price of the package |
| `durationDays` | `integer` | Yes | Duration in days |
| `branchId` | `integer` | No | Branch ID (Defaults to user's branch) |
| `status` | `boolean` | No | Active status (default: true) |

**Example Body:**

```json
{
  "name": "Premium Yearly",
  "description": "Full access + Trainer",
  "basePrice": 12000,
  "durationDays": 365
}
```

**Response (201 Created):**

```json
{
  "success": true,
  "data": { "id": 5, "name": "Premium Yearly", ... }
}
```

### 1.4 Update Package

Updates an existing package.

**Endpoint:** `PUT /packages/:id`

**Request Body:**
| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `name` | `string` | No | Name of the package |
| `description` | `string` | No | Description |
| `basePrice` | `number` | No | Price |
| `durationDays` | `integer` | No | Duration in days |
| `status` | `boolean` | No | Active status |

---

## 2. Subscriptions API

Manage member subscriptions and assignments.

### 2.1 Get All Subscriptions

Retrieves a list of subscriptions with filters.

**Endpoint:** `GET /subscriptions`

**Query Parameters:**
| Parameter | Type | Description |
| :--- | :--- | :--- |
| `status` | `string` | Filter by status (`active`, `expired`, `frozen`) |
| `memberId` | `integer` | Filter by Member ID |
| `packageId` | `integer` | Filter by Package ID |
| `branchId` | `integer` | Filter by Branch |

**Response (200 OK):**

```json
{
  "success": true,
  "data": [
    {
      "id": 101,
      "memberId": 50,
      "memberName": "John Doe",
      "packageName": "Standard Monthly",
      "startDate": "2024-01-01",
      "endDate": "2024-01-31",
      "status": "active"
    }
  ]
}
```

### 2.2 Get Subscription by ID

Retrieves detailed info about a subscription.

**Endpoint:** `GET /subscriptions/:id`

**Response (200 OK):**

```json
{
  "success": true,
  "data": {
    "id": 101,
    "member": { "id": 50, "name": "John Doe" },
    "package": { "id": 1, "name": "Standard Monthly", "price": 1000 },
    "startDate": "2024-01-01",
    "endDate": "2024-01-31",
    "status": "active",
    "freezeHistory": []
  }
}
```

### 2.3 Create Subscription (Assign Package)

Assigns a package to a member, creates an invoice, and records payment.

**Endpoint:** `POST /subscriptions`

**Request Body:**
| Field | Type | Required | Description |
| :--- | :--- | :--- | :--- |
| `memberId` | `integer` | Yes | ID of the member |
| `packageId` | `integer` | Yes | ID of the package |
| `startDate` | `date` | No | Start date (YYYY-MM-DD), defaults to today |
| `paymentMethod` | `string` | No | `cash`, `card`, `upi` (default: `cash`) |
| `discountAmount` | `number` | No | Discount applied |
| `transactionRef` | `string` | No | Reference ID for online payments |

**Response (201 Created):**

```json
{
  "success": true,
  "data": {
    "subscription": { "id": 102, "status": "active", ... },
    "invoice": { "id": 5001, "totalAmount": 1000, "status": "Paid" }
  }
}
```

### 2.4 Freeze Subscription

Freezes an active subscription.

**Endpoint:** `POST /subscriptions/:id/freeze`

**Request Body:**

```json
{
  "reason": "Medical emergency"
}
```

### 2.5 Unfreeze Subscription

Unfreezes a frozen subscription and extends the end date.

**Endpoint:** `POST /subscriptions/:id/unfreeze`

### 2.6 Renew Subscription

Renews a subscription by creating a new one starting after the current end date.

**Endpoint:** `POST /subscriptions/:id/renew`

**Request Body:**

```json
{
  "paymentMethod": "upi",
  "discountAmount": 0
}
```

### 2.7 Get Member's Active Subscription

Helper to quickly check if a member has a valid plan.

**Endpoint:** `GET /subscriptions/member/:memberId`

**Response:** Returns the active subscription object or null.
