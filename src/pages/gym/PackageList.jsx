import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { useAuth } from "../../context/AuthContext";
import packageService from "../../api/packageService";
import branchService from "../../api/branchService";

const PackageList = () => {
  const { user } = useAuth();
  const [packages, setPackages] = useState([]);
  const [branches, setBranches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  // Pagination
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);

  // Filters
  const [search, setSearch] = useState("");
  const [branchFilter, setBranchFilter] = useState("");
  const [statusFilter, setStatusFilter] = useState("");

  // Modals
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showEditModal, setShowEditModal] = useState(false);
  const [showDeleteModal, setShowDeleteModal] = useState(false);
  const [selectedPackage, setSelectedPackage] = useState(null);

  // Form data
  const [formData, setFormData] = useState({
    name: "",
    durationDays: "",
    basePrice: "",
    branchId: "",
    description: "",
    status: true,
  });

  useEffect(() => {
    fetchPackages();
    if (user?.role === "super_admin") {
      fetchBranches();
    }
  }, [page, limit, search, branchFilter, statusFilter]);

  const fetchPackages = async () => {
    try {
      setLoading(true);
      const params = {
        page,
        limit,
        search,
        branchId: branchFilter,
        status: statusFilter,
      };
      const response = await packageService.getAll(params);
      if (response.success) {
        setPackages(response.data);
        setTotal(response.pagination?.total || 0);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to fetch packages");
    } finally {
      setLoading(false);
    }
  };

  const fetchBranches = async () => {
    try {
      const response = await branchService.getAll({ limit: 100 });
      if (response.success) {
        setBranches(response.data || []);
      }
    } catch (err) {
      console.error("Failed to fetch branches:", err);
    }
  };

  const handleInputChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: type === "checkbox" ? checked : value,
    }));
  };

  const handleCreate = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await packageService.create(formData);
      if (response.success) {
        setSuccess("Package created successfully");
        setShowCreateModal(false);
        resetForm();
        fetchPackages();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to create package");
    }
  };

  const handleEdit = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await packageService.update(
        selectedPackage.id,
        formData
      );
      if (response.success) {
        setSuccess("Package updated successfully");
        setShowEditModal(false);
        resetForm();
        fetchPackages();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to update package");
    }
  };

  const handleDelete = async () => {
    try {
      setError("");
      const response = await packageService.delete(selectedPackage.id);
      if (response.success) {
        setSuccess("Package deleted successfully");
        setShowDeleteModal(false);
        setSelectedPackage(null);
        fetchPackages();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to delete package");
    }
  };

  const openEditModal = (pkg) => {
    setSelectedPackage(pkg);
    setFormData({
      name: pkg.name,
      durationDays: pkg.durationDays,
      basePrice: pkg.basePrice,
      branchId: pkg.branchId || "",
      description: pkg.description || "",
      status: pkg.status,
    });
    setShowEditModal(true);
  };

  const openDeleteModal = (pkg) => {
    setSelectedPackage(pkg);
    setShowDeleteModal(true);
  };

  const resetForm = () => {
    setFormData({
      name: "",
      durationDays: "",
      basePrice: "",
      branchId: "",
      description: "",
      status: true,
    });
    setSelectedPackage(null);
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: "INR",
    }).format(amount);
  };

  return (
    <div className="dashboard-main-body">
      {/* Header */}
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Packages</h6>
        <button
          className="btn btn-primary d-flex align-items-center gap-2"
          onClick={() => setShowCreateModal(true)}
        >
          <Icon icon="solar:add-circle-bold" />
          Create Package
        </button>
      </div>

      {/* Alerts */}
      {error && (
        <div className="alert alert-danger mb-24" role="alert">
          {error}
        </div>
      )}
      {success && (
        <div className="alert alert-success mb-24" role="alert">
          {success}
        </div>
      )}

      {/* Filters */}
      <div className="card mb-24">
        <div className="card-body">
          <div className="row g-3">
            <div className="col-md-4">
              <input
                type="text"
                className="form-control"
                placeholder="Search packages..."
                value={search}
                onChange={(e) => setSearch(e.target.value)}
              />
            </div>
            {user?.role === "super_admin" && (
              <div className="col-md-3">
                <select
                  className="form-select"
                  value={branchFilter}
                  onChange={(e) => setBranchFilter(e.target.value)}
                >
                  <option value="">All Branches</option>
                  {branches.map((branch) => (
                    <option key={branch.id} value={branch.id}>
                      {branch.name}
                    </option>
                  ))}
                </select>
              </div>
            )}
            <div className="col-md-3">
              <select
                className="form-select"
                value={statusFilter}
                onChange={(e) => setStatusFilter(e.target.value)}
              >
                <option value="">All Status</option>
                <option value="true">Active</option>
                <option value="false">Inactive</option>
              </select>
            </div>
          </div>
        </div>
      </div>

      {/* Package Table */}
      <div className="card">
        <div className="card-body">
          {loading ? (
            <div className="text-center py-5">
              <div className="spinner-border text-primary" role="status">
                <span className="visually-hidden">Loading...</span>
              </div>
            </div>
          ) : (
            <>
              <div className="table-responsive">
                <table className="table table-hover">
                  <thead>
                    <tr>
                      <th>Name</th>
                      <th>Duration</th>
                      <th>Price</th>
                      <th>Branch</th>
                      <th>Status</th>
                      <th>Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {packages.length > 0 ? (
                      packages.map((pkg) => (
                        <tr key={pkg.id}>
                          <td className="fw-medium">{pkg.name}</td>
                          <td>{pkg.durationDays} days</td>
                          <td>{formatCurrency(pkg.basePrice)}</td>
                          <td>{pkg.branchName || "N/A"}</td>
                          <td>
                            <span
                              className={`badge ${
                                pkg.status
                                  ? "bg-success-100 text-success-600"
                                  : "bg-danger-100 text-danger-600"
                              }`}
                            >
                              {pkg.status ? "Active" : "Inactive"}
                            </span>
                          </td>
                          <td>
                            <button
                              className="btn btn-sm btn-outline-primary me-2"
                              onClick={() => openEditModal(pkg)}
                            >
                              <Icon icon="solar:pen-bold" />
                            </button>
                            <button
                              className="btn btn-sm btn-outline-danger"
                              onClick={() => openDeleteModal(pkg)}
                            >
                              <Icon icon="solar:trash-bin-trash-bold" />
                            </button>
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan="6" className="text-center py-4">
                          No packages found
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>

              {/* Pagination */}
              {total > limit && (
                <div className="d-flex justify-content-between align-items-center mt-3">
                  <span className="text-secondary-light">
                    Showing {(page - 1) * limit + 1} to{" "}
                    {Math.min(page * limit, total)} of {total}
                  </span>
                  <div className="d-flex gap-2">
                    <button
                      className="btn btn-sm btn-outline-primary"
                      disabled={page === 1}
                      onClick={() => setPage(page - 1)}
                    >
                      Previous
                    </button>
                    <button
                      className="btn btn-sm btn-outline-primary"
                      disabled={page * limit >= total}
                      onClick={() => setPage(page + 1)}
                    >
                      Next
                    </button>
                  </div>
                </div>
              )}
            </>
          )}
        </div>
      </div>

      {/* Create Modal */}
      {showCreateModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Create Package</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowCreateModal(false);
                    resetForm();
                  }}
                ></button>
              </div>
              <form onSubmit={handleCreate}>
                <div className="modal-body">
                  <div className="mb-3">
                    <label className="form-label">Package Name *</label>
                    <input
                      type="text"
                      className="form-control"
                      name="name"
                      value={formData.name}
                      onChange={handleInputChange}
                      required
                    />
                  </div>
                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Duration (Days) *</label>
                      <input
                        type="number"
                        className="form-control"
                        name="durationDays"
                        value={formData.durationDays}
                        onChange={handleInputChange}
                        required
                        min="1"
                      />
                    </div>
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Price (₹) *</label>
                      <input
                        type="number"
                        className="form-control"
                        name="basePrice"
                        value={formData.basePrice}
                        onChange={handleInputChange}
                        required
                        min="0"
                        step="0.01"
                      />
                    </div>
                  </div>
                  {user?.role === "super_admin" && (
                    <div className="mb-3">
                      <label className="form-label">Branch</label>
                      <select
                        className="form-select"
                        name="branchId"
                        value={formData.branchId}
                        onChange={handleInputChange}
                      >
                        <option value="">Select Branch</option>
                        {branches.map((branch) => (
                          <option key={branch.id} value={branch.id}>
                            {branch.name}
                          </option>
                        ))}
                      </select>
                    </div>
                  )}
                  <div className="mb-3">
                    <label className="form-label">Description</label>
                    <textarea
                      className="form-control"
                      name="description"
                      value={formData.description}
                      onChange={handleInputChange}
                      rows="3"
                    ></textarea>
                  </div>
                  <div className="form-check">
                    <input
                      type="checkbox"
                      className="form-check-input"
                      name="status"
                      checked={formData.status}
                      onChange={handleInputChange}
                      id="createStatus"
                    />
                    <label className="form-check-label" htmlFor="createStatus">
                      Active
                    </label>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setShowCreateModal(false);
                      resetForm();
                    }}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-primary">
                    Create Package
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Edit Modal */}
      {showEditModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Edit Package</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowEditModal(false);
                    resetForm();
                  }}
                ></button>
              </div>
              <form onSubmit={handleEdit}>
                <div className="modal-body">
                  <div className="mb-3">
                    <label className="form-label">Package Name *</label>
                    <input
                      type="text"
                      className="form-control"
                      name="name"
                      value={formData.name}
                      onChange={handleInputChange}
                      required
                    />
                  </div>
                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Duration (Days) *</label>
                      <input
                        type="number"
                        className="form-control"
                        name="durationDays"
                        value={formData.durationDays}
                        onChange={handleInputChange}
                        required
                        min="1"
                      />
                    </div>
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Price (₹) *</label>
                      <input
                        type="number"
                        className="form-control"
                        name="basePrice"
                        value={formData.basePrice}
                        onChange={handleInputChange}
                        required
                        min="0"
                        step="0.01"
                      />
                    </div>
                  </div>
                  {user?.role === "super_admin" && (
                    <div className="mb-3">
                      <label className="form-label">Branch</label>
                      <select
                        className="form-select"
                        name="branchId"
                        value={formData.branchId}
                        onChange={handleInputChange}
                      >
                        <option value="">Select Branch</option>
                        {branches.map((branch) => (
                          <option key={branch.id} value={branch.id}>
                            {branch.name}
                          </option>
                        ))}
                      </select>
                    </div>
                  )}
                  <div className="mb-3">
                    <label className="form-label">Description</label>
                    <textarea
                      className="form-control"
                      name="description"
                      value={formData.description}
                      onChange={handleInputChange}
                      rows="3"
                    ></textarea>
                  </div>
                  <div className="form-check">
                    <input
                      type="checkbox"
                      className="form-check-input"
                      name="status"
                      checked={formData.status}
                      onChange={handleInputChange}
                      id="editStatus"
                    />
                    <label className="form-check-label" htmlFor="editStatus">
                      Active
                    </label>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setShowEditModal(false);
                      resetForm();
                    }}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-primary">
                    Update Package
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Delete Modal */}
      {showDeleteModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Delete Package</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowDeleteModal(false);
                    setSelectedPackage(null);
                  }}
                ></button>
              </div>
              <div className="modal-body">
                <p>
                  Are you sure you want to delete package{" "}
                  <strong>{selectedPackage?.name}</strong>?
                </p>
                <p className="text-danger">This action cannot be undone.</p>
              </div>
              <div className="modal-footer">
                <button
                  type="button"
                  className="btn btn-secondary"
                  onClick={() => {
                    setShowDeleteModal(false);
                    setSelectedPackage(null);
                  }}
                >
                  Cancel
                </button>
                <button
                  type="button"
                  className="btn btn-danger"
                  onClick={handleDelete}
                >
                  Delete
                </button>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default PackageList;
