-- Insert permissions
INSERT INTO public.permissions (slug, description, status, created_at, updated_at) VALUES
('data.access_all', 'Access all data across all branches', true, NOW(), NOW()),
('member.create', 'Create new members', true, NOW(), NOW()),
('member.read', 'View members', true, NOW(), NOW()),
('member.update', 'Update member information', true, NOW(), NOW()),
('member.delete', 'Delete members', true, NOW(), NOW()),
('employee.create', 'Create new employees', true, NOW(), NOW()),
('employee.read', 'View employees', true, NOW(), NOW()),
('employee.update', 'Update employee information', true, NOW(), NOW()),
('employee.delete', 'Delete employees', true, NOW(), NOW()),
('package.create', 'Create new packages', true, NOW(), NOW()),
('package.read', 'View packages', true, NOW(), NOW()),
('package.update', 'Update packages', true, NOW(), NOW()),
('package.delete', 'Delete packages', true, NOW(), NOW()),
('subscription.create', 'Create subscriptions', true, NOW(), NOW()),
('subscription.read', 'View subscriptions', true, NOW(), NOW()),
('subscription.update', 'Update subscriptions', true, NOW(), NOW()),
('subscription.delete', 'Delete subscriptions', true, NOW(), NOW()),
('invoice.create', 'Create invoices', true, NOW(), NOW()),
('invoice.read', 'View invoices', true, NOW(), NOW()),
('invoice.update', 'Update invoices', true, NOW(), NOW()),
('invoice.delete', 'Delete invoices', true, NOW(), NOW()),
('report.view', 'View reports', true, NOW(), NOW()),
('shift.manage', 'Manage shifts', true, NOW(), NOW()),
('biometric.manage', 'Manage biometric devices', true, NOW(), NOW()),
('branch.read', 'View branches', true, NOW(), NOW()),
('branch.create', 'Create branches', true, NOW(), NOW()),
('branch.update', 'Update branches', true, NOW(), NOW()),
('branch.delete', 'Delete branches', true, NOW(), NOW())
ON CONFLICT (slug) DO NOTHING;

-- Assign all permissions to super_admin role
INSERT INTO public.role_permissions (role_id, permission_id)
SELECT 
    (SELECT id FROM public.roles WHERE name = 'super_admin'),
    p.id
FROM public.permissions p
ON CONFLICT (role_id, permission_id) DO NOTHING;
