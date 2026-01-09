# Dashboard API Documentation

## Get Dashboard Statistics

Retrieves comprehensive statistics for the dashboard, including member counts, subscription status, revenue trends, and recent activities. Data is filtered based on the authenticated user's role (e.g., Members see only their own data, Branch Managers see branch data).

**Endpoint:** `GET /api/dashboard/stats`  
**Authentication:** Required (Bearer Token)

### Query Parameters

| Parameter   | Type   | Required | Default | Description                                                                                   |
| :---------- | :----- | :------- | :------ | :-------------------------------------------------------------------------------------------- |
| `timeRange` | String | No       | `week`  | Time range for revenue trend analysis. <br>Accepted values: `today`, `week`, `month`, `year`. |

### Response Structure

The response follows the standard API format.

```json
{
  "success": true,
  "message": "Success",
  "data": {
    "members": { ... },
    "subscriptions": { ... },
    "revenue": { ... },
    "packages": [ ... ],
    "recentActivities": [ ... ],
    "extra": { ... }
  }
}
```

### Response Fields Detail

#### `members` Object

Overview of member statistics.

- `total` (Integer): Total number of members (or 1 for single member view).
- `active` (Integer): Count of currently active members.
- `newThisMonth` (Integer): Members joined in the last 30 days.
- `trend` (Array<Integer>): Array of 4 integers representing new member counts for each of the last 4 weeks.
- `byType` (Object): Breakdown of members by type.
  - `Student` (Integer)
  - `Employee` (Integer)
  - `Relative` (Integer)

#### `subscriptions` Object

Overview of subscription statuses.

- `active` (Integer): Number of active subscriptions.
- `expiringSoon` (Integer): Subscriptions expiring within the next 7 days.
- `revenueThisMonth` (Float): Total revenue generated this month (based on payments). _Note: Returns 0 for 'member' role._

#### `revenue` Object

- `trend` (Array<Object>): Data points for the revenue chart.
  - `date` (String): Label for the data point (e.g., "Mon", "10 AM", "Jan").
  - `revenue` (Float): Revenue amount for that period.

#### `packages` Array

List of top 5 performing packages.

- `name` (String): Name of the package.
- `count` (Integer): Number of active subscriptions for this package.

#### `recentActivities` Array

List of up to 15 recent significant events (e.g., new registrations).

- `id` (Integer): ID of the related entity (e.g., user ID).
- `type` (String): Type of activity (e.g., `new_member`).
- `title` (String): Short title of the event.
- `description` (String): Detailed description.
- `timestamp` (String): ISO 8601 timestamp of the event.

#### `extra` Object

Additional statistics for specific dashboard widgets.

- `memberPresentCount` (Integer): Number of unique members who attended today.
- `todayExpiryCount` (Integer): Subscriptions expiring today.
- `monthExpiryCount` (Integer): Subscriptions expiring this month.
- `todayCollection` (Float): Total payments collected today.
- `weekCollection` (Float): Total payments collected in the last 7 days.
- `pendingBalance` (Float): Total due amount from unpaid invoices.
- `upcomingBirthdays` (Array<Object>): List of users with birthdays in the next 7 days.
  - `id`, `first_name`, `last_name`, `dob`, `profile_photo_url`
- `upcomingAnniversaries` (Array<Object>): List of users with joining anniversaries in the next 7 days.
- `expensesTrend` (Array<Object>): Mock/Real data for expenses chart (similar structure to revenue trend).

### Error Codes

| Status Code | Code                    | Description                                             |
| :---------- | :---------------------- | :------------------------------------------------------ |
| **200**     | `OK`                    | Request was successful.                                 |
| **401**     | `Unauthorized`          | Invalid or missing JWT token. User is not logged in.    |
| **403**     | `Forbidden`             | User does not have permission to access dashboard data. |
| **500**     | `Internal Server Error` | Server failed to process the request.                   |

### Example Request

```http
GET /api/dashboard/stats?timeRange=month HTTP/1.1
Authorization: Bearer <your_token>
```

### Example Response (Success)

```json
{
  "success": true,
  "message": "Success",
  "data": {
    "members": {
      "total": 150,
      "active": 145,
      "newThisMonth": 12,
      "trend": [2, 5, 3, 2],
      "byType": {
        "Student": 80,
        "Employee": 50,
        "Relative": 20
      }
    },
    "subscriptions": {
      "active": 140,
      "expiringSoon": 5,
      "revenueThisMonth": 25000.0
    },
    "revenue": {
      "trend": [
        { "date": "Week 1", "revenue": 5000 },
        { "date": "Week 2", "revenue": 7000 }
      ]
    },
    "packages": [
      { "name": "Gold Tier", "count": 45 },
      { "name": "Silver Tier", "count": 30 }
    ],
    "recentActivities": [
      {
        "id": 101,
        "type": "new_member",
        "title": "New member registered",
        "description": "John Doe joined as Student",
        "timestamp": "2023-10-25T10:30:00.000Z"
      }
    ],
    "extra": {
      "memberPresentCount": 45,
      "todayExpiryCount": 2,
      "monthExpiryCount": 15,
      "todayCollection": 1500.0,
      "weekCollection": 12000.0,
      "pendingBalance": 500.0,
      "upcomingBirthdays": [],
      "upcomingAnniversaries": [],
      "expensesTrend": []
    }
  }
}
```
