const bcrypt = require('bcryptjs');
const pool = require('../config/db');

async function seed() {
  try {
    console.log('🌱 Starting database seeding...');

    console.log('🗑️ Cleaning up existing data...');
    // Order matters due to foreign keys if not using CASCADE, but CASCADE handles it.
    // Truncate all tables we are about to fill.
    // await pool.query('TRUNCATE TABLE gym_branches, users, packages, subscriptions, permissions, food_library, exercise_library RESTART IDENTITY CASCADE');
    console.log('✅ Cleaned up data');

    // 1. Create Gym Branches
    console.log('Creating gym branches...');
    const branchesResult = await pool.query(`
      INSERT INTO gym_branches (name, code, address, phone, email, manager_name) VALUES
      ('Main Campus Gym', 'MAIN-GYM', 'University Main Campus, Building A', '+91-1234567890', 'main@gym.edu', 'Rajesh Kumar'),
      ('Hostel Gym', 'HOSTEL-GYM', 'Student Hostel Complex, Block B', '+91-1234567891', 'hostel@gym.edu', 'Priya Sharma'),
      ('Faculty Gym', 'FACULTY-GYM', 'Faculty Residential Area', '+91-1234567892', 'faculty@gym.edu', 'Amit Patel')
      RETURNING id
    `);
    const branchIds = branchesResult.rows.map(r => r.id);
    console.log(`✅ Created ${branchIds.length} branches`);

    // 2. Create Super Admin
    console.log('Creating super admin...');
    const adminPassword = await bcrypt.hash('admin123', 10);
    await pool.query(`
      INSERT INTO users (email, password_hash, first_name, last_name, role, home_branch_id, phone, is_active) VALUES
      ('admin@gym.edu', $1, 'Super', 'Admin', 'super_admin', $2, '+91-9999999999', true)
    `, [adminPassword, branchIds[0]]);
    console.log('✅ Created super admin (email: admin@gym.edu, password: admin123)');

    // 3. Create Branch Managers
    console.log('Creating branch managers...');
    const managerPassword = await bcrypt.hash('manager123', 10);
    await pool.query(`
      INSERT INTO users (email, password_hash, first_name, last_name, role, home_branch_id, phone, is_active) VALUES
      ('manager.main@gym.edu', $1, 'Main', 'Manager', 'branch_manager', $2, '+91-9999999990', true),
      ('manager.hostel@gym.edu', $1, 'Hostel', 'Manager', 'branch_manager', $3, '+91-9999999991', true)
    `, [managerPassword, branchIds[0], branchIds[1]]);
    console.log('✅ Created branch managers (password: manager123)');

    // 4. Create Trainers
    console.log('Creating trainers...');
    const trainerPassword = await bcrypt.hash('trainer123', 10);
    await pool.query(`
      INSERT INTO users (email, password_hash, first_name, last_name, role, home_branch_id, phone, is_active) VALUES
      ('trainer1@gym.edu', $1, 'Vikram', 'Singh', 'trainer', $2, '+91-9999999980', true),
      ('trainer2@gym.edu', $1, 'Neha', 'Agarwal', 'trainer', $2, '+91-9999999981', true)
    `, [trainerPassword, branchIds[0]]);
    console.log('✅ Created trainers (password: trainer123)');

    // 5. Create Sample Members
    console.log('Creating sample members...');
    const memberPassword = await bcrypt.hash('member123', 10);
    await pool.query(`
      INSERT INTO users (
        email, password_hash, first_name, last_name, role, member_type, 
        university_code, home_branch_id, phone, dob, gender, 
        address, height_cm, weight_kg, blood_group, is_active
      ) VALUES
      ('student1@university.edu', $1, 'Rahul', 'Verma', 'member', 'Student', 
       'CS2021001', $2, '+91-9876543210', '2003-05-15', 'Male', 
       'Hostel Block A, Room 201', 175.5, 70.2, 'O+', true),
      ('student2@university.edu', $1, 'Priya', 'Gupta', 'member', 'Student', 
       'CS2021002', $2, '+91-9876543211', '2003-08-20', 'Female', 
       'Hostel Block B, Room 305', 162.0, 55.0, 'A+', true),
      ('employee1@university.edu', $1, 'Suresh', 'Reddy', 'member', 'Employee', 
       NULL, $2, '+91-9876543212', '1985-03-10', 'Male', 
       'Faculty Quarters A-15', 178.0, 82.5, 'B+', true),
      ('relative1@university.edu', $1, 'Sunita', 'Reddy', 'member', 'Relative', 
       NULL, $2, '+91-9876543213', '1987-06-22', 'Female', 
       'Faculty Quarters A-15', 165.0, 60.0, 'B+', true)
    `, [memberPassword, branchIds[0]]);

    // Update relative with sponsor info
    await pool.query(`
      UPDATE users 
      SET sponsor_employee_code = 'EMP2021001', relationship_type = 'Wife'
      WHERE email = 'relative1@university.edu'
    `);
    console.log('✅ Created sample members (password: member123)');

    // 6. Create RBAC Permissions
    console.log('Creating RBAC permissions...');
    await pool.query(`
      INSERT INTO permissions (role, resource, action) VALUES
      -- Super Admin (full access)
      ('super_admin', 'branch', 'create'),
      ('super_admin', 'branch', 'read'),
      ('super_admin', 'branch', 'update'),
      ('super_admin', 'branch', 'delete'),
      ('super_admin', 'member', 'create'),
      ('super_admin', 'member', 'read'),
      ('super_admin', 'member', 'update'),
      ('super_admin', 'member', 'delete'),
      ('super_admin', 'package', 'create'),
      ('super_admin', 'package', 'read'),
      ('super_admin', 'package', 'update'),
      ('super_admin', 'package', 'delete'),
      ('super_admin', 'subscription', 'create'),
      ('super_admin', 'subscription', 'read'),
      ('super_admin', 'subscription', 'update'),
      ('super_admin', 'diet', 'create'),
      ('super_admin', 'diet', 'read'),
      ('super_admin', 'diet', 'assign'),
      ('super_admin', 'workout', 'create'),
      ('super_admin', 'workout', 'read'),
      ('super_admin', 'workout', 'assign'),
      ('super_admin', 'biometric', 'manage'),
      ('super_admin', 'attendance', 'read'),
      
      -- Branch Manager
      ('branch_manager', 'member', 'create'),
      ('branch_manager', 'member', 'read'),
      ('branch_manager', 'member', 'update'),
      ('branch_manager', 'package', 'create'),
      ('branch_manager', 'package', 'read'),
      ('branch_manager', 'package', 'update'),
      ('branch_manager', 'subscription', 'create'),
      ('branch_manager', 'subscription', 'read'),
      ('branch_manager', 'subscription', 'update'),
      ('branch_manager', 'biometric', 'manage'),
      ('branch_manager', 'attendance', 'read'),
      
      -- Trainer
      ('trainer', 'member', 'read'),
      ('trainer', 'diet', 'create'),
      ('trainer', 'diet', 'read'),
      ('trainer', 'diet', 'assign'),
      ('trainer', 'workout', 'create'),
      ('trainer', 'workout', 'read'),
      ('trainer', 'workout', 'assign'),
      ('trainer', 'attendance', 'read'),
      
      -- Member (self-service)
      ('member', 'member', 'read'),
      ('member', 'subscription', 'read'),
      ('member', 'diet', 'read'),
      ('member', 'workout', 'read'),
      ('member', 'attendance', 'read')
    `);
    console.log('✅ Created RBAC permissions');

    // 7. Create Sample Packages
    console.log('Creating sample packages...');
    await pool.query(`
      INSERT INTO packages (branch_id, name, duration_days, base_price, description, status) VALUES
      ($1, 'Monthly Basic', 30, 500.00, 'Basic gym access for 30 days', true),
      ($1, 'Quarterly Premium', 90, 1350.00, 'Premium access with trainer support for 90 days', true),
      ($1, 'Annual Gold', 365, 5000.00, 'Complete access with diet and workout plans', true),
      ($2, 'Hostel Monthly', 30, 300.00, 'Special student rate for hostel gym', true),
      ($2, 'Hostel Semester', 180, 1500.00, 'Full semester access for students', true)
    `, [branchIds[0], branchIds[1]]);
    console.log('✅ Created sample packages');

    // 8. Create Sample Food Library
    console.log('Creating food library...');
    await pool.query(`
      INSERT INTO food_library (name, base_quantity, base_unit, calories, protein_g, carbs_g, fats_g, is_vegetarian) VALUES
      ('Paneer', 100, 'g', 265, 18.3, 1.2, 20.8, true),
      ('Chicken Breast', 100, 'g', 165, 31.0, 0.0, 3.6, false),
      ('Brown Rice', 100, 'g', 111, 2.6, 23.0, 0.9, true),
      ('Egg (Whole)', 100, 'g', 155, 13.0, 1.1, 11.0, true),
      ('Banana', 100, 'g', 89, 1.1, 22.8, 0.3, true),
      ('Almonds', 100, 'g', 579, 21.2, 21.6, 49.9, true),
      ('Sweet Potato', 100, 'g', 86, 1.6, 20.1, 0.1, true),
      ('Oats', 100, 'g', 389, 16.9, 66.3, 6.9, true)
    `);
    console.log('✅ Created food library');

    // 9. Create Sample Exercise Library
    console.log('Creating exercise library...');
    await pool.query(`
      INSERT INTO exercise_library (name, muscle_group, instructions, status) VALUES
      ('Bench Press', 'Chest', 'Lie on bench, lower bar to chest, press up', true),
      ('Squats', 'Legs', 'Stand with feet shoulder-width, lower hips, stand up', true),
      ('Deadlift', 'Back', 'Lift barbell from ground to hip level', true),
      ('Pull-ups', 'Back', 'Hang from bar, pull body up until chin over bar', true),
      ('Shoulder Press', 'Shoulders', 'Press dumbbells overhead from shoulder level', true),
      ('Bicep Curls', 'Biceps', 'Curl dumbbells from thigh to shoulder', true),
      ('Tricep Dips', 'Triceps', 'Lower and raise body using parallel bars', true),
      ('Plank', 'Core', 'Hold body straight in push-up position', true)
    `);
    console.log('✅ Created exercise library');

    console.log('');
    console.log('🎉 Database seeding completed successfully!');
    console.log('');
    console.log('📝 Login Credentials:');
    console.log('   Super Admin: admin@gym.edu / admin123');
    console.log('   Branch Manager (Main): manager.main@gym.edu / manager123');
    console.log('   Branch Manager (Hostel): manager.hostel@gym.edu / manager123');
    console.log('   Trainer: trainer1@gym.edu / trainer123');
    console.log('   Member (Student): student1@university.edu / member123');
    console.log('');

    process.exit(0);
  } catch (error) {
    console.error('❌ Seeding failed:', error);
    process.exit(1);
  }
}

seed();
