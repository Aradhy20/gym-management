-- Migration V5: Device Shift Groups

BEGIN;

-- 1. Create table for mapping Shifts -> Device Groups
CREATE TABLE IF NOT EXISTS device_shift_groups (
    id SERIAL PRIMARY KEY,
    device_id INT NOT NULL REFERENCES biometric_devices(id) ON DELETE CASCADE,
    shift_id INT NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
    group_id INT NOT NULL, -- The specific group ID on the physical machine
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (device_id, shift_id),
    UNIQUE (device_id, group_id)
);

-- 2. Update device_membership to track the specific shift and group used
ALTER TABLE device_membership 
ADD COLUMN IF NOT EXISTS shift_id INT REFERENCES shifts(id),
ADD COLUMN IF NOT EXISTS group_id INT;

-- 3. Trigger/Logic note: 
-- When syncing, we will populate these columns.

COMMIT;
