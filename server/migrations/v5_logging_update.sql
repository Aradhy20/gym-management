ALTER TABLE device_sync_logs 
ADD COLUMN request_xml TEXT,
ADD COLUMN endpoint VARCHAR(200);
