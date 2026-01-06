-- ==========================================================
-- STEP 1: CREATE SHIFTS TABLE
-- ==========================================================
CREATE TABLE IF NOT EXISTS shifts (
  id SERIAL PRIMARY KEY,
  branch_id INT REFERENCES gym_branches(id),
  name VARCHAR(100) NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  description TEXT,
  status BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER update_shifts_modtime BEFORE UPDATE ON shifts 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ==========================================================
-- STEP 2: ENSURE BIOMETRIC DEVICES TABLE EXISTS & UPDATE
-- ==========================================================
CREATE TABLE IF NOT EXISTS biometric_devices (
  id SERIAL PRIMARY KEY,
  branch_id INT REFERENCES gym_branches(id),
  device_name VARCHAR(100) NOT NULL,
  device_type VARCHAR(50),
  location VARCHAR(100),
  ip_address VARCHAR(50),
  port INT DEFAULT 4370,
  username VARCHAR(100),
  password VARCHAR(100),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Add columns if they don't exist (safe migration)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='biometric_devices' AND column_name='ip_address') THEN
        ALTER TABLE biometric_devices ADD COLUMN ip_address VARCHAR(50);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='biometric_devices' AND column_name='port') THEN
        ALTER TABLE biometric_devices ADD COLUMN port INT DEFAULT 4370;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='biometric_devices' AND column_name='username') THEN
        ALTER TABLE biometric_devices ADD COLUMN username VARCHAR(100);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='biometric_devices' AND column_name='password') THEN
        ALTER TABLE biometric_devices ADD COLUMN password VARCHAR(100);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='biometric_devices' AND column_name='updated_at') THEN
        ALTER TABLE biometric_devices ADD COLUMN updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP;
        CREATE TRIGGER update_biometric_devices_modtime BEFORE UPDATE ON biometric_devices 
        FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
    END IF;
END $$;

-- ==========================================================
-- STEP 3: CREATE DEVICE MEMBERSHIP TABLE
-- ==========================================================
CREATE TABLE IF NOT EXISTS device_membership (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  device_id INT NOT NULL REFERENCES biometric_devices(id),
  group_id INT DEFAULT 1,
  is_blocked BOOLEAN DEFAULT FALSE,
  last_synced_at TIMESTAMPTZ,
  last_push_result TEXT,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(user_id, device_id)
);

CREATE TRIGGER update_device_membership_modtime BEFORE UPDATE ON device_membership 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ==========================================================
-- STEP 4: UPDATE USERS TABLE WITH SHIFT_ID
-- ==========================================================
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='users' AND column_name='shift_id') THEN
        ALTER TABLE users ADD COLUMN shift_id INT REFERENCES shifts(id);
    END IF;
END $$;
