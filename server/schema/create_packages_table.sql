-- Create packages table
-- Run this in your PostgreSQL database

CREATE TABLE IF NOT EXISTS packages (
  id SERIAL PRIMARY KEY,
  branch_id INT REFERENCES gym_branches(id),
  name VARCHAR(100) NOT NULL,
  duration_days INT NOT NULL,
  base_price DECIMAL(10,2) NOT NULL,
  description TEXT,
  status BOOLEAN DEFAULT TRUE,
  priority INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Add some sample packages
INSERT INTO packages (name, duration_days, base_price, description, status) VALUES
('Premium Package', 90, 5000.00, 'Full access to all facilities for 3 months', true),
('Standard Package', 30, 2000.00, 'Basic gym access for 1 month', true),
('Student Package', 60, 3000.00, 'Special discount for students - 2 months', true),
('Annual Package', 365, 18000.00, 'Best value - Full year membership', true),
('Trial Package', 7, 500.00, 'One week trial package', true);
