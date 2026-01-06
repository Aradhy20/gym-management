DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='biometric_devices' AND column_name='serial_number') THEN
        ALTER TABLE biometric_devices ADD COLUMN serial_number VARCHAR(100);
    END IF;
END $$;
