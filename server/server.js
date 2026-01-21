const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const path = require('path');
const fs = require('fs');
const envFile = path.join(__dirname, '.env.development');

if (fs.existsSync(envFile)) {
    require('dotenv').config({ path: envFile });
    console.log(`Loaded environment from ${envFile}`);
} else {
    require('dotenv').config();
    console.log('Loaded environment from .env');
}

// Import routes
const authRoutes = require('./routes/auth.routes');
const memberRoutes = require('./routes/member.routes');
const branchRoutes = require('./routes/branch.routes');
const packageRoutes = require('./routes/package.routes');
const subscriptionRoutes = require('./routes/subscription.routes');
const paymentRoutes = require('./routes/payment.routes');
const biometricsRoutes = require('./routes/biometrics.routes');
const dietRoutes = require('./routes/diet.routes');
const workoutRoutes = require('./routes/workout.routes');
const dashboardRoutes = require('./routes/dashboard.routes');

// Import Prisma Client
const prisma = require('./config/prismaClient');

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(helmet()); // Security headers
app.use(cors({
    origin: function (origin, callback) {
        const allowedOrigins = [
            'http://localhost:5173',
            'http://localhost:3000',
            'http://localhost:5000',
            'http://admin.gym.tmu.ac.in',
            'http://gym.tmu.ac.in',
            'https://admin.gym.tmu.ac.in',
            'https://gym.tmu.ac.in',
            // Add 127.0.0.1 variants just in case
            'http://127.0.0.1:5173',
            'http://127.0.0.1:3000',
            'http://127.0.0.1:5000'
        ];
        if (process.env.CLIENT_URL) {
            allowedOrigins.push(process.env.CLIENT_URL);
            if (process.env.CLIENT_URL.endsWith('/')) {
                allowedOrigins.push(process.env.CLIENT_URL.slice(0, -1));
            }
        }

        // Allow requests with no origin (like mobile apps or curl requests)
        if (!origin) return callback(null, true);

        // Allow any localhost origin in development
        if (process.env.NODE_ENV !== 'production' && (origin.includes('localhost') || origin.includes('127.0.0.1'))) {
            return callback(null, true);
        }

        if (allowedOrigins.indexOf(origin) === -1) {
            const msg = 'The CORS policy for this site does not allow access from the specified Origin.';
            console.error('BLOCKED CORS ORIGIN:', origin); // Log the blocked origin
            return callback(new Error(msg), false);
        }
        return callback(null, true);
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
}));
app.use(morgan('dev')); // Logging
app.use(express.json()); // Parse JSON bodies
app.use(express.urlencoded({ extended: true })); // Parse URL-encoded bodies

// Serve uploaded files with CORS headers
app.use('/uploads', (req, res, next) => {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET');
    res.setHeader('Cross-Origin-Resource-Policy', 'cross-origin');
    next();
});
app.use('/uploads', express.static(path.join(__dirname, 'uploads')));


// Health check route
app.get('/health', (req, res) => {
    res.json({
        success: true,
        message: 'Server is running',
        timestamp: new Date().toISOString(),
    });
});

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/members', memberRoutes);
app.use('/api/employees', require('./routes/employee.routes'));
app.use('/api/branches', branchRoutes);
app.use('/api/packages', packageRoutes);
app.use('/api/subscriptions', subscriptionRoutes);
app.use('/api/biometrics', biometricsRoutes);
app.use('/api/diet', dietRoutes);
app.use('/api/workout', workoutRoutes);
app.use('/api/dashboard', dashboardRoutes);
app.use('/api/rbac', require('./routes/rbac.routes'));
app.use('/api/validation', require('./routes/validation.routes'));
app.use('/api/shifts', require('./routes/shift.routes'));
app.use('/api/attendance', require('./routes/attendance.routes'));
app.use('/api/reports', require('./routes/reportRoutes'));
app.use('/api/integrations', require('./routes/integration.routes'));

// Mount specific /api routes (Payment) LAST because it matches root /api
app.use('/api', paymentRoutes);

// Initialize Subscription Service (Nightly Job)
const SubscriptionEnforcementService = require('./services/SubscriptionEnforcementService');
SubscriptionEnforcementService.init();

// Initialize User Sync Service (Nightly Job)
const { startUserSyncCron } = require('./cron/userSyncJob');
startUserSyncCron();

// Initialize Attendance Polling (Every 5 Minutes)
const cron = require('node-cron');
const AttendanceService = require('./services/AttendanceService');
cron.schedule('*/5 * * * *', async () => {
    try {
        console.log('[Cron] Starting scheduled attendance sync...');
        await AttendanceService.syncAllDevices();
    } catch (e) {
        console.error('[Cron] Attendance sync failed:', e);
    }
});

// Initialize Shift Enforcement Job (Every 15 Minutes)
const ShiftEnforcementJob = require('./cron/ShiftEnforcementJob');
ShiftEnforcementJob.init();

// 404 handler
app.use((req, res) => {
    res.status(404).json({
        success: false,
        message: 'Route not found',
    });
});

// Global error handler
app.use((err, req, res, next) => {
    console.error('Global error:', err);
    res.status(err.statusCode || 500).json({
        success: false,
        message: err.message || 'Internal server error',
        ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
    });
});

// Start server
// Start server only if not in test mode
if (process.env.NODE_ENV !== 'test') {
    app.listen(PORT, () => {
        console.log('');
        console.log('==============================================');
        console.log('  🏋️ University Gym ERP - Backend Server');
        console.log('==============================================');
        console.log(`  🚀 Server running on port ${PORT}`);
        console.log(`  🌍 Environment: ${process.env.NODE_ENV || 'development'}`);
        console.log(`  🔗 Health check: http://localhost:${PORT}/health`);
        console.log(`  📡 API base: http://localhost:${PORT}/api`);
        console.log('==============================================');
        console.log('');
    });
}

// Graceful shutdown
process.on('SIGTERM', async () => {
    console.log('SIGTERM received, closing server gracefully...');
    await prisma.$disconnect();
    process.exit(0);
});

process.on('SIGINT', async () => {
    console.log('SIGINT received, closing server gracefully...');
    await prisma.$disconnect();
    process.exit(0);
});

module.exports = app;
