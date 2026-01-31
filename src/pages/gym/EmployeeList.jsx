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
import rbacService from "../../api/rbacService";

const EmployeeList = () => {
  const navigate = useNavigate();
  const { user, can } = useAuth();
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
  const [roles, setRoles] = useState([]);
  const [createForm, setCreateForm] = useState({
    firstName: "",
    lastName: "",
    email: "",
    phone: "",
    password: "",
    role: "staff",
    homeBranchId: "",
    employeeCode: "", // Added for lookup
    // Additional Fields
    dateOfJoining: "",
    designation: "",
    department: "",
    dob: "",
    gender: "",
    bloodGroup: "",
    address: "",
    religion: "",
    nationality: "India",
    fatherName: "",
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
      fetchRoles();
      if (!can("data.access_all") && user?.home_branch_id) {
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

  const fetchRoles = async () => {
    try {
      const response = await rbacService.getRoles({ limit: 100 });
      if (response.success) {
        // The API returns data wrapped in a data property with pagination
        // Structure: { success: true, data: { data: [roles], pagination: {} } }
        let rolesList = response.data?.data || [];
        if (!Array.isArray(rolesList) && Array.isArray(response.data)) {
          rolesList = response.data;
        }

        // Filter out 'member' role as it's not for employees
        rolesList = rolesList.filter((r) => r.name !== "member");

        // Hide 'super_admin' role if current user is not a super_admin
        if (!can("data.access_all")) {
          rolesList = rolesList.filter((r) => r.name !== "super_admin");
        }

        setRoles(rolesList);
      }
    } catch (err) {
      console.error("Failed to fetch roles", err);
    }
  };

  const [emailError, setEmailError] = useState("");
  const [phoneError, setPhoneError] = useState("");

  const checkUserExistence = async (field, value) => {
    if (!value) return;
    try {
      const response = await apiClient.get(
        `/validation/check-user?${field}=${value}`,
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
          // Additional Fields
          dateOfJoining: "",
          designation: "",
          department: "",
          dob: "",
          gender: "",
          bloodGroup: "",
          address: "",
          religion: "",
          nationality: "India",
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
        "employee",
      );
      if (response.success && response.data) {
        const user = response.data;
        setCreateForm((prev) => ({
          ...prev,
          firstName: user.firstName || prev.firstName,
          lastName: user.lastName || prev.lastName,
          email: user.email || user.user?.email || prev.email,
          phone: user.phone || user.user?.phone || prev.phone,
          dob: user.dob ? user.dob.split("T")[0] : prev.dob,
          gender: user.gender || prev.gender,
          designation: user.designation || prev.designation,
          department: user.department || prev.department,
          nationality: user.nationality || prev.nationality,
          address: user.address || prev.address,
          bloodGroup: user.bloodGroup || prev.bloodGroup,
          dateOfJoining: user.dateOfJoining
            ? user.dateOfJoining.split("T")[0]
            : prev.dateOfJoining,
          religion: user.religion || user.user?.religion || prev.religion,

          fatherName:
            user.fatherName || user.userDetails?.fatherName || prev.fatherName,
          password: "", // Backend handles auto-generation if empty and locked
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
                      <th>Home Branch</th>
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
                                      "",
                                    )}${emp.profile_photo_url?.replace(
                                      /^\/api/,
                                      "",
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
                          <td>{emp.branch_name || "N/A"}</td>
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
              <form onSubmit={handleCreate} autoComplete="off">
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
                          autoComplete="off"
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
                      <label className="form-label">Father's Name</label>
                      <input
                        type="text"
                        className="form-control"
                        name="fatherName"
                        value={createForm.fatherName}
                        onChange={handleInputChange}
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Email</label>
                      <input
                        type="email"
                        className={`form-control ${
                          emailError ? "is-invalid" : ""
                        }`}
                        name="email"
                        value={createForm.email}
                        onChange={handleInputChange}
                        onBlur={handleBlur}
                        disabled={isLocked}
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
                        disabled={isLocked}
                      />
                      {phoneError && (
                        <div className="invalid-feedback d-block">
                          {phoneError}
                        </div>
                      )}
                    </div>
                    {!isLocked && (
                      <div className="col-md-6">
                        <label className="form-label">Password *</label>
                        <input
                          type="password"
                          className="form-control"
                          name="password"
                          value={createForm.password}
                          onChange={handleInputChange}
                          required
                          disabled={false}
                          autoComplete="new-password"
                        />
                      </div>
                    )}
                    <div className="col-md-6">
                      <label className="form-label">Role *</label>
                      <select
                        className="form-select"
                        name="role"
                        value={createForm.role}
                        onChange={handleInputChange}
                        required
                      >
                        <option value="">Select Role</option>
                        {roles.map((role) => (
                          <option key={role.id} value={role.name}>
                            {role.display_name || role.name}
                          </option>
                        ))}
                      </select>
                    </div>
                    {can("data.access_all") && (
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
                    {/* Additional Fields Row 1 */}
                    <div className="col-md-6">
                      <label className="form-label">Date of Joining</label>
                      <input
                        type="date"
                        className="form-control"
                        name="dateOfJoining"
                        value={createForm.dateOfJoining}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.dateOfJoining}
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Designation</label>
                      <input
                        type="text"
                        className="form-control"
                        name="designation"
                        placeholder="e.g. Trainer"
                        value={createForm.designation}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.designation}
                      />
                    </div>

                    {/* Additional Fields Row 2 */}
                    <div className="col-md-6">
                      <label className="form-label">Department</label>
                      <input
                        type="text"
                        className="form-control"
                        name="department"
                        placeholder="e.g. Gym"
                        value={createForm.department}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.department}
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Date of Birth</label>
                      <input
                        type="date"
                        className="form-control"
                        name="dob"
                        value={createForm.dob}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.dob}
                      />
                    </div>

                    {/* Additional Fields Row 3 */}
                    <div className="col-md-6">
                      <label className="form-label">Gender</label>
                      <select
                        className="form-select"
                        name="gender"
                        value={createForm.gender}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.gender}
                      >
                        <option value="">Select</option>
                        <option value="Male">Male</option>
                        <option value="Female">Female</option>
                        <option value="Other">Other</option>
                      </select>
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Blood Group</label>
                      <select
                        className="form-select"
                        name="bloodGroup"
                        value={createForm.bloodGroup}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.bloodGroup}
                      >
                        <option value="">Select</option>
                        {["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"].map(
                          (bg) => (
                            <option key={bg} value={bg}>
                              {bg}
                            </option>
                          ),
                        )}
                      </select>
                    </div>

                    {/* Additional Fields Row 4 */}
                    <div className="col-md-6">
                      <label className="form-label">Nationality</label>
                      <select
                        className="form-select"
                        name="nationality"
                        value={createForm.nationality}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.nationality}
                      >
                        <option value="">Select Nationality</option>
                        <option value="India">India</option>
                        <option value="USA">USA</option>
                        <option value="UK">UK</option>
                        <option value="Canada">Canada</option>
                        <option value="Australia">Australia</option>
                        <option value="Others">Others</option>
                      </select>
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Religion</label>
                      <input
                        type="text"
                        className="form-control"
                        name="religion"
                        placeholder="e.g. Hindu"
                        value={createForm.religion}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.religion}
                      />
                    </div>
                    <div className="col-12">
                      <label className="form-label">Address</label>
                      <textarea
                        className="form-control"
                        name="address"
                        rows="2"
                        placeholder="Full Address"
                        value={createForm.address}
                        onChange={handleInputChange}
                        disabled={isLocked && !!createForm.address}
                      ></textarea>
                    </div>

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
