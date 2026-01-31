import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import branchService from "../../api/branchService";
import { useAuth } from "../../context/AuthContext";
import employeeService from "../../api/employeeService";
import shiftService from "../../api/shiftService";
import { toast } from "react-toastify";
import apiClient from "../../api/apiClient";
import ImageCropperModal from "../../components/ImageCropperModal";

const EmployeeProfile = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user, can } = useAuth();
  const [employee, setEmployee] = useState(null);
  const [branches, setBranches] = useState([]); // Available branches
  const [shifts, setShifts] = useState([]); // Available shifts
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const formatTime = (isoString) => {
    if (!isoString) return "";
    if (isoString.includes(":") && !isoString.includes("T"))
      return isoString.substring(0, 5);
    if (!isoString.includes("T")) return "";
    return isoString.split("T")[1].substring(0, 5);
  };

  // Cropper state
  const [showCropper, setShowCropper] = useState(false);
  const [originalImage, setOriginalImage] = useState(null);

  const [formData, setFormData] = useState({
    firstName: "",
    lastName: "",
    email: "",
    phone: "",
    role: "",
    homeBranchId: "",
    dob: "",
    gender: "",
    address: "",
    heightCm: "",
    weightKg: "",
    bloodGroup: "",
    emergencyContactName: "",
    emergencyContactPhone: "",
    shiftId: "",
  });

  const roles = [
    { value: "branch_manager", label: "Branch Manager" },
    { value: "trainer", label: "Trainer" },
  ];

  useEffect(() => {
    fetchEmployeeDetails();
    fetchBranches();
    fetchShifts();
  }, [id]);

  const fetchShifts = async () => {
    try {
      const response = await shiftService.getAll();
      if (response && response.data) {
        setShifts(response.data);
      }
    } catch (error) {
      console.error("Failed to fetch shifts:", error);
    }
  };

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
          dob: response.data.dob ? response.data.dob.split("T")[0] : "",
          gender: response.data.gender || "",
          address: response.data.address || "",
          heightCm: response.data.height_cm || "",
          weightKg: response.data.weight_kg || "",
          bloodGroup: response.data.blood_group || "",
          emergencyContactName: response.data.emergency_contact_name || "",
          emergencyContactPhone: response.data.emergency_contact_phone || "",
          shiftId: response.data.shift_id || "",
          universityCode: response.data.universityCode || "",
          biometricId: response.data.biometricId || "",
        });
      } else {
        toast.error("Failed to fetch employee details");
        navigate("/employees");
      }
    } catch (err) {
      setError(
        err.response?.data?.message || "Failed to fetch employee details",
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

  const [phoneError, setPhoneError] = useState("");

  const handleUpdate = async (e) => {
    e.preventDefault();
    if (phoneError) return; // Block submit if error exists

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

  const handlePhoneBlur = async (e) => {
    const value = e.target.value;
    if (!value) {
      setPhoneError("");
      return;
    }

    // 1. Format Validation
    const phoneRegex = /^[6-9]\d{9}$/;
    if (!phoneRegex.test(value)) {
      setPhoneError(
        "Invalid Indian phone number. Must be 10 digits starting with 6-9.",
      );
      return;
    }

    // 2. Existence Check (Only if changed)
    if (value !== employee.phone) {
      // Compare with original
      try {
        const response = await apiClient.get("/validation/check-user", {
          params: { phone: value },
        });
        if (response.data.success && response.data.data.phoneExists) {
          setPhoneError("Phone number already registered.");
        } else {
          setPhoneError("");
        }
      } catch (err) {
        console.error("Validation check failed", err);
        // Optional: setPhoneError("Could not validate phone number");
      }
    } else {
      setPhoneError("");
    }
  };

  const handlePhotoUpload = (e) => {
    const file = e.target.files[0];
    if (!file) return;

    // Validate file type
    if (!file.type.startsWith("image/")) {
      setError("Please select an image file");
      return;
    }

    // Validate file size (5MB)
    if (file.size > 5 * 1024 * 1024) {
      setError("File size must be less than 5MB");
      return;
    }

    // Read file for cropper
    const reader = new FileReader();
    reader.onloadend = () => {
      setOriginalImage(reader.result);
      setShowCropper(true);
    };
    reader.readAsDataURL(file);
    e.target.value = null; // Reset input
  };

  const handleCropComplete = async (croppedBlob) => {
    try {
      setUploading(true);
      setError("");

      const formData = new FormData();
      formData.append("photo", croppedBlob, "profile.jpg");

      const response = await apiClient.post(
        `/employees/${id}/upload-photo`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        },
      );

      if (response.data.success) {
        setSuccess("Profile picture uploaded successfully");
        fetchEmployeeDetails();
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to upload photo");
    } finally {
      setUploading(false);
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

  if (error) {
    return (
      <div className="card">
        <div className="card-body text-center py-5">
          <Icon
            icon="solar:danger-circle-bold-duotone"
            className="text-danger mb-3"
            width="48"
          />
          <h4 className="text-danger mb-3">Error Loading Profile</h4>
          <p className="text-secondary mb-4">{error}</p>
          <button
            className="btn btn-primary"
            onClick={() => navigate("/employees")}
          >
            Back to Employees
          </button>
        </div>
      </div>
    );
  }

  if (!employee) {
    return (
      <div className="card">
        <div className="card-body text-center py-5">
          <Icon
            icon="solar:user-cross-bold-duotone"
            className="text-secondary mb-3"
            width="48"
          />
          <h4>Employee not found</h4>
          <p className="text-secondary mb-4">
            The employee you are looking for does not exist or has been removed.
          </p>
          <button
            className="btn btn-primary"
            onClick={() => navigate("/employees")}
          >
            Back to Employees
          </button>
        </div>
      </div>
    );
  }

  return (
    <div className="row">
      <div className="col-lg-4">
        {/* Profile Card */}
        <div className="card h-100">
          <div className="card-body p-24">
            <div className="text-center">
              <div className="position-relative d-inline-block mb-16">
                <div className="avatar-upload-wrapper">
                  {employee.profile_photo_url ? (
                    <img
                      src={`${import.meta.env.VITE_API_BASE_URL.replace(
                        /\/api\/?$/,
                        "",
                      )}${employee.profile_photo_url?.replace(/^\/api/, "")}`}
                      alt={`${employee.first_name} ${employee.last_name}`}
                      className="rounded-circle"
                      style={{
                        width: "120px",
                        height: "120px",
                        objectFit: "cover",
                      }}
                    />
                  ) : (
                    <div
                      className="rounded-circle bg-primary-600 d-flex align-items-center justify-content-center"
                      style={{ width: "120px", height: "120px" }}
                    >
                      <span className="text-white text-xxl fw-bold">
                        {employee.first_name?.charAt(0)}
                        {employee.last_name?.charAt(0)}
                      </span>
                    </div>
                  )}
                  <label
                    htmlFor="photo-upload"
                    className="position-absolute bottom-0 end-0 bg-primary-600 rounded-circle d-flex align-items-center justify-content-center"
                    style={{
                      width: "32px",
                      height: "32px",
                      cursor: "pointer",
                    }}
                  >
                    <Icon icon="solar:camera-bold" className="text-white" />
                    <input
                      type="file"
                      id="photo-upload"
                      className="d-none"
                      accept="image/*"
                      onChange={handlePhotoUpload}
                      disabled={uploading}
                    />
                  </label>
                </div>
                {uploading && (
                  <div className="mt-2">
                    <small className="text-primary">Uploading...</small>
                  </div>
                )}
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
                  <span className="text-secondary-light">Biometric ID:</span>
                  <span className="fw-medium">
                    {employee.biometricId || "Not Set"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">University Code:</span>
                  <span className="fw-medium">
                    {employee.universityCode || "N/A"}
                  </span>
                </div>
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
                  <span className="fw-medium"></span>
                </div>
                <div className="d-flex align-items-center justify-content-between mt-16">
                  <span className="text-secondary-light">Current Shift:</span>
                  <span className="fw-medium">
                    {employee.shift_name || "No Shift Assigned"}
                  </span>
                </div>
                {employee.address && (
                  <div className="d-flex align-items-center justify-content-between mt-16 pt-16 border-top">
                    <span className="text-secondary-light">Address:</span>
                    <span
                      className="fw-medium text-end"
                      style={{ maxWidth: "200px" }}
                    >
                      {employee.address}
                    </span>
                  </div>
                )}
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
              {/* Only Allow Status Change & Edit if has permission */}
              {can("employee.update") && (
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
                          } this employee?`,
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
                            } successfully`,
                          );
                          fetchEmployeeDetails();
                        }
                      } catch (err) {
                        setError(
                          err.response?.data?.message ||
                            "Failed to update status",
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
                <div className="col-12">
                  <div
                    className="alert alert-light border d-flex align-items-center"
                    role="alert"
                  >
                    <Icon
                      icon="solar:card-id-bold-duotone"
                      className="text-primary me-2 f-24"
                    />
                    <div>
                      <strong>Biometric ID</strong>
                      <div className="text-secondary text-sm">
                        Required for gym access and attendance.
                      </div>
                    </div>
                  </div>
                </div>
                <div className="col-md-6">
                  <label className="form-label">Biometric ID</label>
                  <input
                    type="text"
                    className="form-control"
                    name="biometricId"
                    value={formData.biometricId || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                    placeholder="Enter Biometric ID"
                  />
                </div>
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
                    className={`form-control ${phoneError ? "is-invalid" : ""}`}
                    name="phone"
                    value={formData.phone}
                    onChange={(e) => {
                      // Allow only numbers
                      const val = e.target.value.replace(/\D/g, "");
                      handleInputChange({
                        target: { name: "phone", value: val },
                      });
                      setPhoneError(""); // Clear error on typing
                    }}
                    onBlur={handlePhoneBlur}
                    disabled={!editing}
                    maxLength={10}
                  />
                  {phoneError && (
                    <div className="invalid-feedback">{phoneError}</div>
                  )}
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

                <div className="col-md-6">
                  <label className="form-label">Shift</label>
                  <select
                    className="form-select"
                    name="shiftId"
                    value={formData.shiftId}
                    onChange={handleInputChange}
                    disabled={!editing}
                  >
                    <option value="">No Shift Assigned</option>
                    {shifts.map((s) => (
                      <option key={s.id} value={s.id}>
                        {s.name} ({formatTime(s.start_time)} -{" "}
                        {formatTime(s.end_time)})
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
                          branch.id,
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
                {/* Personal Information Section */}
                <div className="col-12 mt-4 mb-2">
                  <h6 className="text-md fw-semibold pb-2 border-bottom">
                    Personal Information{" "}
                    <small className="text-muted fw-normal">(Optional)</small>
                  </h6>
                </div>

                <div className="col-md-6">
                  <label className="form-label">Date of Birth</label>
                  <input
                    type="date"
                    className="form-control"
                    name="dob"
                    value={formData.dob}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                <div className="col-md-6">
                  <label className="form-label">Gender</label>
                  <select
                    className="form-select"
                    name="gender"
                    value={formData.gender}
                    onChange={handleInputChange}
                    disabled={!editing}
                  >
                    <option value="">Select Gender</option>
                    <option value="Male">Male</option>
                    <option value="Female">Female</option>
                    <option value="Other">Other</option>
                  </select>
                </div>

                <div className="col-12">
                  <label className="form-label">Address</label>
                  <textarea
                    className="form-control"
                    name="address"
                    rows="2"
                    value={formData.address}
                    onChange={handleInputChange}
                    disabled={!editing}
                  ></textarea>
                </div>

                <div className="col-md-4">
                  <label className="form-label">Height (cm)</label>
                  <input
                    type="number"
                    className="form-control"
                    name="heightCm"
                    value={formData.heightCm}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                <div className="col-md-4">
                  <label className="form-label">Weight (kg)</label>
                  <input
                    type="number"
                    className="form-control"
                    name="weightKg"
                    value={formData.weightKg}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                <div className="col-md-4">
                  <label className="form-label">Blood Group</label>
                  <input
                    type="text"
                    className="form-control"
                    name="bloodGroup"
                    value={formData.bloodGroup}
                    onChange={handleInputChange}
                    disabled={!editing}
                    placeholder="e.g. O+"
                  />
                </div>

                {/* Emergency Contact */}
                <div className="col-12 mt-4 mb-2">
                  <h6 className="text-md fw-semibold pb-2 border-bottom">
                    Emergency Contact{" "}
                    <small className="text-muted fw-normal">(Optional)</small>
                  </h6>
                </div>

                <div className="col-md-6">
                  <label className="form-label">Contact Name</label>
                  <input
                    type="text"
                    className="form-control"
                    name="emergencyContactName"
                    value={formData.emergencyContactName}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                <div className="col-md-6">
                  <label className="form-label">Contact Phone</label>
                  <input
                    type="text"
                    className="form-control"
                    name="emergencyContactPhone"
                    value={formData.emergencyContactPhone}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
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
      {/* Image Cropper Modal */}
      <ImageCropperModal
        show={showCropper}
        image={originalImage}
        onClose={() => setShowCropper(false)}
        onCropComplete={handleCropComplete}
      />
    </div>
  );
};

export default EmployeeProfile;
