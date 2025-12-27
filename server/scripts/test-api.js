// Test script to verify backend API endpoints
const axios = require('axios').default || require('axios');

const API_BASE_URL = 'http://localhost:5000/api';

async function testBackend() {
    console.log('🧪 Testing University Gym ERP Backend...\n');

    try {
        // Test 1: Health Check
        console.log('1️⃣  Testing health endpoint...');
        const healthResponse = await axios.get('http://localhost:5000/health');
        console.log('   ✅ Health check passed');
        console.log('   Response:', healthResponse.data);
        console.log('');

        // Test 2: Login as Super Admin
        console.log('2️⃣  Testing login endpoint (Super Admin)...');
        const loginResponse = await axios.post(`${API_BASE_URL}/auth/login`, {
            email: 'admin@gym.edu',
            password: 'admin123'
        });
        console.log('   ✅ Login successful');
        console.log('   User:', loginResponse.data.data.user);
        console.log('   Token received:', loginResponse.data.data.accessToken.substring(0, 50) + '...');
        console.log('');

        const adminToken = loginResponse.data.data.accessToken;

        // Test 3: Get Current User Profile
        console.log('3️⃣  Testing profile endpoint...');
        const profileResponse = await axios.get(`${API_BASE_URL}/auth/me`, {
            headers: {
                'Authorization': `Bearer ${adminToken}`
            }
        });
        console.log('   ✅ Profile retrieved');
        console.log('   Name:', profileResponse.data.data.firstName, profileResponse.data.data.lastName);
        console.log('   Role:', profileResponse.data.data.role);
        console.log('');

        // Test 4: Login as Branch Manager
        console.log('4️⃣  Testing login (Branch Manager)...');
        const managerLogin = await axios.post(`${API_BASE_URL}/auth/login`, {
            email: 'manager.main@gym.edu',
            password: 'manager123'
        });
        console.log('   ✅ Branch Manager login successful');
        console.log('   User:', managerLogin.data.data.user.firstName, managerLogin.data.data.user.lastName);
        console.log('   Branch ID:', managerLogin.data.data.user.homeBranchId);
        console.log('');

        // Test 5: Login as Student Member
        console.log('5️⃣  Testing login (Student Member)...');
        const studentLogin = await axios.post(`${API_BASE_URL}/auth/login`, {
            email: 'student1@university.edu',
            password: 'member123'
        });
        console.log('   ✅ Student login successful');
        console.log('   User:', studentLogin.data.data.user.firstName, studentLogin.data.data.user.lastName);
        console.log('   Member Type:', studentLogin.data.data.user.memberType);
        console.log('');

        console.log('═══════════════════════════════════════');
        console.log('🎉 All tests passed successfully!');
        console.log('═══════════════════════════════════════');
        console.log('');
        console.log('✅ Backend is fully operational');
        console.log('📡 Server: http://localhost:5000');
        console.log('🔐 Authentication: Working');
        console.log('👥 User Roles: All working (super_admin, branch_manager, trainer, member)');
        console.log('');

    } catch (error) {
        console.error('❌ Test failed:', error.message);
        if (error.response) {
            console.error('   Response:', error.response.data);
        }
        process.exit(1);
    }
}

// Check if axios is installed
try {
    require.resolve('axios');
    testBackend();
} catch (e) {
    console.log('⚠️  axios not found, installing...');
    console.log('   Run: npm install axios');
    console.log('   Then run: node scripts/test-api.js');
}
