-- Transaction to ensure integrity
BEGIN;

-- 1. Create Roles Table
CREATE TABLE IF NOT EXISTS roles (
  id SERIAL PRIMARY KEY,
  name VARCHAR(50) UNIQUE NOT NULL,
  display_name VARCHAR(100),
  description TEXT,
  status BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 2. Create Permissions Table
CREATE TABLE IF NOT EXISTS permissions (
  id SERIAL PRIMARY KEY,
  slug VARCHAR(100) UNIQUE NOT NULL,
  resource VARCHAR(50) NOT NULL,
  action VARCHAR(50) NOT NULL,
  description TEXT,
  status BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- 3. Create Role-Permissions Join Table
CREATE TABLE IF NOT EXISTS role_permissions (
  role_id INT REFERENCES roles(id) ON DELETE CASCADE,
  permission_id INT REFERENCES permissions(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (role_id, permission_id)
);

-- 4. Seed Default Roles (based on previous ENUMs)
INSERT INTO roles (name, display_name, description) VALUES
('super_admin', 'Super Administrator', 'Full access to all system features'),
('branch_manager', 'Branch Manager', 'Manages specific branch operations'),
('trainer', 'Trainer', 'Gym trainer with access to assigned members and workouts'),
('member', 'Member', 'Standard gym member')
ON CONFLICT (name) DO NOTHING;

-- 5. Add role_id to users and migrate data
ALTER TABLE users ADD COLUMN IF NOT EXISTS role_id INT REFERENCES roles(id);

-- Update role_id based on the existing ENUM role
-- Casting to text effectively handles the ENUM comparison if needed, though direct comparison usually works.
UPDATE users SET role_id = (SELECT id FROM roles WHERE name = users.role::text);

-- 6. Modify Users Table constraints
-- We won't drop the 'role' column immediately to avoid breaking running code until code is updated. 
-- But we will make role_id NOT NULL after update if we want strictly enforced RBAC.
-- For now, let's keep it nullable until migration is verified, or enforce it if we trust the update.
-- Let's enforce it to ensure integrity.
-- ALTER TABLE users ALTER COLUMN role_id SET NOT NULL; 

-- 7. Insert Basic Permissions (Example set to get started)
INSERT INTO permissions (slug, resource, action, description) VALUES
('dashboard.view', 'dashboard', 'view', 'View dashboard statistics'),
('branch.view', 'branch', 'view', 'View branch details'),
('branch.create', 'branch', 'create', 'Create new branches'),
('branch.edit', 'branch', 'edit', 'Edit branch details'),
('branch.delete', 'branch', 'delete', 'Delete branches'),
('member.view', 'member', 'view', 'View member list'),
('member.create', 'member', 'create', 'Register new members'),
('member.edit', 'member', 'edit', 'Edit member details'),
('member.delete', 'member', 'delete', 'Delete members')
ON CONFLICT (slug) DO NOTHING;

-- 8. Assign Permissions to Super Admin (All permissions)
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.name = 'super_admin'
ON CONFLICT DO NOTHING;

COMMIT;
