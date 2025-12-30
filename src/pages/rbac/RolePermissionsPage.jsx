import React, { useEffect, useState } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-hot-toast";
import rbacService from "../../api/rbacService";

const RolePermissionsPage = () => {
  const [roles, setRoles] = useState([]);
  const [permissions, setPermissions] = useState([]);
  const [selectedRole, setSelectedRole] = useState(null);
  const [rolePermissions, setRolePermissions] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    const initData = async () => {
      try {
        setLoading(true);
        const [rolesRes, permsRes] = await Promise.all([
          rbacService.getRoles(),
          rbacService.getPermissions(),
        ]);

        if (rolesRes.success) setRoles(rolesRes.data);
        if (permsRes.success) setPermissions(permsRes.data);
      } catch (error) {
        toast.error("Failed to load initial data");
      } finally {
        setLoading(false);
      }
    };
    initData();
  }, []);

  const handleRoleSelect = async (roleId) => {
    if (!roleId) {
      setSelectedRole(null);
      setRolePermissions([]);
      return;
    }
    const role = roles.find((r) => r.id === parseInt(roleId));
    setSelectedRole(role);

    try {
      setLoading(true);
      const res = await rbacService.getRolePermissions(roleId);
      if (res.success) {
        setRolePermissions(res.data.map((p) => p.id));
      }
    } catch (error) {
      toast.error("Failed to fetch role permissions");
    } finally {
      setLoading(false);
    }
  };

  const handlePermissionToggle = (permId) => {
    setRolePermissions((prev) => {
      if (prev.includes(permId)) {
        return prev.filter((id) => id !== permId);
      } else {
        return [...prev, permId];
      }
    });
  };

  const handleSave = async () => {
    if (!selectedRole) return;
    try {
      setSaving(true);
      await rbacService.assignPermissions(selectedRole.id, rolePermissions);
      toast.success("Permissions updated successfully");
    } catch (error) {
      toast.error("Failed to update permissions");
    } finally {
      setSaving(false);
    }
  };

  // Group permissions by resource for better UI
  const groupedPermissions = permissions.reduce((acc, perm) => {
    if (!acc[perm.resource]) acc[perm.resource] = [];
    acc[perm.resource].push(perm);
    return acc;
  }, {});

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Role & Permissions</h6>
        <ul className="d-flex align-items-center gap-2">
          <li className="fw-medium">
            <a
              href="/dashboard"
              className="d-flex align-items-center gap-1 hover-text-primary"
            >
              <Icon
                icon="solar:home-smile-angle-outline"
                className="icon text-lg"
              />
              Dashboard
            </a>
          </li>
          <li>-</li>
          <li className="fw-medium">RBAC</li>
          <li>-</li>
          <li className="fw-medium">Assignments</li>
        </ul>
      </div>

      <div className="row gy-4">
        <div className="col-md-4">
          <div className="card h-100">
            <div className="card-header">
              <h5 className="card-title mb-0">Select Role</h5>
            </div>
            <div className="card-body">
              <div className="d-flex flex-column gap-2">
                {roles.map((role) => (
                  <button
                    key={role.id}
                    className={`btn text-start ${
                      selectedRole?.id === role.id
                        ? "btn-primary-600"
                        : "btn-outline-light text-secondary-light"
                    }`}
                    onClick={() => handleRoleSelect(role.id)}
                  >
                    <div className="d-flex justify-content-between align-items-center w-100">
                      <span>{role.display_name}</span>
                      <Icon icon="solar:user-id-linear" />
                    </div>
                  </button>
                ))}
              </div>
            </div>
          </div>
        </div>

        <div className="col-md-8">
          <div className="card h-100">
            <div className="card-header d-flex justify-content-between align-items-center">
              <h5 className="card-title mb-0">
                {selectedRole
                  ? `Permissions for ${selectedRole.display_name}`
                  : "Select a role to view permissions"}
              </h5>
              {selectedRole && (
                <button
                  className="btn btn-primary-600 d-flex align-items-center gap-2"
                  onClick={handleSave}
                  disabled={saving}
                >
                  <Icon icon="solar:disk-bold" />
                  {saving ? "Saving..." : "Save Changes"}
                </button>
              )}
            </div>
            <div className="card-body">
              {!selectedRole ? (
                <div className="text-center p-5 text-secondary">
                  <Icon
                    icon="solar:accessibility-linear"
                    className="text-6xl mb-3 op-0-5"
                  />
                  <p>Select a role from the left to manage its permissions</p>
                </div>
              ) : (
                <div className="d-flex flex-column gap-4">
                  {Object.entries(groupedPermissions).map(
                    ([resource, perms]) => (
                      <div key={resource} className="border radius-8 p-3">
                        <h6 className="text-primary-600 text-uppercase mb-3 fw-bold border-bottom pb-2">
                          {resource} Module
                        </h6>
                        <div className="row g-3">
                          {perms.map((perm) => (
                            <div key={perm.id} className="col-sm-6 col-lg-4">
                              <div className="form-check d-flex align-items-center gap-2">
                                <input
                                  className="form-check-input"
                                  type="checkbox"
                                  id={`perm-${perm.id}`}
                                  checked={rolePermissions.includes(perm.id)}
                                  onChange={() =>
                                    handlePermissionToggle(perm.id)
                                  }
                                  style={{ width: "1.2rem", height: "1.2rem" }}
                                />
                                <label
                                  className="form-check-label cursor-pointer"
                                  htmlFor={`perm-${perm.id}`}
                                >
                                  <span className="d-block fw-medium text-secondary-light">
                                    {perm.action}
                                  </span>
                                  <span className="text-xs text-secondary-light op-0-7">
                                    {perm.slug}
                                  </span>
                                </label>
                              </div>
                            </div>
                          ))}
                        </div>
                      </div>
                    )
                  )}
                </div>
              )}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default RolePermissionsPage;
