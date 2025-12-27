-- ==========================================================
-- UNIVERSITY GYM MANAGEMENT ERP - PostgreSQL Schema
-- ==========================================================

-- Drop existing types if recreating
DROP TYPE IF EXISTS user_role CASCADE;
DROP TYPE IF EXISTS member_type CASCADE;
DROP TYPE IF EXISTS gender_type CASCADE;
DROP TYPE IF EXISTS sub_status CASCADE;
DROP TYPE IF EXISTS payment_method CASCADE;
DROP TYPE IF EXISTS unit_type CASCADE;
DROP TYPE IF EXISTS day_of_week CASCADE;

-- Create custom types
CREATE TYPE user_role AS ENUM ('super_admin', 'branch_manager', 'trainer', 'member');
CREATE TYPE member_type AS ENUM ('Student', 'Employee', 'Relative');
CREATE TYPE gender_type AS ENUM ('Male', 'Female', 'Other');
CREATE TYPE sub_status AS ENUM ('active', 'frozen', 'expired', 'cancelled');
CREATE TYPE payment_method AS ENUM ('cash', 'card', 'upi', 'bank_transfer');
CREATE TYPE unit_type AS ENUM ('g', 'ml', 'piece', 'cup');
CREATE TYPE day_of_week AS ENUM ('Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday');

-- Updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ==========================================================
-- STEP 1: GYM BRANCHES
-- ==========================================================
CREATE TABLE gym_branches (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  code VARCHAR(20) UNIQUE NOT NULL,
  address TEXT,
  phone VARCHAR(20),
  email VARCHAR(100),
  manager_name VARCHAR(100),
  status BOOLEAN DEFAULT TRUE,
  priority INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER update_gym_branches_modtime BEFORE UPDATE ON gym_branches 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ==========================================================
-- STEP 2: USERS (Staff + Members)
-- ==========================================================
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email VARCHAR(150) UNIQUE NOT NULL,
  password_hash VARCHAR(255),
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50),
  phone VARCHAR(20),
  role user_role DEFAULT 'member',
  home_branch_id INT REFERENCES gym_branches(id),
  
  -- Member specific fields
  member_type member_type,
  university_code VARCHAR(50),
  sponsor_employee_code VARCHAR(50),
  relationship_type VARCHAR(100),
  
  -- Personal stats
  dob DATE,
  gender gender_type,
  address TEXT,
  emergency_contact_name VARCHAR(100),
  emergency_contact_phone VARCHAR(20),
  height_cm DECIMAL(5,2),
  weight_kg DECIMAL(5,2),
  blood_group VARCHAR(5),
  medical_history TEXT,
  profile_photo_url TEXT,
  
  -- Control
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER update_users_modtime BEFORE UPDATE ON users 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ==========================================================
-- STEP 3: PERMISSIONS (RBAC)
-- ==========================================================
CREATE TABLE permissions (
  id SERIAL PRIMARY KEY,
  role user_role NOT NULL,
  resource VARCHAR(50) NOT NULL,
  action VARCHAR(20) NOT NULL,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(role, resource, action)
);

