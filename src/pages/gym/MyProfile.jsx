import React, { useState, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import { useAuth } from "../../context/AuthContext";
import apiClient from "../../api/apiClient";
import ImageCropperModal from "../../components/ImageCropperModal";

const MyProfile = () => {
  const { user, login, updateUser } = useAuth();
  const navigate = useNavigate();
  const [loading, setLoading] = useState(true);
  const [editing, setEditing] = useState(false);
  const [uploading, setUploading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");
  const [profileData, setProfileData] = useState(null);

  // Cropper state
  const [photoPreview, setPhotoPreview] = useState(null); // Helper for cleanup if needed, though we use profileData mostly
  const [showCropper, setShowCropper] = useState(false);
  const [originalImage, setOriginalImage] = useState(null);

  const [formData, setFormData] = useState({
    firstName: "",
    lastName: "",
    phone: "",
    email: "",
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
    fetchProfile();
  }, []);

  const fetchProfile = async () => {
    try {
      setLoading(true);
      const response = await apiClient.get("/auth/me");
      if (response.data.success) {
        const data = response.data.data;
        setProfileData(data);
        setFormData({
          firstName: data.firstName || "",
          lastName: data.lastName || "",
          phone: data.phone || "",
          email: data.email || "",
          dob: data.dob ? new Date(data.dob).toISOString().split("T")[0] : "",
          gender: data.gender || "",
          address: data.address || "",
          heightCm: data.heightCm || "",
          weightKg: data.weightKg || "",
          bloodGroup: data.bloodGroup || "",
          emergencyContactName: data.emergencyContactName || "",
          emergencyContactPhone: data.emergencyContactPhone || "",
        });

        // Sync global user state with specific fields we care about
        updateUser({
          ...user,
          firstName: data.firstName,
          lastName: data.lastName,
          // Map API camelCase to Context snake_case if needed, or ensure consistency.
          // GymLayout uses profile_photo_url. MyProfile uses profilePhotoUrl.
          profile_photo_url: data.profilePhotoUrl || data.profile_photo_url,
          role: data.role,
        });
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to fetch profile");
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
      const response = await apiClient.put(`/members/${user.id}`, formData);
      if (response.data.success) {
        setSuccess("Profile updated successfully");
        setEditing(false);
        fetchProfile();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to update profile");
    }
  };

  const handlePhotoUpload = (e) => {
    const file = e.target.files[0];
    if (!file) return;

    if (!file.type.startsWith("image/")) {
      setError("Please select an image file");
      return;
    }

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
    e.target.value = null; // Reset input so same file can be selected again if needed
  };

  const handleCropComplete = async (croppedBlob) => {
    try {
      setUploading(true);
      setError("");

      const formData = new FormData();
      // append blob as file
      formData.append("photo", croppedBlob, "profile.jpg");

      const response = await apiClient.post(
        `/members/${user.id}/upload-photo`,
        formData,
        {
          headers: {
            "Content-Type": "multipart/form-data",
          },
        }
      );

      if (response.data.success) {
        setSuccess("Profile picture uploaded successfully");
        // Update global user context with new photo URL
        // The backend response usually contains the path relative to uploads, verify structure
        // Assuming response.data.data might contain the updated member or just the file path
        // Based on logic below, it refetches profile. We can use the profileData logic but for immediate update we need the path.
        // Let's assume fetchProfile will get the fresh data, then we can sync it.
        // Or better, let's update context after fetchProfile completes.
        fetchProfile();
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

  return (
    <div className="row">
      <div className="col-lg-4">
        {/* Profile Card */}
        <div className="card h-100">
          <div className="card-body p-24">
            <div className="text-center">
              <div className="position-relative d-inline-block mb-16">
                <div className="avatar-upload-wrapper">
                  {profileData?.profilePhotoUrl ? (
                    <img
                      src={`${import.meta.env.VITE_API_BASE_URL.replace(
                        /\/api\/?$/,
                        ""
                      )}${profileData.profilePhotoUrl.replace(/^\/api/, "")}`}
                      alt={profileData.firstName}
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
                        {profileData?.firstName?.charAt(0)}
                        {profileData?.lastName?.charAt(0)}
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
                {profileData?.firstName} {profileData?.lastName}
              </h5>
              <span className="badge text-sm fw-semibold text-info-600 bg-info-100 px-20 py-9 radius-8 mb-16">
                {profileData?.role?.replace("_", " ").toUpperCase()}
              </span>

              <div className="mt-24 pt-24 border-top">
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Email:</span>
                  <span className="fw-medium">{profileData?.email}</span>
                </div>
                <div className="d-flex align-items-center justify-content-between mb-16">
                  <span className="text-secondary-light">Phone:</span>
                  <span className="fw-medium">
                    {profileData?.phone || "N/A"}
                  </span>
                </div>
                {profileData?.memberType && (
                  <div className="d-flex align-items-center justify-content-between mb-16">
                    <span className="text-secondary-light">Member Type:</span>
                    <span className="fw-medium">{profileData.memberType}</span>
                  </div>
                )}
                <div className="d-flex align-items-center justify-content-between">
                  <span className="text-secondary-light">Branch:</span>
                  <span className="fw-medium">
                    {profileData?.branchName ||
                      (profileData?.role === "super_admin"
                        ? "All Branches (Global)"
                        : "N/A")}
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
            <h6 className="text-lg mb-0">My Profile</h6>
            {user?.permissions?.includes("profile.update") && (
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
            )}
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
                      fetchProfile();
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

export default MyProfile;
