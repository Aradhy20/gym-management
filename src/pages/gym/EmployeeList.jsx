import React, { useState, useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import employeeService from "../../api/employeeService";
import Pagination from "../../components/Pagination";
import { useAuth } from "../../context/AuthContext";
import { toast } from "react-toastify";
import branchService from "../../api/branchService";
import apiClient from "../../api/apiClient";
import integrationService from "../../api/integrationService";

const EmployeeList = () => {
  const navigate = useNavigate();
  const { user, hasRole } = useAuth();
  const [employees, setEmployees] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [search, setSearch] = useState("");

  // For Create Modal
  const [showCreateModal, setShowCreateModal] = useState(false);
  const [branches, setBranches] = useState([]);
  const [createForm, setCreateForm] = useState({
    firstName: "",
    lastName: "",
    email: "",
    phone: "",
    password: "",
    role: "staff",
    homeBranchId: "",
    employeeCode: "", // Added for lookup
  });
  const [isLocked, setIsLocked] = useState(false);
  const [searchLoading, setSearchLoading] = useState(false);
  const [file, setFile] = useState(null);

  useEffect(() => {
    fetchEmployees();
  }, [page, limit, search]);

  useEffect(() => {
    if (showCreateModal) {
      fetchBranches();
      if (!hasRole("super_admin") && user?.home_branch_id) {
        setCreateForm((prev) => ({
          ...prev,
          homeBranchId: user.home_branch_id,
        }));
      }
    }
  }, [showCreateModal]);

  const fetchEmployees = async () => {
    try {
      setLoading(true);
      const response = await employeeService.getAll({ page, limit, search });
      if (response.success) {
        setEmployees(response.data || []);
        setTotal(response.pagination?.total || 0);
        setTotalPages(response.pagination?.totalPages || 0);
      }
    } catch (err) {
      console.error("Failed to fetch employees", err);
      toast.error("Failed to fetch employees");
    } finally {
      setLoading(false);
    }
  };

  const fetchBranches = async () => {
    try {
      const response = await branchService.getAll();
      if (response.success) setBranches(response.data);
    } catch (err) {
      console.error("Failed to fetch branches");
    }
  };

  const [emailError, setEmailError] = useState("");
  const [phoneError, setPhoneError] = useState("");

  const checkUserExistence = async (field, value) => {
    if (!value) return;
    try {
      const response = await apiClient.get(
        `/validation/check-user?${field}=${value}`
      );
      if (response.data.success) {
        if (field === "email" && response.data.data.emailExists) {
          setEmailError("Email is already registered");
        } else if (field === "phone" && response.data.data.phoneExists) {
          setPhoneError("Phone number is already registered");
        } else {
          if (field === "email") setEmailError("");
          if (field === "phone") setPhoneError("");
        }
      }
    } catch (err) {
      console.error("Validation check failed", err);
    }
  };

  const handleBlur = (e) => {
    const { name, value } = e.target;
    if (name === "email") checkUserExistence("email", value);
    if (name === "phone") checkUserExistence("phone", value);
  };

  const handleCreate = async (e) => {
    e.preventDefault();
    if (emailError || phoneError) {
      toast.error("Please fix validation errors");
      return;
    }
    try {
      const formData = new FormData();
      Object.keys(createForm).forEach((key) => {
        formData.append(key, createForm[key]);
      });
      if (file) {
        formData.append("photo", file);
      }

      const response = await employeeService.create(formData);
      if (response.success) {
        toast.success("Employee created successfully");
        setShowCreateModal(false);
        setCreateForm({
          firstName: "",
          lastName: "",
          email: "",
          phone: "",
          password: "",
          role: "staff",
          homeBranchId: "",
          employeeCode: "",
        });
        setIsLocked(false);
        setFile(null);
        setEmailError("");
        setPhoneError("");
        fetchEmployees();
      }
    } catch (err) {
      toast.error(err.response?.data?.message || "Failed to create employee");
    }
  };

  const handleSearch = async () => {
    if (!createForm.employeeCode) return;
    setSearchLoading(true);
    try {
      const response = await integrationService.searchUser(
        createForm.employeeCode,
        "employee"
      );
      if (response.success && response.data) {
        const user = response.data;
        setCreateForm((prev) => ({
          ...prev,
          firstName: user.firstName || prev.firstName,
          lastName: user.lastName || prev.lastName,
          email: user.email || prev.email,
          phone: user.phone || user.user?.phone || prev.phone,
          // Password usually not returned or needed if we rely on auth_user_id logic?
          // But we still need password for local creation if we want them to login?
          // Main App integration logic in backend (EmployeeController) creates them if not found.
          // But here they ARE found.
          // If found, backend uses auth_user_id. Password might be ignored?
          // No, we still create a local user. we need a password.
          // We can leave it blank and ask user to set it??? Or ask admin to set it?
        }));
        setIsLocked(true);
        toast.success("Employee details fetched");
      }
    } catch (err) {
      toast.error(err.message || "Employee not found");
      setIsLocked(false);
    } finally {
      setSearchLoading(false);
    }
  };

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setCreateForm((prev) => ({ ...prev, [name]: value }));
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Employees</h6>
        <div className="d-flex align-items-center gap-2">
          <div className="position-relative">
            <input
              type="text"
              className="form-control ps-5"
              placeholder="Search employees..."
              value={search}
              onChange={(e) => {
                setSearch(e.target.value);
                setPage(1);
              }}
            />
            <Icon
              icon="solar:magnifer-linear"
              className="position-absolute top-50 start-0 translate-middle-y ms-3 text-secondary-light"
            />
          </div>
          <button
            className="btn btn-primary d-flex align-items-center gap-2"
            onClick={() => setShowCreateModal(true)}
          >
            <Icon icon="solar:user-plus-bold" />
            Add Employee
          </button>
        </div>
      </div>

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
                      <th>Email</th>
                      <th>Phone</th>
                      <th>Role</th>
                      <th>Status</th>
                      <th>Created At</th>
                      <th className="text-end">Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {loading ? (
                      <tr>
                        <td colSpan="7" className="text-center p-4">
                          Loading...
                        </td>
                      </tr>
                    ) : employees.length === 0 ? (
                      <tr>
                        <td colSpan="7" className="text-center p-4">
                          No employees found
                        </td>
                      </tr>
                    ) : (
                      employees.map((emp) => (
                        <tr key={emp.id}>
                          <td className="fw-medium">
                            <div className="d-flex align-items-center gap-3">
                              <div
                                style={{
                                  width: "40px",
                                  height: "40px",
                                  borderRadius: "50%",
                                  backgroundColor: "#6366f1",
                                  display: "flex",
                                  alignItems: "center",
                                  justifyContent: "center",
                                  flexShrink: 0,
                                  overflow: "hidden",
                                }}
                              >
                                {emp.profile_photo_url ? (
                                  <img
                                    src={`${import.meta.env.VITE_API_BASE_URL.replace(
                                      /\/api\/?$/,
                                      ""
                                    )}${emp.profile_photo_url?.replace(
                                      /^\/api/,
                                      ""
                                    )}`}
                                    alt={emp.first_name}
                                    style={{
                                      width: "100%",
                                      height: "100%",
                                      objectFit: "cover",
                                    }}
                                  />
                                ) : (
                                  <span
                                    style={{
                                      color: "white",
                                      fontSize: "14px",
                                      fontWeight: "600",
                                      textTransform: "uppercase",
                                    }}
                                  >
                                    {emp.first_name?.charAt(0)}
                                    {emp.last_name?.charAt(0)}
                                  </span>
                                )}
                              </div>
                              <span>
                                {emp.first_name} {emp.last_name}
                              </span>
                            </div>
                          </td>
                          <td>{emp.email}</td>
                          <td>{emp.phone || "-"}</td>
                          <td>
                            <span className="badge bg-info-100 text-info-600">
                              {emp.role}
                            </span>
                          </td>
                          <td>
                            <span
                              className={`badge ${
                                emp.is_active
                                  ? "bg-success-100 text-success-600"
                                  : "bg-danger-100 text-danger-600"
                              }`}
                            >
                              {emp.is_active ? "Active" : "Inactive"}
                            </span>
                          </td>
                          <td>
                            {new Date(emp.created_at).toLocaleDateString()}
                          </td>
                          <td className="text-end">
                            <button
                              type="button"
                              className="btn btn-light btn-sm text-primary btn-icon"
                              onClick={() => navigate(`/employees/${emp.id}`)}
                            >
                              <Icon icon="solar:eye-bold" width="18" />
                            </button>
                          </td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>

              {total > limit && (
                <div className="d-flex justify-content-between align-items-center mt-3">
                  <span className="text-secondary-light">
                    Showing {(page - 1) * limit + 1} to{" "}
                    {Math.min(page * limit, total)} of {total} employees
                  </span>
                  <Pagination
                    currentPage={page}
                    totalPages={totalPages}
                    onPageChange={setPage}
                  />
                </div>
              )}
            </>
          )}
        </div>
      </div>

      {/* Create Employee Modal */}
      {showCreateModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Add New Employee</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => setShowCreateModal(false)}
                ></button>
              </div>
              <form onSubmit={handleCreate}>
                <div className="modal-body">
                  <div className="row g-3">
                    <div className="col-12">
                      <label className="form-label">
                        Employee Code (for lookup)
                      </label>
                      <div className="d-flex gap-2">
                        <input
                          type="text"
                          className="form-control"
                          name="employeeCode"
                          value={createForm.employeeCode}
                          onChange={handleInputChange}
                          placeholder="Enter ID to search in Main App"
                        />
                        <button
                          type="button"
                          className="btn btn-primary"
                          disabled={searchLoading || !createForm.employeeCode}
                          onClick={handleSearch}
                        >
                          {searchLoading ? "Searching..." : "Search"}
                        </button>
                      </div>
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">First Name *</label>
                      <input
                        type="text"
                        className="form-control"
                        name="firstName"
                        value={createForm.firstName}
                        onChange={handleInputChange}
                        required
                        disabled={isLocked}
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Last Name</label>
                      <input
                        type="text"
                        className="form-control"
                        name="lastName"
                        value={createForm.lastName}
                        onChange={handleInputChange}
                        disabled={isLocked}
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Email *</label>
                      <input
                        type="email"
                        className={`form-control ${
                          emailError ? "is-invalid" : ""
                        }`}
                        name="email"
                        value={createForm.email}
                        onChange={handleInputChange}
                        onBlur={handleBlur}
                        required
                      />
                      {emailError && (
                        <div className="invalid-feedback d-block">
                          {emailError}
                        </div>
                      )}
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Phone</label>
                      <input
                        type="text"
                        className={`form-control ${
                          phoneError ? "is-invalid" : ""
                        }`}
                        name="phone"
                        value={createForm.phone}
                        onChange={handleInputChange}
                        onBlur={handleBlur}
                      />
                      {phoneError && (
                        <div className="invalid-feedback d-block">
                          {phoneError}
                        </div>
                      )}
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Password *</label>
                      <input
                        type="password"
                        className="form-control"
                        name="password"
                        value={createForm.password}
                        onChange={handleInputChange}
                        required
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Role *</label>
                      <select
                        className="form-select"
                        name="role"
                        value={createForm.role}
                        onChange={handleInputChange}
                        required
                      >
                        <option value="staff">Staff</option>
                        <option value="trainer">Trainer</option>
                        <option value="branch_manager">Branch Manager</option>
                        <option value="super_admin">Super Admin</option>
                      </select>
                    </div>
                    {hasRole("super_admin") && (
                      <div className="col-12">
                        <label className="form-label">Home Branch</label>
                        <select
                          className="form-select"
                          name="homeBranchId"
                          value={createForm.homeBranchId}
                          onChange={handleInputChange}
                        >
                          <option value="">Select Branch</option>
                          {branches.map((b) => (
                            <option key={b.id} value={b.id}>
                              {b.name}
                            </option>
                          ))}
                        </select>
                      </div>
                    )}
                    <div className="col-12">
                      <label className="form-label">Profile Photo</label>
                      <input
                        type="file"
                        className="form-control"
                        accept="image/*"
                        onChange={(e) => setFile(e.target.files[0])}
                      />
                    </div>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => setShowCreateModal(false)}
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="btn btn-primary"
                    disabled={emailError || phoneError}
                  >
                    Create Employee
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

export default EmployeeList;
