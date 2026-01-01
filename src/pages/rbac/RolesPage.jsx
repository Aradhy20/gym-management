import React, { useEffect, useState } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-hot-toast";
import rbacService from "../../api/rbacService";
import { Modal } from "react-bootstrap";
import Pagination from "../../components/Pagination";

const RolesPage = () => {
  const [roles, setRoles] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [editMode, setEditMode] = useState(false);

  // Pagination & Search
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [search, setSearch] = useState("");
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const [formData, setFormData] = useState({
    id: null,
    name: "",
    displayName: "",
    description: "",
  });

  const fetchRoles = async () => {
    try {
      setLoading(true);
      const res = await rbacService.getRoles({ page, limit, search });
      if (res.success) {
        if (res.data.data) {
          setRoles(res.data.data);
          setTotal(res.data.pagination.total);
          setTotalPages(res.data.pagination.totalPages);
        } else {
          setRoles(res.data);
        }
      }
    } catch (error) {
      toast.error("Failed to fetch roles");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchRoles();
  }, [page, limit, search]);

  const handleShow = (role = null) => {
    if (role) {
      setEditMode(true);
      setFormData({
        id: role.id,
        name: role.name,
        displayName: role.display_name,
        description: role.description,
      });
    } else {
      setEditMode(false);
      setFormData({ id: null, name: "", displayName: "", description: "" });
    }
    setShowModal(true);
  };

  const handleClose = () => setShowModal(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editMode) {
        await rbacService.updateRole(formData.id, {
          displayName: formData.displayName,
          description: formData.description,
        });
        toast.success("Role updated successfully");
      } else {
        await rbacService.createRole({
          name: formData.name,
          displayName: formData.displayName,
          description: formData.description,
        });
        toast.success("Role created successfully");
      }
      handleClose();
      fetchRoles();
    } catch (error) {
      toast.error(error.response?.data?.message || "Operation failed");
    }
  };

  const handleDelete = async (id) => {
    if (!window.confirm("Are you sure you want to delete this role?")) return;
    try {
      await rbacService.deleteRole(id);
      toast.success("Role deleted");
      fetchRoles();
    } catch (error) {
      toast.error("Failed to delete role");
    }
  };

  const handleStatusToggle = async (role) => {
    try {
      const newStatus = !role.status;
      await rbacService.updateRole(role.id, { status: newStatus });
      toast.success(
        `Role ${newStatus ? "activated" : "deactivated"} successfully`
      );
      fetchRoles();
    } catch (error) {
      toast.error("Failed to update role status");
    }
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Roles Management</h6>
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
          <li className="fw-medium">Roles</li>
        </ul>
      </div>

      <div className="card basic-data-table">
        <div className="card-header d-flex align-items-center justify-content-between">
          <h5 className="card-title mb-0">All Roles</h5>
          <div className="d-flex gap-2">
            <div className="position-relative">
              <input
                type="text"
                className="form-control radius-8 pe-40"
                placeholder="Search roles..."
                value={search}
                onChange={(e) => {
                  setSearch(e.target.value);
                  setPage(1);
                }}
              />
              <Icon
                icon="ion:search-outline"
                className="position-absolute top-50 end-0 translate-middle-y me-2 text-secondary-light text-xl"
              />
            </div>
            <button
              className="btn btn-primary-600 radius-8 px-20 py-11"
              onClick={() => handleShow()}
            >
              + Add Role
            </button>
          </div>
        </div>
        <div className="card-body">
          {loading ? (
            <div className="text-center p-3">Loading...</div>
          ) : (
            <>
              <div className="table-responsive">
                <table className="table bordered-table mb-0">
                  <thead>
                    <tr>
                      <th scope="col">ID</th>
                      <th scope="col">Name</th>
                      <th scope="col">Display Name</th>
                      <th scope="col">Description</th>
                      <th scope="col">Status</th>
                      <th scope="col">Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {roles.length > 0 ? (
                      roles.map((role) => (
                        <tr key={role.id}>
                          <td>{role.id}</td>
                          <td>{role.name}</td>
                          <td>{role.display_name}</td>
                          <td>{role.description}</td>
                          <td>
                            <div className="form-switch switch-primary d-flex align-items-center justify-content-center">
                              <input
                                className="form-check-input"
                                type="checkbox"
                                role="switch"
                                id={`status-${role.id}`}
                                checked={role.status}
                                onChange={() => handleStatusToggle(role)}
                              />
                            </div>
                          </td>
                          <td>
                            <div className="d-flex align-items-center gap-2">
                              <button
                                className="w-32-px h-32-px bg-success-focus text-success-main rounded-circle d-inline-flex align-items-center justify-content-center"
                                onClick={() => handleShow(role)}
                              >
                                <Icon icon="lucide:edit" />
                              </button>
                              <button
                                className="w-32-px h-32-px bg-danger-focus text-danger-main rounded-circle d-inline-flex align-items-center justify-content-center"
                                onClick={() => handleDelete(role.id)}
                              >
                                <Icon icon="mingcute:delete-2-line" />
                              </button>
                            </div>
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan="6" className="text-center py-4">
                          No roles found
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>

              {/* Pagination UI */}
              <div className="d-flex align-items-center justify-content-between mt-3">
                <div className="text-secondary text-sm">
                  Showing {(page - 1) * limit + 1} to{" "}
                  {Math.min(page * limit, total)} of {total} entries
                </div>
                <Pagination
                  currentPage={page}
                  totalPages={totalPages}
                  onPageChange={setPage}
                />
              </div>
            </>
          )}
        </div>
      </div>

      {/* Modal */}
      <Modal show={showModal} onHide={handleClose} centered>
        <Modal.Header closeButton>
          <Modal.Title>{editMode ? "Edit Role" : "Add Role"}</Modal.Title>
        </Modal.Header>
        <Modal.Body>
          <form onSubmit={handleSubmit}>
            <div className="mb-3">
              <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                Role Name (Key)
              </label>
              <input
                type="text"
                className="form-control radius-8"
                placeholder="e.g. branch_manager"
                value={formData.name}
                onChange={(e) =>
                  setFormData({ ...formData, name: e.target.value })
                }
                disabled={editMode}
                required
              />
            </div>
            <div className="mb-3">
              <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                Display Name
              </label>
              <input
                type="text"
                className="form-control radius-8"
                placeholder="e.g. Branch Manager"
                value={formData.displayName}
                onChange={(e) =>
                  setFormData({ ...formData, displayName: e.target.value })
                }
                required
              />
            </div>
            <div className="mb-3">
              <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                Description
              </label>
              <textarea
                className="form-control radius-8"
                placeholder="Role description"
                value={formData.description}
                onChange={(e) =>
                  setFormData({ ...formData, description: e.target.value })
                }
              />
            </div>
            <div className="d-flex justify-content-end gap-2">
              <button
                type="button"
                className="btn btn-secondary-600"
                onClick={handleClose}
              >
                Cancel
              </button>
              <button type="submit" className="btn btn-primary-600">
                {editMode ? "Update" : "Create"}
              </button>
            </div>
          </form>
        </Modal.Body>
      </Modal>
    </div>
  );
};

export default RolesPage;
