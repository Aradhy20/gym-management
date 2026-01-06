-- Migration V4: Many-to-Many Relationships for Devices and Branches

BEGIN;

-- 1. Create User Branches Junction Table (for multi-location members)
CREATE TABLE IF NOT EXISTS user_branches (
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    branch_id INT REFERENCES gym_branches(id) ON DELETE CASCADE,
    assigned_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    assigned_by INT REFERENCES users(id),
    PRIMARY KEY (user_id, branch_id)
);

-- 2. Create Branch Devices Junction Table (for device mapping)
CREATE TABLE IF NOT EXISTS branch_devices (
    branch_id INT REFERENCES gym_branches(id) ON DELETE CASCADE,
    device_id INT REFERENCES biometric_devices(id) ON DELETE CASCADE,
    is_primary BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (branch_id, device_id)
);

-- 3. Migrate existing data:
--    - Copy users' home_branch_id to user_branches (as their primary branch)
INSERT INTO user_branches (user_id, branch_id)
SELECT id, home_branch_id FROM users 
WHERE home_branch_id IS NOT NULL
ON CONFLICT DO NOTHING;

--    - Copy biometric_devices' branch_id to branch_devices
INSERT INTO branch_devices (branch_id, device_id, is_primary)
SELECT branch_id, id, true FROM biometric_devices
WHERE branch_id IS NOT NULL
ON CONFLICT DO NOTHING;

-- 4. (Optional) We keep the original columns for now as "Primary/Home" reference, 
--    but the logic will rely on the junction tables.

COMMIT;
