-- Fix attendance_logs table schema incompatibility
-- The existing table has biometric_id (varchar) and lacks raw_data/punch_type
-- We will drop it and recreate it to match the AttendanceService requirements

DROP TABLE IF EXISTS attendance_logs;

CREATE TABLE attendance_logs (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    device_id INTEGER REFERENCES biometric_devices(id),
    punch_time TIMESTAMP WITH TIME ZONE NOT NULL,
    punch_type VARCHAR(50) DEFAULT 'General', -- CheckIn, CheckOut, General
    raw_data TEXT, -- For debugging
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, punch_time) -- Prevent duplicate processing
);
