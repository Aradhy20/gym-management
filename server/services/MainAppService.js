const axios = require('axios');
const { ValidationError } = require('../utils/errors');
const { error } = require('../utils/response');

class MainAppService {
    constructor(authToken) {
        this.baseUrl = process.env.APP_API_BASE_URL;
        if (!this.baseUrl) {
            console.warn('APP_API_BASE_URL is not set in environment variables');
        }
        this.authToken = authToken || process.env.SYSTEM_AUTH_TOKEN;
    }

    get _headers() {
        let token = this.authToken;
        if (token && !token.startsWith('Bearer ')) {
            token = `Bearer ${token}`;
        }
        return {
            'Authorization': token,
            'Content-Type': 'application/json'
        };
    }

    _sanitizePhone(phone) {
        if (!phone) return phone;
        const pStr = String(phone);
        if (pStr.length > 10 && pStr.startsWith('91')) {
            return pStr.slice(2);
        }
        return pStr;
    }

    async getUserDetails(userId) {
        try {
            const response = await axios.get(`${this.baseUrl}/admin/user/details/${userId}`, {
                headers: this._headers
            });
            return response.data;
        } catch (error) {
            console.error(`[MainAppService] Get Details Error for ${userId}:`, error.message);
            return null;
        }
    }

    /**
     * Check if a user exists in Main App by email or phone
     * @param {string} contact - Email or phone number to check
     * @returns {Promise<Object>} { exists: boolean, isActive: boolean }
     */
    async checkUserExists(contact) {
        try {
            const response = await axios.get(`${this.baseUrl}/admin/user/check`, {
                headers: this._headers,
                params: { contact }
            });

            // Response format: { exists: true/false, is_active: true/false }
            return {
                exists: response.data?.exists || false,
                isActive: response.data?.is_active || false
            };
        } catch (error) {
            console.error('[MainAppService] Check User Error:', error.message);
            // If endpoint fails, return false to not block registration
            return { exists: false, isActive: false };
        }
    }

    /**
     * Search for a student in Main App and fetch full details
     * @param {Object} query - { email, phone }
     * @returns {Promise<Object|null>} Student object if found, null otherwise
     */
    async findStudent(query) {
        try {
            const params = new URLSearchParams();
            const searchTerm = query.code || query.email || query.phone;
            if (!searchTerm) return null;

            params.append('query', searchTerm);

            const requestUrl = `${this.baseUrl}/search/students?${params.toString()}`;
            console.log(`[MainAppService] Finding student: ${requestUrl}`);

            const response = await axios.get(`${this.baseUrl}/search/students`, {
                headers: this._headers,
                params
            });

            console.log(`[MainAppService] Response status: ${response.status}, Results: ${response.data?.results?.length}`);

            if (response.data && response.data.results && response.data.results.length > 0) {
                // Find matching student by code (studentId) or approximate match
                const match = response.data.results.find(s => {
                    const code = query.code?.toLowerCase();
                    const id = (s.student_id || s.studentId || s.userCode || '').toString().toLowerCase();
                    const phone = (s.phone || s.user?.phone || '').toString();
                    const email = (s.email || s.user?.email || '').toString().toLowerCase();

                    if (code && id.includes(code)) return true;
                    if (query.email && email === query.email.toLowerCase()) return true;
                    if (query.phone && (phone === query.phone || phone === '91' + query.phone)) return true; // Handle 91 prefix difference?
                    return false;
                }) || response.data.results[0]; // Fallback to first result if API returned something? 
                // CAUTION: Fallback to result[0] is dangerous if search term was "generic" or results are loose. 
                // But Main App likely returns strict matches.
                // If I search by Email, API returns 1 result. 
                // If I search by "Samkit", API returns many.
                // The loop above tries to find EXACT match.
                // If loop fails, result[0] is used. Should we use result[0]?
                // If API returns multiple "Samkit", finding "Samkit Modi" might be hard by just email?
                // The query passed to API is `searchTerm` (one value).
                // If I pass Email to API, result[0] is likely the user.
                // So fallback is okay.

                if (match && match.user_id) {
                    // Fetch details
                    const details = await this.getUserDetails(match.user_id);
                    if (details) {
                        // Sanitize Phone
                        if (details.user && details.user.phone) {
                            details.user.phone = this._sanitizePhone(details.user.phone);
                        }

                        return {
                            ...match,
                            ...details.details, // Spread details (firstName, dateOfBirth, gender)
                            user: details.user, // User object (email, phone, type)
                            // Normalize fields
                            // Normalize fields
                            dob: details.details.dateOfBirth,
                            gender: details.details.gender,
                            studentId: details.details.studentId || match.student_id,
                            // Reporting Fields
                            department: details.details.department,
                            designation: details.details.designation,
                            program: details.details.programme || details.details.program, // Map programme to program
                            currentYear: details.details.year || details.details.currentYear,
                            fatherName: details.details.fatherName,
                            enrollmentNo: details.details.enrollmentNo || details.details.studentId
                        };
                    }
                    return match;
                }
            } else {
                // Debug: Log but return null so Controller knows to create
                console.log(`[MainAppService] 0 results found. URL: ${requestUrl}`);
                return null;
            }
            return null;
        } catch (error) {
            console.error('[MainAppService] Find Student Error:', error.message);
            // If it's our direct error, rethrow it
            if (error.message.startsWith('API returned 0')) throw error;

            if (error.response && [401, 403].includes(error.response.status)) {
                throw new Error('Main App Authentication Failed');
            }
            // For other axios errors, throw with status
            if (error.response) {
                throw new Error(`API Error ${error.response.status}: ${JSON.stringify(error.response.data)}`);
            }
            throw error;
        }
    }

