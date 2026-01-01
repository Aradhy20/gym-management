import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import branchService from "../../api/branchService";
import { useAuth } from "../../context/AuthContext";
import employeeService from "../../api/employeeService";
import { toast } from "react-toastify";

const EmployeeProfile = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user } = useAuth();
  const [employee, setEmployee] = useState(null);
  const [branches, setBranches] = useState([]); // Available branches
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const [formData, setFormData] = useState({
    firstName: "",
    lastName: "",
    email: "",
    phone: "",
    role: "",
    homeBranchId: "",
  });

  const roles = [
    { value: "branch_manager", label: "Branch Manager" },
    { value: "trainer", label: "Trainer" },
  ];

  useEffect(() => {
    fetchEmployeeDetails();
    fetchBranches();
  }, [id]);

  const fetchBranches = async () => {
    try {
      const response = await branchService.getAll();
      if (response.success) {
        setBranches(response.data);
      }
    } catch (err) {
      console.error("Failed to fetch branches");
    }
  };

  const fetchEmployeeDetails = async () => {
    try {
      setLoading(true);
      const response = await employeeService.getById(id);
      if (response.success) {
        setEmployee(response.data);
        setFormData({
          firstName: response.data.first_name || "",
          lastName: response.data.last_name || "",
          email: response.data.email || "",
          phone: response.data.phone || "",
          role: response.data.role || "",
          homeBranchId: response.data.home_branch_id || "",
          branchIds: response.data.branch_ids || [],
        });
      } else {
        toast.error("Failed to fetch employee details");
        navigate("/employees");
      }
    } catch (err) {
      setError(
        err.response?.data?.message || "Failed to fetch employee details"
      );
    } finally {
      setLoading(false);
    }
  };

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: value,
    }));
  };

  const handleUpdate = async (e) => {
    e.preventDefault();
    try {
      setError("");
      // Construct payload (map camelCase to what backend expects if needed, or backend handles it)
      // Checks EmployeeController.update: expects camelCase properties.
      const response = await employeeService.update(id, formData);
      if (response.success) {
        setSuccess("Employee updated successfully");
        setEditing(false);
        fetchEmployeeDetails();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to update employee");
    }
  };

  if (loading) {
    return (
      <div
        className="d-flex justify-content-center align-items-center"
        style={{ minHeight: "400px" }}
      >
        <div className="spinner-border text-primary" role="status">
          <span className="visually-hidden">Loading...</span>
        </div>
      </div>
    );
  }

  if (!employee) return null;

  return (
    <div className="row">
      <div className="col-lg-4">
        {/* Profile Card */}
        <div className="card h-100">
          <div className="card-body p-24">
            <div className="text-center">
              <div className="position-relative d-inline-block mb-16">
                <div
                  className="rounded-circle bg-primary-600 d-flex align-items-center justify-content-center"
                  style={{ width: "120px", height: "120px" }}
                >
                  <span
                    className="text-white text-xxl fw-bold"
                    style={{ fontSize: "2.5rem" }}
                  >
                    {employee.first_name?.charAt(0)}
                    {employee.last_name?.charAt(0)}
                  </span>
                </div>
              </div>

              <h5 className="mb-4">
                {employee.first_name} {employee.last_name}
              </h5>
              <div className="d-flex align-items-center justify-content-center gap-2 mb-16">
                <span className="badge text-sm fw-semibold text-primary-600 bg-primary-100 px-20 py-9 radius-8">
                  {employee.role_name || employee.role}
                </span>
                {employee.is_active ? (
                  <span className="badge text-sm fw-semibold text-success-600 bg-success-100 px-20 py-9 radius-4">
                    Active
                  </span>
                ) : (
                  <span className="badge text-sm fw-semibold text-danger-600 bg-danger-100 px-20 py-9 radius-4">
                    Inactive
                  </span>
                )}
              </div>

              <div className="mt-24 pt-24 border-top">
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Email:</span>
                  <span className="fw-medium">{employee.email}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Phone:</span>
                  <span className="fw-medium">{employee.phone || "N/A"}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Home Branch:</span>
                  <span className="fw-medium">
                    {employee.branch_name || "N/A"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between">
                  <span className="text-secondary-light">Joined Date:</span>
                  <span className="fw-medium">
                    {new Date(employee.created_at).toLocaleDateString()}
                  </span>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className="col-lg-8">
        {/* Details Card */}
        <div className="card h-100">
          <div className="card-header border-bottom bg-base py-16 px-24 d-flex align-items-center justify-content-between">
            <h6 className="text-lg mb-0">Employee Details</h6>
            <div className="d-flex gap-2">
              {/* Only Allow Status Change & Edit if Super Admin */}
              {user.role === "super_admin" && (
                <>
                  <button
                    className={`btn btn-sm ${
                      employee.is_active
                        ? "btn-outline-danger"
                        : "btn-outline-success"
                    }`}
                    onClick={async () => {
                      if (
                        !window.confirm(
                          `Are you sure you want to ${
                            employee.is_active ? "deactivate" : "activate"
                          } this employee?`
                        )
                      )
                        return;
                      try {
                        const response = await employeeService.update(id, {
                          isActive: !employee.is_active,
                        });
                        if (response.success) {
                          setSuccess(
                            `Employee ${
                              employee.is_active ? "deactivated" : "activated"
                            } successfully`
                          );
                          fetchEmployeeDetails();
                        }
                      } catch (err) {
                        setError(
                          err.response?.data?.message ||
                            "Failed to update status"
                        );
                      }
                    }}
                  >
                    <Icon
                      icon={
                        employee.is_active
                          ? "solar:close-circle-bold"
                          : "solar:check-circle-bold"
                      }
                      className="me-2"
                    />
                    {employee.is_active ? "Deactivate" : "Activate"}
                  </button>
                  <button
                    className="btn btn-sm btn-primary-600"
                    onClick={() => setEditing(!editing)}
                  >
                    <Icon
                      icon={editing ? "mdi:close" : "mdi:pencil"}
                      className="me-2"
                    />
                    {editing ? "Cancel" : "Edit"}
                  </button>
                </>
              )}
            </div>
          </div>

          <div className="card-body p-24">
            {error && (
              <div className="alert alert-danger mb-3" role="alert">
                {error}
              </div>
            )}
            {success && (
              <div className="alert alert-success mb-3" role="alert">
                {success}
              </div>
            )}

            <form onSubmit={handleUpdate}>
              <div className="row g-3">
                <div className="col-md-6">
                  <label className="form-label">First Name</label>
                  <input
                    type="text"
                    className="form-control"
                    name="firstName"
                    value={formData.firstName}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Last Name</label>
                  <input
                    type="text"
                    className="form-control"
                    name="lastName"
                    value={formData.lastName}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Email</label>
                  <input
                    type="email"
                    className="form-control"
                    name="email"
                    value={formData.email}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Phone</label>
                  <input
                    type="text"
                    className="form-control"
                    name="phone"
                    value={formData.phone}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                <div className="col-md-6">
                  <label className="form-label">Role</label>
                  <select
                    className="form-select"
                    name="role"
                    value={formData.role}
                    onChange={handleInputChange}
                    disabled={!editing}
                  >
                    {roles.map((r) => (
                      <option key={r.value} value={r.value}>
                        {r.label}
                      </option>
                    ))}
                  </select>
                </div>

                <div className="col-md-6">
                  <label className="form-label">Home Branch</label>
                  <select
                    className="form-select"
                    name="homeBranchId"
                    value={formData.homeBranchId}
                    onChange={handleInputChange}
                    disabled={!editing}
                  >
                    <option value="">Select Branch</option>
                    {branches.map((b) => (
                      <option key={b.id} value={b.id}>
                        {b.name}
                      </option>
                    ))}
                  </select>
                </div>

                {/* Multiple Branch Assignment */}
                <div className="col-12">
                  <label className="form-label">
                    Assigned Branches (Access)
                  </label>
                  <div className="d-flex flex-wrap gap-2">
                    {branches.length > 0 ? (
                      branches.map((branch) => {
                        const isSelected = formData.branchIds?.includes(
                          branch.id
                        );
                        return (
                          <button
                            key={branch.id}
                            type="button"
                            disabled={!editing}
                            onClick={() => {
                              if (!editing) return;
                              const currentIds = formData.branchIds || [];
                              const newIds = isSelected
                                ? currentIds.filter((id) => id !== branch.id)
                                : [...currentIds, branch.id];
                              setFormData((prev) => ({
                                ...prev,
                                branchIds: newIds,
                              }));
                            }}
                            className={`btn btn-sm px-3 py-2 radius-8 fw-medium transition-2 border ${
                              isSelected
                                ? "btn-primary border-primary"
                                : "btn-outline-light border-neutral-200 text-secondary-light"
                            } ${!editing ? "opacity-75 cursor-default" : ""}`}
                          >
                            {branch.name}
                            {isSelected && (
                              <Icon
                                icon="solar:check-circle-bold"
                                className="ms-2"
                              />
                            )}
                          </button>
                        );
                      })
                    ) : (
                      <span className="text-secondary-light text-sm">
                        No branches available.
                      </span>
                    )}
                  </div>
                </div>
              </div>

              {editing && (
                <div className="mt-4 d-flex gap-2">
                  <button type="submit" className="btn btn-primary">
                    Save Changes
                  </button>
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setEditing(false);
                      fetchEmployeeDetails();
                    }}
                  >
                    Cancel
                  </button>
                </div>
              )}
            </form>
          </div>
        </div>
      </div>
    </div>
  );
};

export default EmployeeProfile;