-- ==========================================================
-- STEP 4: BILLING & SUBSCRIPTIONS
-- ==========================================================
CREATE TABLE packages (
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

CREATE TABLE subscriptions (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  package_id INT NOT NULL REFERENCES packages(id),
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  status sub_status DEFAULT 'active',
  frozen_start_date DATE,
  frozen_end_date DATE,
  freeze_reason TEXT,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER update_subscriptions_modtime BEFORE UPDATE ON subscriptions 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE invoices (
  id SERIAL PRIMARY KEY,
  invoice_number VARCHAR(50) UNIQUE NOT NULL,
  user_id INT NOT NULL REFERENCES users(id),
  subscription_id INT REFERENCES subscriptions(id),
  subtotal DECIMAL(10,2) NOT NULL,
  tax_amount DECIMAL(10,2) DEFAULT 0.00,
  discount_amount DECIMAL(10,2) DEFAULT 0.00,
  total_amount DECIMAL(10,2) NOT NULL,
  paid_amount DECIMAL(10,2) DEFAULT 0.00,
  due_amount DECIMAL(10,2) GENERATED ALWAYS AS (total_amount - paid_amount) STORED,
  status VARCHAR(20) DEFAULT 'Unpaid',
  generated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE payments (
  id SERIAL PRIMARY KEY,
  invoice_id INT NOT NULL REFERENCES invoices(id),
  amount DECIMAL(10,2) NOT NULL,
  method payment_method NOT NULL,
  transaction_ref VARCHAR(100),
  paid_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- STEP 5: BIOMETRIC LOGS
-- ==========================================================
CREATE TABLE attendance_logs (
  id BIGSERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id),
  branch_id INT REFERENCES gym_branches(id),
  biometric_id VARCHAR(50) NOT NULL,
  punch_time TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  direction VARCHAR(10) DEFAULT 'IN',
  is_synced BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE device_sync_logs (
  id SERIAL PRIMARY KEY,
  biometric_id VARCHAR(50),
  command_type VARCHAR(50),
  status VARCHAR(20),
  response_message TEXT,
  synced_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- STEP 6: DIET MODULE
-- ==========================================================
CREATE TABLE food_library (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  base_quantity DECIMAL(5,2) DEFAULT 100.00,
  base_unit unit_type DEFAULT 'g',
  calories DECIMAL(6,2),
  protein_g DECIMAL(5,2),
  carbs_g DECIMAL(5,2),
  fats_g DECIMAL(5,2),
  is_vegetarian BOOLEAN DEFAULT TRUE,
  status BOOLEAN DEFAULT TRUE,
  priority INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE diet_plans (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  creator_id INT REFERENCES users(id),
  target_calories INT,
  description TEXT,
  status BOOLEAN DEFAULT TRUE,
  priority INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER update_diet_plans_modtime BEFORE UPDATE ON diet_plans 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE diet_plan_details (
  id SERIAL PRIMARY KEY,
  diet_plan_id INT NOT NULL REFERENCES diet_plans(id) ON DELETE CASCADE,
  food_id INT REFERENCES food_library(id),
  custom_food_name VARCHAR(150),
  day_name day_of_week NOT NULL,
  meal_time VARCHAR(50) NOT NULL,
  quantity_amount DECIMAL(5,2),
  quantity_unit unit_type,
  instructions TEXT,
  sort_order INT
);

CREATE TABLE member_diet_assignments (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  diet_plan_id INT NOT NULL REFERENCES diet_plans(id),
  assigned_by INT REFERENCES users(id),
  start_date DATE NOT NULL,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- STEP 7: WORKOUT MODULE
-- ==========================================================
CREATE TABLE exercise_library (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  muscle_group VARCHAR(50),
  video_url TEXT,
  instructions TEXT,
  status BOOLEAN DEFAULT TRUE,
  priority INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE workout_plans (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  creator_id INT REFERENCES users(id),
  difficulty_level VARCHAR(20),
  status BOOLEAN DEFAULT TRUE,
  priority INT DEFAULT 0,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER update_workout_plans_modtime BEFORE UPDATE ON workout_plans 
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE workout_plan_details (
  id SERIAL PRIMARY KEY,
  workout_plan_id INT NOT NULL REFERENCES workout_plans(id) ON DELETE CASCADE,
  exercise_id INT NOT NULL REFERENCES exercise_library(id),
  day_name day_of_week NOT NULL,
  sets INT DEFAULT 3,
  reps VARCHAR(20) DEFAULT '12',
  rest_seconds INT DEFAULT 60,
  notes TEXT,
  sort_order INT
);

CREATE TABLE member_workout_assignments (
  id SERIAL PRIMARY KEY,
  user_id INT NOT NULL REFERENCES users(id),
  workout_plan_id INT NOT NULL REFERENCES workout_plans(id),
  assigned_by INT REFERENCES users(id),
  start_date DATE NOT NULL,
  end_date DATE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================================
-- INDEXES FOR PERFORMANCE
-- ==========================================================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_member_type ON users(member_type);
CREATE INDEX idx_users_branch ON users(home_branch_id);
CREATE INDEX idx_subscriptions_user ON subscriptions(user_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_attendance_user ON attendance_logs(user_id);
CREATE INDEX idx_attendance_branch ON attendance_logs(branch_id);
CREATE INDEX idx_attendance_time ON attendance_logs(punch_time);