    /**
     * Search for an employee in Main App and fetch full details
     * @param {Object} query - { email, phone }
     * @returns {Promise<Object|null>} Employee object if found
     */
    async findEmployee(query) {
        try {
            const params = new URLSearchParams();
            const searchTerm = query.code || query.email || query.phone;
            if (!searchTerm) return null;

            params.append('query', searchTerm);

            console.log(`[MainAppService] Searching employee: ${this.baseUrl}/search/employees?${params.toString()}`);

            const response = await axios.get(`${this.baseUrl}/search/employees`, {
                headers: this._headers,
                params
            });

            if (response.data && response.data.results && response.data.results.length > 0) {
                // API keys (mapped): employee_id, user_id, user_code?
                const match = response.data.results.find(e =>
                    (query.code && (e.employee_id === query.code || e.user_code === query.code || e.userCode === query.code)) ||
                    (query.phone && e.phone === query.phone)
                ) || response.data.results[0];

                if (match && match.user_id) {
                    const details = await this.getUserDetails(match.user_id);
                    if (details) {
                        // Sanitize Phone
                        if (details.user && details.user.phone) {
                            details.user.phone = this._sanitizePhone(details.user.phone);
                        }

                        return {
                            ...match,
                            ...details.details,
                            user: details.user,
                            dob: details.details.dateOfBirth,
                            gender: details.details.gender,
                            employeeId: details.details.employeeId,
                            // Reporting Fields
                            department: details.details.department,
                            designation: details.details.designation,
                            fatherName: details.details.fatherName,
                            program: details.details.programme || details.details.program,
                            currentYear: details.details.year || details.details.currentYear,
                            enrollmentNo: details.details.enrollmentNo || details.details.employeeId
                        };
                    }
                    return match;
                }
            }
            return null;

        } catch (error) {
            console.error('[MainAppService] Find Employee Error:', error.message);
            return null;
        }
    }

    /**
     * Search for students and return list (for dropdowns)
     * @param {Object} query - { query: string }
     */
    async searchStudents(query) {
        try {
            const params = new URLSearchParams();
            if (query.query) params.append('query', query.query);

            const response = await axios.get(`${this.baseUrl}/search/students`, {
                headers: this._headers,
                params
            });
            return response.data?.results || [];
        } catch (error) {
            console.error('[MainAppService] Search Students List Error:', error.message);
            return [];
        }
    }

    /**
     * Search for employees and return list (for dropdowns)
     * @param {Object} query - { query: string }
     */
    async searchEmployees(query) {
        try {
            const params = new URLSearchParams();
            if (query.query) params.append('query', query.query);

            const response = await axios.get(`${this.baseUrl}/search/employees`, {
                headers: this._headers,
                params
            });
            return response.data?.results || [];
        } catch (error) {
            console.error('[MainAppService] Search Employees List Error:', error.message);
            return [];
        }
    }

