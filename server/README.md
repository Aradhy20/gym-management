# University Gym ERP - Backend Server

Backend REST API for the University Gym Management ERP system.

## Tech Stack

- **Runtime**: Node.js
- **Framework**: Express.js
- **Database**: PostgreSQL
- **Authentication**: JWT (JSON Web Tokens)
- **Password Hashing**: bcryptjs

## Prerequisites

- Node.js (v14 or higher)
- PostgreSQL (v12 or higher)
- npm or yarn

## Setup Instructions

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment Variables

Copy `.env.example` to `.env` and update the values:

```bash
cp .env.example .env
```

**Important**: Update these values in `.env`:

- `DB_PASSWORD` - Your PostgreSQL password
- `JWT_SECRET` - Strong random string for production
- `JWT_REFRESH_SECRET` - Different strong random string

### 3. Create Database

```bash
# Log into PostgreSQL
psql -U postgres

# Create database
CREATE DATABASE gym_erp;

# Exit psql
\q
```

### 4. Run Database Schema

```bash
psql -U postgres -d gym_erp -f schema/schema.sql
```

### 5. Seed Database (Optional)

```bash
npm run seed
```

This will create:

- 3 Gym branches
- Super admin, branch managers, trainers
- Sample members (students, employees, relatives)
- RBAC permissions
- Sample packages
- Food library (8 items)
- Exercise library (8 exercises)

**Default Login Credentials:**

- Super Admin: `admin@gym.edu` / `admin123`
- Branch Manager (Main): `manager.main@gym.edu` / `manager123`
- Trainer: `trainer1@gym.edu` / `trainer123`
- Student: `student1@university.edu` / `member123`

### 6. Start Server

```bash
# Development (with auto-reload)
npm run dev

# Production
npm start
```

Server will run on `http://localhost:5000`

## API Endpoints

### Authentication

| Method | Endpoint             | Auth | Description                 |
| ------ | -------------------- | ---- | --------------------------- |
| POST   | `/api/auth/login`    | ❌   | Login user                  |
| GET    | `/api/auth/me`       | ✅   | Get current user profile    |
| POST   | `/api/auth/refresh`  | ❌   | Refresh access token        |
| POST   | `/api/auth/register` | ✅   | Register staff (admin only) |

### Health Check

| Method | Endpoint  | Auth | Description          |
| ------ | --------- | ---- | -------------------- |
| GET    | `/health` | ❌   | Server health status |

## Project Structure

```
server/
├── config/
│   └── db.js              # PostgreSQL connection
├── controllers/
│   └── AuthController.js  # Authentication logic
├── middleware/
│   ├── auth.js            # JWT verification
│   └── rbac.js            # Permission checking
├── routes/
│   └── auth.routes.js     # Auth endpoints
├── services/
│   └── JwtService.js      # JWT utilities
├── utils/
│   ├── response.js        # Response formatter
│   └── errors.js          # Custom error classes
├── schema/
│   └── schema.sql         # Database schema
├── seeds/
│   └── seed.js            # Seed data script
├── .env                   # Environment variables
├── .env.example           # Example env file
├── server.js              # Main server file
└── package.json
```

## Environment Variables

See `.env.example` for all available variables.

Key variables:

- `PORT` - Server port (default: 5000)
- `DB_*` - Database connection details
- `JWT_SECRET` - Secret for access tokens
- `JWT_REFRESH_SECRET` - Secret for refresh tokens
- `CLIENT_URL` - Frontend URL for CORS

## Development

### Adding New Routes

1. Create controller in `controllers/`
2. Create routes in `routes/`
3. Import and use in `server.js`

### Using RBAC

```javascript
const { can } = require("../middleware/rbac");

router.post(
  "/members",
  authMiddleware,
  can("member.create"),
  MemberController.create
);
```

## Testing

Test the API using:

- Postman
- Thunder Client (VS Code extension)
- curl

Example:

```bash
# Login
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@gym.edu","password":"admin123"}'
```

## Troubleshooting

### Database connection error

- Verify PostgreSQL is running
- Check `.env` database credentials
- Ensure `gym_erp` database exists

### JWT token errors

- Verify `.env` has `JWT_SECRET` set
- Check token is sent in `Authorization: Bearer <token>` header

### Permission denied errors

- Run seed script to create RBAC permissions
- Verify user has correct role and permissions

## License

MIT
