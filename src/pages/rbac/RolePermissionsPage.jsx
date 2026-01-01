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

  // Search states
  const [roleSearch, setRoleSearch] = useState("");
  const [permSearch, setPermSearch] = useState("");

  useEffect(() => {
    const initData = async () => {
      try {
        setLoading(true);
        // Fetch unlimited permissions for the matrix
        const [rolesRes, permsRes] = await Promise.all([
          rbacService.getRoles({ limit: 1000 }),
          rbacService.getPermissions({ limit: 1000 }),
        ]);

        if (rolesRes.success) {
          // Handle both paginated and non-paginated responses for robustness
          const rolesData = rolesRes.data.data
            ? rolesRes.data.data
            : rolesRes.data;
          setRoles(rolesData);
        }
        if (permsRes.success) {
          const permsData = permsRes.data.data
            ? permsRes.data.data
            : permsRes.data;
          setPermissions(permsData);
        }
      } catch (error) {
        toast.error("Failed to load initial data");
      } finally {
        setLoading(false);
      }
    };
    initData();
  }, []);

  // Filtered Roles
  const filteredRoles = roles.filter((role) =>
    role.display_name.toLowerCase().includes(roleSearch.toLowerCase())
  );

  // Filtered Permissions for Grouping
  const filteredPermissions = permissions.filter(
    (perm) =>
      perm.action.toLowerCase().includes(permSearch.toLowerCase()) ||
      perm.resource.toLowerCase().includes(permSearch.toLowerCase()) ||
      perm.slug.toLowerCase().includes(permSearch.toLowerCase())
  );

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
  const groupedPermissions = filteredPermissions.reduce((acc, perm) => {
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
            <div className="card-header pb-0">
              <h5 className="card-title mb-3">Select Role</h5>
              <div className="position-relative mb-3">
                <input
                  type="text"
                  className="form-control radius-8 pe-40"
                  placeholder="Search roles..."
                  value={roleSearch}
                  onChange={(e) => setRoleSearch(e.target.value)}
                />
                <Icon
                  icon="ion:search-outline"
                  className="position-absolute top-50 end-0 translate-middle-y me-2 text-secondary-light text-xl"
                />
              </div>
            </div>
            <div className="card-body pt-0">
              <div className="d-flex flex-column gap-2">
                {filteredRoles.map((role) => (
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
                {filteredRoles.length === 0 && (
                  <div className="text-center text-secondary-light py-2">
                    No roles found
                  </div>
                )}
              </div>
            </div>
          </div>
        </div>

        <div className="col-md-8">
          <div className="card h-100">
            <div className="card-header d-flex flex-wrap gap-3 justify-content-between align-items-center">
              <h5 className="card-title mb-0">
                {selectedRole
                  ? `Permissions for ${selectedRole.display_name}`
                  : "Select a role to view permissions"}
              </h5>
              <div className="d-flex gap-2">
                {selectedRole && (
                  <>
                    <div className="form-check round-checkbox-container d-flex align-items-center gap-2 me-2">
                      <input
                        className="form-check-input"
                        type="checkbox"
                        id="selectAllGlobal"
                        checked={
                          filteredPermissions.length > 0 &&
                          filteredPermissions.every((p) =>
                            rolePermissions.includes(p.id)
                          )
                        }
                        onChange={(e) => {
                          const allIds = filteredPermissions.map((p) => p.id);
                          if (e.target.checked) {
                            setRolePermissions((prev) => [
                              ...new Set([...prev, ...allIds]),
                            ]);
                          } else {
                            setRolePermissions((prev) =>
                              prev.filter((id) => !allIds.includes(id))
                            );
                          }
                        }}
                      />
                      <label
                        className="form-check-label text-nowrap"
                        htmlFor="selectAllGlobal"
                      >
                        Select All
                      </label>
                    </div>
                    <div className="position-relative">
                      <input
                        type="text"
                        className="form-control radius-8 py-1 px-3"
                        placeholder="Filter permissions..."
                        value={permSearch}
                        onChange={(e) => setPermSearch(e.target.value)}
                      />
                    </div>
                  </>
                )}
                {selectedRole && (
                  <button
                    className="btn btn-primary-600 d-flex align-items-center gap-2"
                    onClick={handleSave}
                    disabled={saving}
                  >
                    <Icon icon="solar:disk-bold" />
                    {saving ? "Saving..." : "Save"}
                  </button>
                )}
              </div>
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
                        <div className="d-flex align-items-center justify-content-between border-bottom pb-2 mb-3">
                          <h6 className="text-primary-600 text-uppercase mb-0 fw-bold">
                            {resource} Module
                          </h6>
                          <div className="form-check round-checkbox-container d-flex align-items-center gap-2">
                            <input
                              className="form-check-input"
                              type="checkbox"
                              id={`selectAll-${resource}`}
                              checked={perms.every((p) =>
                                rolePermissions.includes(p.id)
                              )}
                              onChange={(e) => {
                                const moduleIds = perms.map((p) => p.id);
                                if (e.target.checked) {
                                  setRolePermissions((prev) => [
                                    ...new Set([...prev, ...moduleIds]),
                                  ]);
                                } else {
                                  setRolePermissions((prev) =>
                                    prev.filter((id) => !moduleIds.includes(id))
                                  );
                                }
                              }}
                            />
                            <label
                              className="form-check-label text-sm"
                              htmlFor={`selectAll-${resource}`}
                            >
                              Select All
                            </label>
                          </div>
                        </div>
                        <div className="row g-3">
                          {perms.map((perm) => (
                            <div key={perm.id} className="col-sm-6 col-lg-4">
                              <div className="form-check round-checkbox-container d-flex align-items-center gap-2">
                                <input
                                  className="form-check-input"
                                  type="checkbox"
                                  id={`perm-${perm.id}`}
                                  checked={rolePermissions.includes(perm.id)}
                                  onChange={() =>
                                    handlePermissionToggle(perm.id)
                                  }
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
