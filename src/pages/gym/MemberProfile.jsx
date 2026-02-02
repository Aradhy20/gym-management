import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import branchService from "../../api/branchService";
import { useAuth } from "../../context/AuthContext";
import memberService from "../../api/memberService";
import shiftService from "../../api/shiftService";
import apiClient from "../../api/apiClient";
import ImageCropperModal from "../../components/ImageCropperModal";

const MemberProfile = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const { user, can } = useAuth();
  const [member, setMember] = useState(null);
  const [branches, setBranches] = useState([]); // Available branches
  const [shifts, setShifts] = useState([]); // Available shifts
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [syncing, setSyncing] = useState(false);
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
    phone: "",
    email: "",
    memberType: "",
    homeBranchId: "",
    branchIds: [],
    dob: "",
    gender: "",
    address: "",
    heightCm: "",
    weightKg: "",
    bloodGroup: "",
    emergencyContactName: "",
    emergencyContactPhone: "",
    shiftId: "",
    universityCode: "",
    biometricId: "",
    authUserId: "",
    enrollmentNo: "",
    fatherName: "",
    program: "",
    currentYear: "",
    department: "",
    designation: "",
    password: "", // Optional
    sponsorEmployeeCode: "",
    relationshipType: "",
  });

  useEffect(() => {
    fetchMemberDetails();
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

  const fetchMemberDetails = async () => {
    try {
      setLoading(true);
      const response = await memberService.getById(id);
      if (response.success) {
        setMember(response.data);
        setFormData({
          firstName: response.data.firstName || "",
          lastName: response.data.lastName || "",
          phone: response.data.phone || "",
          email: response.data.email || "",
          memberType: response.data.memberType || "",
          homeBranchId: response.data.homeBranchId || "",
          branchIds: response.data.branchIds || [], // This should now be Access Branches (including home usually)
          dob: response.data.dob
            ? new Date(response.data.dob).toISOString().split("T")[0]
            : "",
          gender: response.data.gender || "",
          address: response.data.address || "",
          heightCm: response.data.heightCm || "",
          weightKg: response.data.weightKg || "",
          bloodGroup: response.data.bloodGroup || "",
          emergencyContactName: response.data.emergencyContactName || "",
          emergencyContactPhone: response.data.emergencyContactPhone || "",
          shiftId: response.data.shiftId || "",
          universityCode: response.data.universityCode || "",
          biometricId: response.data.biometricId || "",
          authUserId: response.data.authUserId || "",
          enrollmentNo: response.data.enrollmentNo || "",
          fatherName: response.data.fatherName || "",
          program: response.data.program || "",
          currentYear: response.data.currentYear || "",
          department: response.data.department || "",
          designation: response.data.designation || "",
          sponsorEmployeeCode: response.data.sponsorEmployeeCode || "",
          relationshipType: response.data.relationshipType || "",
          password: "",
        });
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to fetch member details");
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

  const handleSync = async () => {
    try {
      setSyncing(true);
      const response = await memberService.syncWithMainApp(id);
      if (response.success) {
        setSuccess("Synced with Main App successfully");
        fetchMemberDetails();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Sync failed");
    } finally {
      setSyncing(false);
    }
  };

  const handleUpdate = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await memberService.update(id, formData);
      if (response.success) {
        setSuccess("Member updated successfully");
        setEditing(false);
        fetchMemberDetails();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to update member");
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
        `/members/${id}/upload-photo`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        },
      );

      if (response.data.success) {
        setSuccess("Profile picture uploaded successfully");
        fetchMemberDetails();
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

  if (!member) {
    return (
      <div className="card">
        <div className="card-body text-center py-5">
          <h4>Member not found</h4>
          <button
            className="btn btn-primary mt-3"
            onClick={() => navigate("/members")}
          >
            Back to Members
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
                  {member.profilePhotoUrl ? (
                    <img
                      src={`${import.meta.env.VITE_API_BASE_URL.replace(
                        /\/api\/?$/,
                        "",
                      )}${member.profilePhotoUrl?.replace(/^\/api/, "")}`}
                      alt={member.firstName}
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
                        {member.firstName?.charAt(0)}
                        {member.lastName?.charAt(0)}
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
                {member.firstName} {member.lastName}
              </h5>
              <div className="d-flex align-items-center justify-content-center gap-2 mb-16">
                <span className="badge text-sm fw-semibold text-primary-600 bg-primary-100 px-20 py-9 radius-8">
                  {member.memberType}
                </span>
                {member.isActive ? (
                  <span className="badge text-sm fw-semibold text-success-600 bg-success-100 px-20 py-9 radius-4">
                    Active
                  </span>
                ) : (
                  <span className="badge text-sm fw-semibold text-danger-600 bg-danger-100 px-20 py-9 radius-4">
                    Inactive
                  </span>
                )}
              </div>

              {/* Sync Status/Button - Commented out for now */}
              {/* {!member.authUserId && member.memberType !== "Relative" && (
                <div className="mb-3">
                  <div className="d-inline-flex align-items-center gap-2 px-3 py-2 bg-warning-100 text-warning-700 rounded-pill mb-2">
                    <Icon icon="solar:danger-triangle-bold" />
                    <span className="text-sm fw-medium">
                      Not Synced with Main App
                    </span>
                  </div>
                  <br />
                  {can("member.sync") && (
                    <button
                      className="btn btn-sm btn-outline-warning d-inline-flex align-items-center gap-2"
                      onClick={handleSync}
                      disabled={syncing}
                    >
                      <Icon
                        icon="solar:refresh-circle-bold"
                        className={syncing ? "spin" : ""}
                      />
                      {syncing ? "Syncing..." : "Sync Now"}
                    </button>
                  )}
                </div>
              )} */}

              <div className="mt-24 pt-24 border-top">
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">
                    {member.memberType === "Student"
                      ? "University Code"
                      : member.memberType === "Employee"
                        ? "Employee Code"
                        : "User Code"}
                    :
                  </span>
                  <span className="fw-medium">
                    {member.universityCode || "N/A"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Biometric ID:</span>
                  <span className="fw-medium">
                    {member.biometricId || "Not Set"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Email:</span>
                  <span className="fw-medium">{member.email}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Phone:</span>
                  <span className="fw-medium">{member.phone || "N/A"}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Home Branch:</span>
                  <span className="fw-medium">
                    {member.homeBranch?.name || member.branchName || "N/A"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Access Branches:</span>
                  <span className="fw-medium">
                    {member.accessBranches?.length > 0
                      ? member.accessBranches.map((b) => b.name).join(", ")
                      : member.branchName || "N/A"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between">
                  <span className="text-secondary-light">Member Since:</span>
                  <span className="fw-medium">
                    {new Date(member.createdAt).toLocaleDateString()}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between mt-16">
                  <span className="text-secondary-light">Current Shift:</span>
                  <span className="fw-medium">
                    {member.shiftName || "No Shift Assigned"}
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
            <h6 className="text-lg mb-0">Member Details</h6>
            <div className="d-flex gap-2">
              {(can("member.update") || can("profile.update")) && (
                <>
                  <button
                    className={`btn btn-sm ${
                      member.isActive
                        ? "btn-outline-danger"
                        : "btn-outline-success"
                    }`}
                    onClick={async () => {
                      if (
                        !window.confirm(
                          `Are you sure you want to ${
                            member.isActive ? "deactivate" : "activate"
                          } this member?`,
                        )
                      )
                        return;
                      try {
                        const response = await memberService.update(id, {
                          isActive: !member.isActive,
                        });
                        if (response.success) {
                          setSuccess(
                            `Member ${
                              member.isActive ? "deactivated" : "activated"
                            } successfully`,
                          );
                          fetchMemberDetails();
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
                        member.isActive
                          ? "solar:close-circle-bold"
                          : "solar:check-circle-bold"
                      }
                      className="me-2"
                    />
                    {member.isActive ? "Deactivate" : "Activate"}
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
                      <strong>Biometric ID (For Gym Access)</strong>
                      <div className="text-secondary text-sm">
                        Required for gym access and attendance.
                      </div>
                    </div>
                  </div>
                </div>

                {/* Member Type & Auth Info */}
                <div className="col-md-6">
                  <label className="form-label">Member Type</label>
                  <select
                    className="form-select"
                    name="memberType"
                    value={formData.memberType}
                    onChange={handleInputChange}
                    disabled={!editing}
                  >
                    <option value="Student">Student</option>
                    <option value="Employee">Employee</option>
                    <option value="Relative">Relative</option>
                  </select>
                </div>
                <div className="col-md-6">
                  <label className="form-label">
                    {formData.memberType === "Student"
                      ? "University Code"
                      : formData.memberType === "Employee"
                        ? "Employee Code"
                        : "User Code"}
                  </label>
                  <input
                    type="text"
                    className="form-control"
                    name="universityCode"
                    value={formData.universityCode || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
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
                  {/* Placeholder spacer or move First Name here if desired, but keeping layout consistent */}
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

                {/* Additional Info Fields */}
                <div className="col-md-6">
                  <label className="form-label">Auth User ID</label>
                  <input
                    type="text"
                    className="form-control"
                    name="authUserId"
                    value={formData.authUserId || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Enrollment No</label>
                  <input
                    type="text"
                    className="form-control"
                    name="enrollmentNo"
                    value={formData.enrollmentNo || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Father's Name</label>
                  <input
                    type="text"
                    className="form-control"
                    name="fatherName"
                    value={formData.fatherName || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                <div className="col-md-6">
                  <label className="form-label">Program / Course</label>
                  <input
                    type="text"
                    className="form-control"
                    name="program"
                    value={formData.program || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Year / Semester</label>
                  <input
                    type="text"
                    className="form-control"
                    name="currentYear"
                    value={formData.currentYear || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Department</label>
                  <input
                    type="text"
                    className="form-control"
                    name="department"
                    value={formData.department || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Designation</label>
                  <input
                    type="text"
                    className="form-control"
                    name="designation"
                    value={formData.designation || ""}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>

                {/* Conditional Fields for Relative */}
                {formData.memberType === "Relative" && (
                  <>
                    <div className="col-md-6">
                      <label className="form-label">
                        Sponsor Employee Code
                      </label>
                      <input
                        type="text"
                        className="form-control"
                        name="sponsorEmployeeCode"
                        value={formData.sponsorEmployeeCode || ""}
                        onChange={handleInputChange}
                        disabled={!editing}
                      />
                    </div>
                    <div className="col-md-6">
                      <label className="form-label">Relationship Type</label>
                      <input
                        type="text"
                        className="form-control"
                        name="relationshipType"
                        value={formData.relationshipType || ""}
                        onChange={handleInputChange}
                        disabled={!editing}
                      />
                    </div>
                  </>
                )}

                {/* Password Change (Optional) */}
                {editing && (
                  <div className="col-md-6">
                    <label className="form-label">
                      New Password (Optional)
                    </label>
                    <input
                      type="password"
                      className="form-control"
                      name="password"
                      placeholder="Leave blank to keep current"
                      value={formData.password || ""}
                      onChange={handleInputChange}
                    />
                  </div>
                )}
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
                <div className="col-md-6">
                  <label className="form-label">Blood Group</label>
                  <input
                    type="text"
                    className="form-control"
                    name="bloodGroup"
                    value={formData.bloodGroup}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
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
                <div className="col-md-6">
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
                <div className="col-12">
                  <label className="form-label">Address</label>
                  <textarea
                    className="form-control"
                    name="address"
                    rows="3"
                    value={formData.address}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label">Emergency Contact Name</label>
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
                  <label className="form-label">Emergency Contact Phone</label>
                  <input
                    type="text"
                    className="form-control"
                    name="emergencyContactPhone"
                    value={formData.emergencyContactPhone}
                    onChange={handleInputChange}
                    disabled={!editing}
                  />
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
                {/* Home Branch Selection */}
                <div className="col-12">
                  <label className="form-label">
                    Home Branch
                    {editing && <span className="text-danger-600">*</span>}
                  </label>
                  <div className="d-flex flex-wrap gap-2">
                    {branches.length > 0 ? (
                      branches.map((branch) => {
                        // In View mode, only show the selected home branch
                        if (!editing && formData.homeBranchId !== branch.id)
                          return null;

                        const isSelected = formData.homeBranchId === branch.id;
                        return (
                          <button
                            key={`home-${branch.id}`}
                            type="button"
                            disabled={!editing}
                            onClick={() => {
                              if (!editing) return;
                              setFormData((prev) => {
                                // Add new home logic: ensure it is in branchIds
                                const currentAccess = prev.branchIds || [];
                                const newAccess = currentAccess.includes(
                                  branch.id,
                                )
                                  ? currentAccess
                                  : [...currentAccess, branch.id];
                                return {
                                  ...prev,
                                  homeBranchId: branch.id,
                                  branchIds: newAccess,
                                };
                              });
                            }}
                            className={`btn btn-sm px-3 py-2 radius-8 fw-medium transition-2 border ${
                              isSelected
                                ? "btn-primary border-primary"
                                : "btn-outline-light border-neutral-200 text-secondary-light"
                            } ${
                              !editing
                                ? "opacity-100 cursor-default"
                                : "opacity-100"
                            }`}
                          >
                            {branch.name}
                            {isSelected && (
                              <Icon icon="solar:home-bold" className="ms-2" />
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

                {/* Access Branches Selection */}
                <div className="col-12">
                  <label className="form-label">
                    Access Branches
                    {editing && (
                      <span className="text-secondary-light text-sm ms-2">
                        (Includes Home Branch)
                      </span>
                    )}
                  </label>
                  <div className="d-flex flex-wrap gap-2">
                    {branches.length > 0 ? (
                      branches.map((branch) => {
                        const isSelected = formData.branchIds?.includes(
                          branch.id,
                        );
                        const isHome = formData.homeBranchId === branch.id;

                        // In View mode, show all selected
                        if (!editing && !isSelected) return null;

                        return (
                          <button
                            key={`access-${branch.id}`}
                            type="button"
                            disabled={!editing || isHome}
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
                                ? "btn-primary border-primary" // Use primary style for selected
                                : "btn-outline-light border-neutral-200 text-secondary-light"
                            } ${!editing ? "opacity-100 cursor-default" : ""} ${
                              isHome ? "cursor-not-allowed opacity-75" : ""
                            }`}
                          >
                            {branch.name}
                            {isSelected && (
                              <Icon
                                icon={
                                  isHome
                                    ? "solar:home-bold"
                                    : "solar:check-circle-bold"
                                }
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
                  {editing &&
                    (!formData.branchIds ||
                      formData.branchIds.length === 0) && (
                      <p className="text-danger-600 text-xs mt-1">
                        At least one branch must be selected.
                      </p>
                    )}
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
                      fetchMemberDetails();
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

export default MemberProfile;
