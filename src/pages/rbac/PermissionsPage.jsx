import React, { useEffect, useState } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-hot-toast";
import rbacService from "../../api/rbacService";

const PermissionsPage = () => {
  const [permissions, setPermissions] = useState([]);
  const [loading, setLoading] = useState(true);

  const fetchPermissions = async () => {
    try {
      setLoading(true);
      const res = await rbacService.getPermissions();
      if (res.success) {
        setPermissions(res.data);
      }
    } catch (error) {
      toast.error("Failed to fetch permissions");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchPermissions();
  }, []);

  const handleStatusToggle = async (perm) => {
    try {
      const newStatus = !perm.status;
      await rbacService.updatePermission(perm.id, { status: newStatus });
      toast.success(
        `Permission ${newStatus ? "activated" : "deactivated"} successfully`
      );
      fetchPermissions();
    } catch (error) {
      toast.error("Failed to update permission status");
    }
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Permissions Management</h6>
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
          <li className="fw-medium">Permissions</li>
        </ul>
      </div>

      <div className="card basic-data-table">
        <div className="card-header d-flex align-items-center justify-content-between">
          <h5 className="card-title mb-0">All Permissions</h5>
          {/* Permissions are seeded from code/admin, usually not created manually via UI to avoid sync issues */}
          <span className="text-secondary text-sm">
            Permissions are defined by system resources
          </span>
        </div>
        <div className="card-body">
          {loading ? (
            <div className="text-center p-3">Loading...</div>
          ) : (
            <div className="table-responsive">
              <table className="table bordered-table mb-0">
                <thead>
                  <tr>
                    <th scope="col">ID</th>
                    <th scope="col">Slug</th>
                    <th scope="col">Resource</th>
                    <th scope="col">Action</th>
                    <th scope="col">Description</th>
                    <th scope="col">Status</th>
                  </tr>
                </thead>
                <tbody>
                  {permissions.map((perm) => (
                    <tr key={perm.id}>
                      <td>{perm.id}</td>
                      <td>
                        <span className="badge bg-primary-50 text-primary-600">
                          {perm.slug}
                        </span>
                      </td>
                      <td>{perm.resource}</td>
                      <td>{perm.action}</td>
                      <td>{perm.description}</td>
                      <td>
                        <div className="form-switch switch-primary d-flex align-items-center justify-content-center">
                          <input
                            className="form-check-input"
                            type="checkbox"
                            role="switch"
                            id={`status-${perm.id}`}
                            checked={perm.status}
                            onChange={() => handleStatusToggle(perm)}
                          />
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default PermissionsPage;
