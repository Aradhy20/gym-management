const pool = require('../config/db');

const updateAdminData = async () => {
    try {
        console.log('Starting admin data update...');

        // Update Super Admin (ID 1 / admin@gym.edu)
        // Filling missing fields: DOB, Gender, Address, Height, Weight
        const adminUpdate = await pool.query(`
            UPDATE users 
            SET 
                dob = '1985-01-01',
                gender = 'Male',
                address = 'University Administration Block, Main Campus',
                height_cm = 175.0,
                weight_kg = 75.0,
                blood_group = 'O+',
                emergency_contact_name = 'Admin Emergency',
                emergency_contact_phone = '+91-9999999999',
                updated_at = CURRENT_TIMESTAMP
            WHERE email = 'admin@gym.edu' AND (dob IS NULL OR address IS NULL)
            RETURNING email, first_name;
        `);
        console.log('Updated Super Admin:', adminUpdate.rows);

        // Update Branch Managers
        const managerUpdate = await pool.query(`
            UPDATE users 
            SET 
                dob = '1988-06-15',
                gender = 'Male',
                address = 'Gym Branch Office',
                height_cm = 172.0,
                weight_kg = 70.0,
                blood_group = 'B+',
                updated_at = CURRENT_TIMESTAMP
            WHERE role = 'branch_manager' AND (dob IS NULL OR address IS NULL)
            RETURNING email, first_name;
        `);
        console.log('Updated Managers:', managerUpdate.rows);

        // Update Trainers
        const trainerUpdate = await pool.query(`
            UPDATE users 
            SET 
                dob = '1992-03-20',
                gender = 'Female',
                address = 'Staff Quarters',
                height_cm = 165.0,
                weight_kg = 60.0,
                blood_group = 'A+',
                updated_at = CURRENT_TIMESTAMP
            WHERE role = 'trainer' AND (dob IS NULL OR address IS NULL)
            RETURNING email, first_name;
        `);
        console.log('Updated Trainers:', trainerUpdate.rows);

        console.log('Data update completed successfully.');
    } catch (error) {
        console.error('Error updating admin data:', error);
    } finally {
        await pool.end();
    }
};

updateAdminData();
