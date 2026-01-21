import React, { useEffect, useState } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import rbacService from "../../api/rbacService";
import Pagination from "../../components/Pagination";

const PermissionsPage = () => {
  const [permissions, setPermissions] = useState([]);
  const [loading, setLoading] = useState(true);

  // Edit Modal State
  const [showModal, setShowModal] = useState(false);
  const [formData, setFormData] = useState({
    id: null,
    slug: "",
    resource: "",
    action: "",
    description: "",
  });

  // Pagination & Search
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [search, setSearch] = useState("");
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  const fetchPermissions = async () => {
    try {
      setLoading(true);
      const res = await rbacService.getPermissions({ page, limit, search });
      if (res.success) {
        if (res.data.data) {
          setPermissions(res.data.data);
          setTotal(res.data.pagination.total);
          setTotalPages(res.data.pagination.totalPages);
        } else {
          setPermissions(res.data);
        }
      }
    } catch (error) {
      toast.error("Failed to fetch permissions");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchPermissions();
  }, [page, limit, search]);

  const handleShow = (perm) => {
    setFormData({
      id: perm.id,
      slug: perm.slug,
      resource: perm.resource,
      action: perm.action,
      description: perm.description || "",
    });
    setShowModal(true);
  };

  const handleClose = () => {
    setShowModal(false);
    setFormData({
      id: null,
      slug: "",
      resource: "",
      action: "",
      description: "",
    });
  };

  const handleShowCreate = () => {
    setFormData({
      id: null,
      slug: "",
      resource: "",
      action: "",
      description: "",
    });
    setShowModal(true);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (formData.id) {
        await rbacService.updatePermission(formData.id, {
          slug: formData.slug,
          resource: formData.resource,
          action: formData.action,
          description: formData.description,
        });
        toast.success("Permission updated successfully");
      } else {
        await rbacService.createPermission({
          slug: formData.slug,
          resource: formData.resource,
          action: formData.action,
          description: formData.description,
        });
        toast.success("Permission created successfully");
      }
      handleClose();
      fetchPermissions();
    } catch (error) {
      console.error(error);
      toast.error(
        formData.id
          ? "Failed to update permission"
          : "Failed to create permission",
      );
    }
  };

  const handleStatusToggle = async (perm) => {
    try {
      const newStatus = !perm.status;
      await rbacService.updatePermission(perm.id, { status: newStatus });
      toast.success(
        `Permission ${newStatus ? "activated" : "deactivated"} successfully`,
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
          <div className="d-flex gap-2 align-items-center">
            <div className="position-relative">
              <input
                type="text"
                className="form-control radius-8 pe-40"
                placeholder="Search permissions..."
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
            <span className="text-secondary text-sm ms-2">
              Permissions are defined by system resources
            </span>
          </div>
          <button
            onClick={handleShowCreate}
            className="btn btn-primary d-flex align-items-center gap-2"
          >
            <Icon icon="ic:round-plus" className="text-xl" />
            Create Permission
          </button>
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
                      <th scope="col">Slug</th>
                      <th scope="col">Resource</th>
                      <th scope="col">Action</th>
                      <th scope="col">Description</th>
                      <th scope="col">Status</th>
                      <th scope="col">Action</th>
                    </tr>
                  </thead>
                  <tbody>
                    {permissions.length > 0 ? (
                      permissions.map((perm) => (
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
                          <td>
                            <button
                              className="w-32-px h-32-px bg-primary-light text-primary-600 rounded-circle d-inline-flex align-items-center justify-content-center"
                              onClick={() => handleShow(perm)}
                            >
                              <Icon icon="iconamoon:edit-light" />
                            </button>
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan="7" className="text-center py-4">
                          No permissions found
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

      {/* Edit Modal */}
      {showModal && (
        <div
          className="modal fade show d-block"
          tabIndex="-1"
          role="dialog"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered" role="document">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Edit Permission</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={handleClose}
                ></button>
              </div>
              <form onSubmit={handleSubmit}>
                <div className="modal-body">
                  <div className="mb-3">
                    <label className="form-label">Slug</label>
                    <input
                      type="text"
                      className="form-control"
                      value={formData.slug}
                      onChange={(e) =>
                        setFormData({ ...formData, slug: e.target.value })
                      }
                      required
                    />
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Resource</label>
                    <input
                      type="text"
                      className="form-control"
                      value={formData.resource}
                      onChange={(e) =>
                        setFormData({ ...formData, resource: e.target.value })
                      }
                      required
                    />
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Action</label>
                    <input
                      type="text"
                      className="form-control"
                      value={formData.action}
                      onChange={(e) =>
                        setFormData({ ...formData, action: e.target.value })
                      }
                      required
                    />
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Description</label>
                    <textarea
                      className="form-control"
                      value={formData.description}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          description: e.target.value,
                        })
                      }
                    ></textarea>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={handleClose}
                  >
                    Close
                  </button>
                  <button type="submit" className="btn btn-primary">
                    Save Changes
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default PermissionsPage;
