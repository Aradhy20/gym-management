const { PrismaClient } = require('@prisma/client');
const prisma = new PrismaClient();

async function main() {
console.log('--- Seeding Database ---');

  // Seeding Permissions
  await prisma.permissions.createMany({
    data: [
      { id: 3, slug: "biometric.read", resource: "biometric", action: "read", description: "View biometric devices and logs", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 4, slug: "biometric.create", resource: "biometric", action: "create", description: "Register biometric devices", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 6, slug: "report.read", resource: "report", action: "read", description: "View reports", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 7, slug: "branch.view", resource: "branch", action: "view", description: "View branch details", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 8, slug: "member.view", resource: "member", action: "view", description: "View members", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 17, slug: "package.create", resource: "package", action: "create", description: "Permission to create package", status: true, created_at: new Date("2025-12-30T12:17:56.793Z"), updated_at: new Date("2025-12-30T12:17:56.793Z") },
      { id: 18, slug: "package.read", resource: "package", action: "read", description: "Permission to read package", status: true, created_at: new Date("2025-12-30T12:17:56.794Z"), updated_at: new Date("2025-12-30T12:17:56.794Z") },
      { id: 19, slug: "package.update", resource: "package", action: "update", description: "Permission to update package", status: true, created_at: new Date("2025-12-30T12:17:56.794Z"), updated_at: new Date("2025-12-30T12:17:56.794Z") },
      { id: 21, slug: "subscription.create", resource: "subscription", action: "create", description: "Permission to create subscription", status: true, created_at: new Date("2025-12-30T12:17:56.795Z"), updated_at: new Date("2025-12-30T12:17:56.795Z") },
      { id: 5, slug: "biometric.block", resource: "biometric", action: "block", description: "Block/Unblock users", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 23, slug: "subscription.update", resource: "subscription", action: "update", description: "Permission to update subscription", status: true, created_at: new Date("2025-12-30T12:17:56.797Z"), updated_at: new Date("2025-12-30T12:17:56.797Z") },
      { id: 30, slug: "biometric.manage", resource: "biometric", action: "manage", description: "Permission to manage biometric", status: true, created_at: new Date("2025-12-30T12:17:56.801Z"), updated_at: new Date("2025-12-30T12:17:56.801Z") },
      { id: 116, slug: "invoice.create", resource: "invoice", action: "create", description: "Permission to create invoice", status: true, created_at: new Date("2025-12-30T12:51:44.456Z"), updated_at: new Date("2025-12-30T12:51:44.456Z") },
      { id: 24, slug: "diet.create", resource: "diet", action: "create", description: "Permission to create diet", status: true, created_at: new Date("2025-12-30T12:17:56.797Z"), updated_at: new Date("2025-12-30T12:17:56.797Z") },
      { id: 9, slug: "branch.create", resource: "branch", action: "create", description: "Permission to create branch", status: true, created_at: new Date("2025-12-30T12:17:56.780Z"), updated_at: new Date("2025-12-30T12:17:56.780Z") },
      { id: 11, slug: "branch.update", resource: "branch", action: "update", description: "Permission to update branch", status: true, created_at: new Date("2025-12-30T12:17:56.789Z"), updated_at: new Date("2025-12-30T12:17:56.789Z") },
      { id: 12, slug: "branch.delete", resource: "branch", action: "delete", description: "Permission to delete branch", status: true, created_at: new Date("2025-12-30T12:17:56.790Z"), updated_at: new Date("2025-12-30T12:17:56.790Z") },
      { id: 26, slug: "diet.assign", resource: "diet", action: "assign", description: "Permission to assign diet", status: true, created_at: new Date("2025-12-30T12:17:56.799Z"), updated_at: new Date("2025-12-30T12:17:56.799Z") },
      { id: 27, slug: "workout.create", resource: "workout", action: "create", description: "Permission to create workout", status: true, created_at: new Date("2025-12-30T12:17:56.799Z"), updated_at: new Date("2025-12-30T12:17:56.799Z") },
      { id: 29, slug: "workout.assign", resource: "workout", action: "assign", description: "Permission to assign workout", status: true, created_at: new Date("2025-12-30T12:17:56.800Z"), updated_at: new Date("2025-12-30T12:17:56.800Z") },
      { id: 14, slug: "member.read", resource: "member", action: "read", description: "Permission to read member", status: true, created_at: new Date("2025-12-30T12:17:56.791Z"), updated_at: new Date("2025-12-30T12:17:56.791Z") },
      { id: 57, slug: "profile.read", resource: "profile", action: "read", description: "Permission to read profile", status: true, created_at: new Date("2025-12-30T12:48:44.364Z"), updated_at: new Date("2025-12-30T12:48:44.364Z") },
      { id: 16, slug: "member.delete", resource: "member", action: "delete", description: "Permission to delete member", status: true, created_at: new Date("2025-12-30T12:17:56.792Z"), updated_at: new Date("2025-12-30T12:17:56.792Z") },
      { id: 58, slug: "profile.update", resource: "profile", action: "update", description: "Permission to update profile", status: true, created_at: new Date("2025-12-30T12:48:44.367Z"), updated_at: new Date("2025-12-30T12:48:44.367Z") },
      { id: 20, slug: "package.delete", resource: "package", action: "delete", description: "Permission to delete package", status: true, created_at: new Date("2025-12-30T12:17:56.795Z"), updated_at: new Date("2025-12-30T12:17:56.795Z") },
      { id: 22, slug: "subscription.read", resource: "subscription", action: "read", description: "Permission to read subscription", status: true, created_at: new Date("2025-12-30T12:17:56.796Z"), updated_at: new Date("2025-12-30T12:17:56.796Z") },
      { id: 115, slug: "invoice.read", resource: "invoice", action: "read", description: "Permission to read invoice", status: true, created_at: new Date("2025-12-30T12:51:44.454Z"), updated_at: new Date("2025-12-30T12:51:44.454Z") },
      { id: 10, slug: "branch.read", resource: "branch", action: "read", description: "Permission to read branch", status: true, created_at: new Date("2025-12-30T12:17:56.787Z"), updated_at: new Date("2025-12-30T12:17:56.787Z") },
      { id: 13, slug: "member.create", resource: "member", action: "create", description: "Permission to create member", status: true, created_at: new Date("2025-12-30T12:17:56.791Z"), updated_at: new Date("2025-12-30T12:17:56.791Z") },
      { id: 25, slug: "diet.read", resource: "diet", action: "read", description: "Permission to read diet", status: true, created_at: new Date("2025-12-30T12:17:56.798Z"), updated_at: new Date("2025-12-30T12:17:56.798Z") },
      { id: 28, slug: "workout.read", resource: "workout", action: "read", description: "Permission to read workout", status: true, created_at: new Date("2025-12-30T12:17:56.800Z"), updated_at: new Date("2025-12-30T12:17:56.800Z") },
      { id: 353, slug: "employee.create", resource: "employee", action: "create", description: "Permission to create employee", status: true, created_at: new Date("2026-01-03T07:35:39.637Z"), updated_at: new Date("2026-01-03T07:35:39.637Z") },
      { id: 354, slug: "employee.read", resource: "employee", action: "read", description: "Permission to read employee", status: true, created_at: new Date("2026-01-03T07:35:39.637Z"), updated_at: new Date("2026-01-03T07:35:39.637Z") },
      { id: 355, slug: "employee.update", resource: "employee", action: "update", description: "Permission to update employee", status: true, created_at: new Date("2026-01-03T07:35:39.638Z"), updated_at: new Date("2026-01-03T07:35:39.638Z") },
      { id: 356, slug: "employee.delete", resource: "employee", action: "delete", description: "Permission to delete employee", status: true, created_at: new Date("2026-01-03T07:35:39.639Z"), updated_at: new Date("2026-01-03T07:35:39.639Z") },
      { id: 31, slug: "attendance.read", resource: "attendance", action: "read", description: "Permission to read attendance", status: true, created_at: new Date("2025-12-30T12:17:56.802Z"), updated_at: new Date("2026-01-01T10:45:34.919Z") },
      { id: 1, slug: "data.access_all", resource: "data", action: "bypass_ownership", description: "Access data across all branches", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 358, slug: "shift.manage", resource: "shift", action: "manage", description: "Permission to manage shift", status: true, created_at: new Date("2026-01-03T07:35:39.640Z"), updated_at: new Date("2026-01-03T07:35:39.640Z") },
      { id: 2, slug: "biometric.sync", resource: "biometric", action: "sync", description: "Sync biometric devices", status: true, created_at: new Date("2025-12-30T12:09:32.669Z"), updated_at: new Date("2025-12-30T12:09:32.669Z") },
      { id: 15, slug: "member.update", resource: "member", action: "update", description: "Permission to update member", status: true, created_at: new Date("2025-12-30T12:17:56.792Z"), updated_at: new Date("2025-12-30T12:17:56.792Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Roles
  await prisma.roles.createMany({
    data: [
      { id: 1, name: "super_admin", display_name: "Super Administrator", description: "Full access to all system features", status: true, created_at: new Date("2025-12-30T12:02:50.443Z"), updated_at: new Date("2025-12-30T12:02:50.443Z") },
      { id: 2, name: "branch_manager", display_name: "Branch Manager", description: "Manages specific branch operations", status: true, created_at: new Date("2025-12-30T12:02:50.443Z"), updated_at: new Date("2025-12-30T12:02:50.443Z") },
      { id: 3, name: "trainer", display_name: "Trainer", description: "Gym trainer with access to assigned members and workouts", status: true, created_at: new Date("2025-12-30T12:02:50.443Z"), updated_at: new Date("2025-12-30T12:02:50.443Z") },
      { id: 4, name: "member", display_name: "Member", description: "Standard gym member", status: true, created_at: new Date("2025-12-30T12:02:50.443Z"), updated_at: new Date("2025-12-30T12:02:50.443Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Role Permissions
  await prisma.role_permissions.createMany({
    data: [
      { role_id: 2, permission_id: 15, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 17, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 18, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 19, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 21, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 23, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 30, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 14, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 57, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 58, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 22, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 31, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 2, permission_id: 13, created_at: new Date("2025-12-30T13:11:18.719Z") },
      { role_id: 4, permission_id: 57, created_at: new Date("2026-01-02T06:39:13.668Z") },
      { role_id: 4, permission_id: 22, created_at: new Date("2026-01-02T06:39:13.668Z") },
      { role_id: 4, permission_id: 115, created_at: new Date("2026-01-02T06:39:13.668Z") },
      { role_id: 4, permission_id: 25, created_at: new Date("2026-01-02T06:39:13.668Z") },
      { role_id: 4, permission_id: 28, created_at: new Date("2026-01-02T06:39:13.668Z") },
      { role_id: 4, permission_id: 31, created_at: new Date("2026-01-02T06:39:13.668Z") },
      { role_id: 2, permission_id: 10, created_at: new Date("2026-01-03T07:35:39.619Z") },
      { role_id: 2, permission_id: 115, created_at: new Date("2026-01-03T07:35:39.623Z") },
      { role_id: 4, permission_id: 14, created_at: new Date("2026-01-03T07:35:39.633Z") },
      { role_id: 4, permission_id: 58, created_at: new Date("2026-01-03T07:35:39.634Z") },
      { role_id: 1, permission_id: 353, created_at: new Date("2026-01-03T07:35:39.637Z") },
      { role_id: 1, permission_id: 354, created_at: new Date("2026-01-03T07:35:39.638Z") },
      { role_id: 1, permission_id: 355, created_at: new Date("2026-01-03T07:35:39.638Z") },
      { role_id: 1, permission_id: 356, created_at: new Date("2026-01-03T07:35:39.639Z") },
      { role_id: 1, permission_id: 358, created_at: new Date("2026-01-03T07:35:39.640Z") },
      { role_id: 3, permission_id: 14, created_at: new Date("2025-12-30T12:17:56.809Z") },
      { role_id: 3, permission_id: 24, created_at: new Date("2025-12-30T12:17:56.810Z") },
      { role_id: 3, permission_id: 25, created_at: new Date("2025-12-30T12:17:56.810Z") },
      { role_id: 3, permission_id: 26, created_at: new Date("2025-12-30T12:17:56.811Z") },
      { role_id: 3, permission_id: 27, created_at: new Date("2025-12-30T12:17:56.811Z") },
      { role_id: 3, permission_id: 28, created_at: new Date("2025-12-30T12:17:56.812Z") },
      { role_id: 3, permission_id: 29, created_at: new Date("2025-12-30T12:17:56.813Z") },
      { role_id: 3, permission_id: 31, created_at: new Date("2025-12-30T12:17:56.813Z") },
      { role_id: 3, permission_id: 57, created_at: new Date("2025-12-30T12:48:44.401Z") },
      { role_id: 3, permission_id: 58, created_at: new Date("2025-12-30T12:48:44.403Z") },
      { role_id: 1, permission_id: 2, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 3, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 4, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 5, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 6, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 7, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 8, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 1, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 116, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 9, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 15, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 10, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 11, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 17, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 18, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 19, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 21, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 12, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 23, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 30, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 16, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 24, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 20, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 26, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 27, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 29, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 14, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 57, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 58, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 22, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 25, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 28, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 31, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 13, created_at: new Date("2025-12-30T12:56:14.254Z") },
      { role_id: 1, permission_id: 115, created_at: new Date("2025-12-30T12:56:14.254Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Gym Branches
  await prisma.gym_branches.createMany({
    data: [
      { id: 1, name: "Main Campus Gym", code: "MAIN-GYM", address: "University Main Campus, Building A", phone: "+91-1234567890", email: "main@gym.edu", manager_name: "Rajesh Kumar", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.215Z"), updated_at: new Date("2025-12-27T07:56:10.215Z") },
      { id: 2, name: "Hostel Gym", code: "HOSTEL-GYM", address: "Student Hostel Complex, Block B", phone: "+91-1234567891", email: "hostel@gym.edu", manager_name: "Priya Sharma", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.215Z"), updated_at: new Date("2025-12-27T07:56:10.215Z") },
      { id: 3, name: "Faculty Gym", code: "FACULTY-GYM", address: "Faculty Residential Area", phone: "+91-1234567892", email: "faculty@gym.edu", manager_name: "Amit Patel", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.215Z"), updated_at: new Date("2025-12-27T07:56:10.215Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Users
  await prisma.users.createMany({
    data: [
      { id: 1, email: "admin@gym.edu", password_hash: "$2b$10$kApGdJq8JoCTgwJ3qB06.e/3hxf2t3o4MuCntrCb6JJ/sXYgq8Zxa", first_name: "Super", last_name: "Admin", phone: "+91-9999999999", role: "super_admin", home_branch_id: 1, member_type: null, university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1985-01-01T00:00:00.000Z"), gender: "Male", address: "University Administration Block, Main Campus", emergency_contact_name: "Admin Emergency", emergency_contact_phone: "+91-9999999999", height_cm: "175", weight_kg: "75", blood_group: "O+", medical_history: null, profile_photo_url: "/uploads/profile-pictures/user-1-1767178550588.png", is_active: true, created_at: new Date("2025-12-27T07:56:10.288Z"), updated_at: new Date("2026-01-01T05:11:02.084Z"), role_id: 1, shift_id: null },
      { id: 2, email: "manager.main@gym.edu", password_hash: "$2b$10$Tv2NJBOp1gUEKyJekI/ngePVCGPkIdcYguadXkkxCBv13M/R58OJu", first_name: "Main", last_name: "Manager", phone: "+91-9999999990", role: "branch_manager", home_branch_id: 1, member_type: null, university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1988-06-15T00:00:00.000Z"), gender: "Male", address: "Gym Branch Office", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "172", weight_kg: "70", blood_group: "B+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.352Z"), updated_at: new Date("2026-01-01T05:11:02.092Z"), role_id: 2, shift_id: null },
      { id: 3, email: "manager.hostel@gym.edu", password_hash: "$2b$10$Tv2NJBOp1gUEKyJekI/ngePVCGPkIdcYguadXkkxCBv13M/R58OJu", first_name: "Hostel", last_name: "Manager", phone: "+91-9999999991", role: "branch_manager", home_branch_id: 2, member_type: null, university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1988-06-15T00:00:00.000Z"), gender: "Male", address: "Gym Branch Office", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "172", weight_kg: "70", blood_group: "B+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.352Z"), updated_at: new Date("2026-01-01T05:11:02.092Z"), role_id: 2, shift_id: null },
      { id: 4, email: "trainer1@gym.edu", password_hash: "$2b$10$jP/EnNHEFs6Op7n07QnOvubEjzERAICDsqv4J.72Bfu861cosS9c2", first_name: "Vikram", last_name: "Singh", phone: "+91-9999999980", role: "trainer", home_branch_id: 1, member_type: null, university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1992-03-20T00:00:00.000Z"), gender: "Female", address: "Staff Quarters", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "165", weight_kg: "60", blood_group: "A+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.409Z"), updated_at: new Date("2026-01-01T05:11:02.094Z"), role_id: 3, shift_id: null },
      { id: 5, email: "trainer2@gym.edu", password_hash: "$2b$10$jP/EnNHEFs6Op7n07QnOvubEjzERAICDsqv4J.72Bfu861cosS9c2", first_name: "Neha", last_name: "Agarwal", phone: "+91-9999999981", role: "trainer", home_branch_id: 1, member_type: null, university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1992-03-20T00:00:00.000Z"), gender: "Female", address: "Staff Quarters", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "165", weight_kg: "60", blood_group: "A+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.409Z"), updated_at: new Date("2026-01-01T05:11:02.094Z"), role_id: 3, shift_id: null },
      { id: 7, email: "student2@university.edu", password_hash: "$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i", first_name: "Priya", last_name: "Gupta", phone: "+91-9876543211", role: "member", home_branch_id: 1, member_type: "Student", university_code: "CS2021002", sponsor_employee_code: null, relationship_type: null, dob: new Date("2003-08-20T00:00:00.000Z"), gender: "Female", address: "Hostel Block B, Room 305", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "162", weight_kg: "55", blood_group: "A+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.468Z"), updated_at: new Date("2025-12-30T12:02:50.446Z"), role_id: 4, shift_id: null },
      { id: 8, email: "employee1@university.edu", password_hash: "$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i", first_name: "Suresh", last_name: "Reddy", phone: "+91-9876543212", role: "member", home_branch_id: 1, member_type: "Employee", university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1985-03-10T00:00:00.000Z"), gender: "Male", address: "Faculty Quarters A-15", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "178", weight_kg: "82.5", blood_group: "B+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.468Z"), updated_at: new Date("2025-12-30T12:02:50.446Z"), role_id: 4, shift_id: null },
      { id: 9, email: "relative1@university.edu", password_hash: "$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i", first_name: "Sunita", last_name: "Reddy", phone: "+91-9876543213", role: "member", home_branch_id: 1, member_type: "Relative", university_code: null, sponsor_employee_code: "EMP2021001", relationship_type: "Wife", dob: new Date("1987-06-22T00:00:00.000Z"), gender: "Female", address: "Faculty Quarters A-15", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "165", weight_kg: "60", blood_group: "B+", medical_history: null, profile_photo_url: null, is_active: true, created_at: new Date("2025-12-27T07:56:10.468Z"), updated_at: new Date("2025-12-30T12:02:50.446Z"), role_id: 4, shift_id: null },
      { id: 6, email: "student1@university.edu", password_hash: "$2b$10$QbsnWnGJzzGCe8GHBsYBWObQ.YbbHLMdPu/vxj7BVBtIkkSdljF0i", first_name: "Rahul", last_name: "Verma", phone: "+91-9876543210", role: "member", home_branch_id: 1, member_type: "Student", university_code: "CS2021001", sponsor_employee_code: null, relationship_type: null, dob: new Date("2003-05-15T00:00:00.000Z"), gender: "Male", address: "Hostel Block A, Room 201", emergency_contact_name: null, emergency_contact_phone: null, height_cm: "175.5", weight_kg: "70.2", blood_group: "O+", medical_history: null, profile_photo_url: "/uploads/profile-pictures/user-1-1766835962936.jpg", is_active: true, created_at: new Date("2025-12-27T07:56:10.468Z"), updated_at: new Date("2025-12-30T12:02:50.446Z"), role_id: 4, shift_id: null },
      { id: 10, email: "akashgirotra1992@gmail.com", password_hash: "$2b$10$MN5jh3FtKwQB.fvgO40aC.U4al8lPVIw0RgRlP3N2QFJUNVKbBR2m", first_name: "Akash", last_name: "Girotra", phone: "8218658334", role: "member", home_branch_id: 2, member_type: "Employee", university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("1995-12-28T00:00:00.000Z"), gender: "Female", address: "TMU", emergency_contact_name: "Samkit Modi", emergency_contact_phone: "9927523456", height_cm: "11", weight_kg: "10.97", blood_group: "A+", medical_history: null, profile_photo_url: "/uploads/profile-pictures/user-1-1766987681880.jpg", is_active: true, created_at: new Date("2025-12-29T05:54:16.599Z"), updated_at: new Date("2025-12-31T12:02:55.341Z"), role_id: 4, shift_id: null },
      { id: 11, email: "akashk.webdev@tmu.ac.in", password_hash: "$2b$10$nqej/4Ft0Plq1vTfthQlH.Tfwv6IvX31LfeEpA0Bb9VcW3ENbAIa6", first_name: "Akash", last_name: "Saini", phone: "7065544336", role: "member", home_branch_id: 1, member_type: "Employee", university_code: null, sponsor_employee_code: null, relationship_type: null, dob: new Date("2025-12-31T00:00:00.000Z"), gender: "Male", address: "TMU", emergency_contact_name: "9720294770", emergency_contact_phone: "9720294770", height_cm: "123", weight_kg: "99.99", blood_group: "A+", medical_history: null, profile_photo_url: "/uploads/profile-pictures/user-1-1767179051819.png", is_active: true, created_at: new Date("2025-12-31T11:01:43.076Z"), updated_at: new Date("2026-01-01T07:27:40.892Z"), role_id: 4, shift_id: null },
      { id: 12, email: "samkit.webdev@tmu.ac.in", password_hash: "$2b$10$YMbmrVwojgwld.oPSPEf/OQgr3JysmurY0c8mwB/dBC17hrVK7MpO", first_name: "Samkit", last_name: "Modi", phone: "7999827452", role: "member", home_branch_id: 3, member_type: "Employee", university_code: "44824", sponsor_employee_code: null, relationship_type: null, dob: new Date("2000-10-26T00:00:00.000Z"), gender: "Male", address: "TMU", emergency_contact_name: "Sudesh Modi", emergency_contact_phone: "8889995211", height_cm: "169.98", weight_kg: "90", blood_group: "O-", medical_history: null, profile_photo_url: "/uploads/profile-pictures/user-1-1767245865859.jpg", is_active: true, created_at: new Date("2026-01-01T05:21:54.228Z"), updated_at: new Date("2026-01-05T10:15:40.527Z"), role_id: 4, shift_id: null },
      { id: 13, email: "shagun.webdev@tmu.ac.in", password_hash: "$2b$10$TVepRYtoG6xhYdTnD2sMT.3H3D5jnsX/NPn9izDR/kk/qxvNQzFcu", first_name: "Shagun ", last_name: "Kumar", phone: "8009208704", role: "member", home_branch_id: 3, member_type: "Student", university_code: "TCA210023", sponsor_employee_code: null, relationship_type: null, dob: new Date("2000-09-14T00:00:00.000Z"), gender: "Male", address: "TMU", emergency_contact_name: "Samkit Modi", emergency_contact_phone: "7999827452", height_cm: "181", weight_kg: "72", blood_group: "A+", medical_history: null, profile_photo_url: "/uploads/profile-pictures/user-2-1767335584045.jpg", is_active: true, created_at: new Date("2026-01-02T06:33:04.028Z"), updated_at: new Date("2026-01-05T11:12:00.657Z"), role_id: 4, shift_id: null },
    ],
    skipDuplicates: true,
  });

  // Seeding Biometric Devices
    await prisma.biometric_devices.createMany({
        data: [
      { id: 1, branch_id: 3, device_name: "E-BTC", device_type: "Face", location: "Clock Tower", ip_address: "http://14.139.238.133", port: 92, username: "web", password: "Web@1234", is_active: true, created_at: new Date("2026-01-05T10:12:03.975Z"), updated_at: new Date("2026-01-05T10:26:38.766Z"), serial_number: "BRM9203460596", last_sync_time: new Date("2026-01-06T10:40:00.084Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Branch Devices
    await prisma.branch_devices.createMany({
        data: [
      { branch_id: 3, device_id: 1, is_primary: true, created_at: new Date("2026-01-05T10:12:03.980Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Packages
    await prisma.packages.createMany({
        data: [
      { id: 2, branch_id: 1, name: "Quarterly Premium", duration_days: 90, base_price: "1350", description: "Premium access with trainer support for 90 days", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.476Z") },
      { id: 3, branch_id: 1, name: "Annual Gold", duration_days: 365, base_price: "5000", description: "Complete access with diet and workout plans", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.476Z") },
      { id: 5, branch_id: 2, name: "Hostel Semester", duration_days: 180, base_price: "1500", description: "Full semester access for students", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.476Z") },
      { id: 1, branch_id: 1, name: "Monthly Basic", duration_days: 30, base_price: "650", description: "Basic gym access for 30 days", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.476Z") },
      { id: 4, branch_id: 2, name: "Hostel Monthly", duration_days: 30, base_price: "300", description: "Special student rate for hostel gym", status: true, priority: 0, created_at: new Date("2025-12-27T07:56:10.476Z") },
      { id: 6, branch_id: 3, name: "Monthly Basic", duration_days: 30, base_price: "5000", description: "For Faculty gym", status: true, priority: 0, created_at: new Date("2026-01-02T09:24:57.588Z") },
    ],
    skipDuplicates: true,
  });

  // Seeding Subscriptions
    await prisma.subscriptions.createMany({
        data: [
      { id: 1, user_id: 10, package_id: 2, start_date: new Date("2025-12-29T00:00:00.000Z"), end_date: new Date("2026-03-29T00:00:00.000Z"), status: "frozen", frozen_start_date: new Date("2025-12-29T00:00:00.000Z"), frozen_end_date: new Date("2025-12-29T00:00:00.000Z"), freeze_reason: "injury", created_at: new Date("2025-12-29T10:39:56.893Z"), updated_at: new Date("2025-12-29T11:12:11.655Z") },
      { id: 2, user_id: 10, package_id: 2, start_date: new Date("2025-12-29T00:00:00.000Z"), end_date: new Date("2026-03-29T00:00:00.000Z"), status: "frozen", frozen_start_date: new Date("2025-12-29T00:00:00.000Z"), frozen_end_date: new Date("2025-12-29T00:00:00.000Z"), freeze_reason: "medical", created_at: new Date("2025-12-29T11:19:28.119Z"), updated_at: new Date("2025-12-29T11:37:06.459Z") },
      { id: 3, user_id: 10, package_id: 2, start_date: new Date("2025-12-29T00:00:00.000Z"), end_date: new Date("2026-03-29T00:00:00.000Z"), status: "frozen", frozen_start_date: new Date("2025-12-29T00:00:00.000Z"), frozen_end_date: new Date("2025-12-29T00:00:00.000Z"), freeze_reason: "travel", created_at: new Date("2025-12-29T11:40:16.168Z"), updated_at: new Date("2025-12-29T11:43:28.717Z") },
      { id: 4, user_id: 6, package_id: 3, start_date: new Date("2025-12-29T00:00:00.000Z"), end_date: new Date("2026-12-29T00:00:00.000Z"), status: "active", frozen_start_date: new Date("2025-12-29T00:00:00.000Z"), frozen_end_date: new Date("2025-12-29T00:00:00.000Z"), freeze_reason: "injury", created_at: new Date("2025-12-29T12:53:45.072Z"), updated_at: new Date("2025-12-29T12:54:09.491Z") },
      { id: 5, user_id: 7, package_id: 2, start_date: new Date("2025-12-29T00:00:00.000Z"), end_date: new Date("2026-03-29T00:00:00.000Z"), status: "active", frozen_start_date: null, frozen_end_date: null, freeze_reason: null, created_at: new Date("2025-12-29T12:56:47.190Z"), updated_at: new Date("2025-12-29T12:56:47.190Z") },
      { id: 6, user_id: 9, package_id: 3, start_date: new Date("2025-12-30T00:00:00.000Z"), end_date: new Date("2027-01-01T00:00:00.000Z"), status: "frozen", frozen_start_date: new Date("2026-01-01T00:00:00.000Z"), frozen_end_date: new Date("2026-01-01T00:00:00.000Z"), freeze_reason: "other", created_at: new Date("2025-12-30T05:09:19.967Z"), updated_at: new Date("2026-01-01T12:41:14.028Z") },
      { id: 7, user_id: 13, package_id: 6, start_date: new Date("2026-01-02T00:00:00.000Z"), end_date: new Date("2026-02-01T00:00:00.000Z"), status: "active", frozen_start_date: null, frozen_end_date: null, freeze_reason: null, created_at: new Date("2026-01-02T09:26:12.131Z"), updated_at: new Date("2026-01-02T09:26:12.131Z") },
    ],
    skipDuplicates: true,
  });

  console.log('Seeding finished.');
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
