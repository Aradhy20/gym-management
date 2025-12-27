import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import memberService from "../../api/memberService";
import apiClient from "../../api/apiClient";

const MemberProfile = () => {
  const { id } = useParams();
  const navigate = useNavigate();
  const [member, setMember] = useState(null);
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const [formData, setFormData] = useState({
    firstName: "",
    lastName: "",
    phone: "",
    email: "",
    memberType: "",
    dob: "",
    gender: "",
    address: "",
    heightCm: "",
    weightKg: "",
    bloodGroup: "",
    emergencyContactName: "",
    emergencyContactPhone: "",
  });

  useEffect(() => {
    fetchMemberDetails();
  }, [id]);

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
          dob: response.data.dob || "",
          gender: response.data.gender || "",
          address: response.data.address || "",
          heightCm: response.data.heightCm || "",
          weightKg: response.data.weightKg || "",
          bloodGroup: response.data.bloodGroup || "",
          emergencyContactName: response.data.emergencyContactName || "",
          emergencyContactPhone: response.data.emergencyContactPhone || "",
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

  const handlePhotoUpload = async (e) => {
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

    try {
      setUploading(true);
      setError("");

      const formData = new FormData();
      formData.append("photo", file);

      const response = await apiClient.post(
        `/members/${id}/upload-photo`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        }
      );

      if (response.data.success) {
        setSuccess("Profile picture uploaded successfully");
        fetchMemberDetails();
        setTimeout(() => setSuccess(""), 3000);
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
                      src={`http://localhost:5000${member.profilePhotoUrl}`}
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
              <span className="badge text-sm fw-semibold text-primary-600 bg-primary-100 px-20 py-9 radius-8 mb-16">
                {member.memberType}
              </span>

              <div className="mt-24">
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

              <div className="mt-24 pt-24 border-top">
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Email:</span>
                  <span className="fw-medium">{member.email}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Phone:</span>
                  <span className="fw-medium">{member.phone || "N/A"}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Branch:</span>
                  <span className="fw-medium">
                    {member.branchName || "N/A"}
                  </span>
                </div>
                <div className="d-flex align-items-center justify-content-between">
                  <span className="text-secondary-light">Member Since:</span>
                  <span className="fw-medium">
                    {new Date(member.createdAt).toLocaleDateString()}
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
    </div>
  );
};

export default MemberProfile;