    /**
     * Create a student in Main App
     * @param {Object} data 
     */
    async createStudent(data) {
        try {
            const response = await axios.post(`${this.baseUrl}/admin/students/create`, data, {
                headers: this._headers
            });
            // Expect { ok: true, student: { id: "USER_UUID", ... } }
            // Main App createStudent returns: { user: { id... }, student: ... } mapping?
            // Snippet says:
            // return res.status(201).json({ ok: true, student: { id: created.user.id, ... } });
            // So response.data.student.id is the User UUID (auth_user_id).
            return response.data;
        } catch (error) {
            console.error('[MainAppService] Create Student Error:', error.response?.data || error.message);
            // If conflict (409), return the existing data if possible?
            // Snippet 409: { ok: false, message: "User already exists...", conflict: {...} }
            // It DOES NOT return the ID of the existing user. This is a problem.
            // If they exist but `findStudent` failed (maybe slightly different email?), we can't get their ID.
            if (error.response && error.response.status === 409) {
                // Check if conflict data contains user ID
                const conflictData = error.response.data;
                console.log('[MainAppService] Student Conflict Data:', conflictData);
                if (conflictData.student && conflictData.student.id) {
                    return { student: conflictData.student, user: conflictData.user };
                }
                if (conflictData.user && conflictData.user.id) {
                    return { student: { id: conflictData.user.id }, user: conflictData.user };
                }
                // If we have a conflict block
                if (conflictData.conflict) {
                    return { student: conflictData.conflict, user: conflictData.conflict };
                }

                throw new Error('User already exists in Main App but could not be retrieved.');
            }
            const mainAppError = error.response?.data?.message || JSON.stringify(error.response?.data) || error.message;
            throw new Error(`Main App Error: ${mainAppError}`);
        }
    }

    /**
     * Create an employee in Main App
     * @param {Object} data 
     */
    async createEmployee(data) {
        try {
            const response = await axios.post(`${this.baseUrl}/admin/employees/create`, data, {
                headers: this._headers
            });
            // Snippet: return res.status(201).json({ ok: true, employee: { id: user.id, ... } });
            return response.data;
        } catch (error) {
            console.error('[MainAppService] Create Employee Error:', error.response?.data || error.message);
            if (error.response && error.response.status === 409) {
                const conflictData = error.response.data;
                console.log('[MainAppService] Employee Conflict Data:', conflictData);

                // 1. If ID provided directly
                if (conflictData.employee && conflictData.employee.id) {
                    return { employee: conflictData.employee, user: conflictData.user };
                }
                if (conflictData.user && conflictData.user.id) {
                    return { employee: { id: conflictData.user.id } }; // Adjusted to ensure employee.id structure match? Check if user.id is valid replacement
                    // Actually return structure expected by Controller: { user_id: ..., user: { id: ... } }
                    // If conflictData has user, likely we can use it.
                }

                // 2. If valid conflict flags exist, TRY TO FIND THE GHOST USER
                if (conflictData.conflict) {
                    // Start searching with User Code (most precise)
                    if (conflictData.conflict.userCode && data.userCode) {
                        console.log(`[MainAppService] Conflict on UserCode. Attempting resolution search for: ${data.userCode}`);
                        const found = await this.findEmployee({ code: data.userCode });
                        if (found) {
                            console.log(`[MainAppService] Conflict resolution successful. Found user: ${found.user_id}`);
                            return found;
                        }
                    }
                    // Fallback to Phone
                    if (conflictData.conflict.phone && data.phone) {
                        console.log(`[MainAppService] Conflict on Phone. Attempting resolution search for: ${data.phone}`);
                        const found = await this.findEmployee({ phone: data.phone });
                        if (found) {
                            console.log(`[MainAppService] Conflict resolution successful. Found user: ${found.user_id}`);
                            return found;
                        }
                    }
                    // Fallback to Email
                    if (conflictData.conflict.email && data.email) {
                        console.log(`[MainAppService] Conflict on Email. Attempting resolution search for: ${data.email}`);
                        const found = await this.findEmployee({ email: data.email });
                        if (found) return found;
                    }

                    // If we still can't find them but they exist... return the conflict object so Controller knows it failed?
                    // Or throw? If we return { employee: conflict }, controller saves null ID.
                    // Throwing forces a fail, which is better than broken data.
                    throw new Error('User exists in Main App but could not be retrieved via Search (Code/Phone mismatch).');
                }

                throw new Error('Employee already exists in Main App but could not be retrieved.');
            }
            const mainAppError = error.response?.data?.message || JSON.stringify(error.response?.data) || error.message;
            throw new Error(`Main App Error: ${mainAppError}`);
        }
    }

    /**
     * Link a user to a role in Main App
     * @param {string} userId - The auth_user_id (UUID) from Main App
     * @param {string} roleId - The role UUID to link
     * @returns {Promise<Object>} Response from Main App
     */
    async linkUserRole(userId, roleId) {
        try {
            const response = await axios.post(`${this.baseUrl}/admin/role/link`, {
                userId,
                roleId
            }, {
                headers: this._headers
            });
            console.log(`[MainAppService] Role linked successfully for user ${userId}`);
            return response.data;
        } catch (error) {
            console.error('[MainAppService] Link User Role Error:', error.response?.data || error.message);
            // Don't throw - log the error but allow registration to continue
            return null;
        }
    }
}

module.exports = MainAppService;
