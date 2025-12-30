import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import memberService from "../../api/memberService";
import apiClient from "../../api/apiClient";

const MemberRegistration = () => {
  const navigate = useNavigate();
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  const [formData, setFormData] = useState({
    email: "",
    password: "",
    firstName: "",
    lastName: "",
    phone: "",
    memberType: "Student",
    universityCode: "",
    employeeCode: "",
    sponsorEmployeeCode: "",
    relationshipType: "",
    dob: "",
    gender: "Male",
    address: "",
    emergencyContactName: "",
    emergencyContactPhone: "",
    heightCm: "",
    weightKg: "",
    bloodGroup: "",
    medicalHistory: "",
  });

  const [photoFile, setPhotoFile] = useState(null);
  const [photoPreview, setPhotoPreview] = useState(null);

  const handlePhotoChange = (e) => {
    const file = e.target.files[0];
    if (file) {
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
      setPhotoFile(file);
      // Create preview
      const reader = new FileReader();
      reader.onloadend = () => {
        setPhotoPreview(reader.result);
      };
      reader.readAsDataURL(file);
      setError("");
    }
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({
      ...formData,
      [name]: value,
    });

    // Clear member-type specific fields when member type changes
    if (name === "memberType") {
      setFormData((prev) => ({
        ...prev,
        memberType: value,
        universityCode: "",
        employeeCode: "",
        sponsorEmployeeCode: "",
        relationshipType: "",
      }));
    }

    setError("");
    setSuccess("");
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setSuccess("");
    setLoading(true);

    try {
      // First, register the member
      const response = await memberService.create(formData);

      // If photo is selected, upload it
      if (photoFile && response.success && response.data.id) {
        const photoFormData = new FormData();
        photoFormData.append("photo", photoFile);

        try {
          await apiClient.post(
            `/members/${response.data.id}/upload-photo`,
            photoFormData,
            {
              headers: {
                "Content-Type": "multipart/form-data",
              },
            }
          );
        } catch (photoErr) {
          console.error("Photo upload failed:", photoErr);
          // Don't fail the whole registration if photo upload fails
        }
      }

      setSuccess("Member registered successfully!");

      // Reset form
      setTimeout(() => {
        navigate("/members");
      }, 2000);
    } catch (err) {
      const errorMessage =
        err.response?.data?.message ||
        "Failed to register member. Please try again.";
      setError(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Member Registration</h6>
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
          <li className="fw-medium">Member Registration</li>
        </ul>
      </div>

      <div className="card h-100 p-0 radius-12">
        <div className="card-header border-bottom bg-base py-16 px-24">
          <h6 className="text-lg fw-semibold mb-0">Register New Member</h6>
        </div>
        <div className="card-body p-24">
          {error && (
            <div
              className="alert alert-danger d-flex align-items-center mb-24"
              role="alert"
            >
              <Icon icon="mdi:alert-circle" className="text-lg me-8" />
              <div>{error}</div>
            </div>
          )}

          {success && (
            <div
              className="alert alert-success d-flex align-items-center mb-24"
              role="alert"
            >
              <Icon icon="mdi:check-circle" className="text-lg me-8" />
              <div>{success}</div>
            </div>
          )}

          <form onSubmit={handleSubmit}>
            {/* Member Type Selection - Slider Tabs */}
            <div className="row gy-3">
              <div className="col-12">
                <h6 className="text-md fw-semibold mb-12">Member Type</h6>
                <div
                  className="d-inline-flex gap-2 p-2 bg-neutral-50 radius-8"
                  style={{ border: "1px solid var(--neutral-200)" }}
                >
                  <button
                    type="button"
                    className={`btn btn-sm px-20 py-8 radius-6 fw-medium transition-2 ${
                      formData.memberType === "Student"
                        ? "btn-primary text-white"
                        : "btn-white text-secondary-light"
                    }`}
                    onClick={() =>
                      handleChange({
                        target: { name: "memberType", value: "Student" },
                      })
                    }
                    disabled={loading}
                  >
                    <Icon icon="solar:user-id-bold" className="me-6" />
                    Student
                  </button>
                  <button
                    type="button"
                    className={`btn btn-sm px-20 py-8 radius-6 fw-medium transition-2 ${
                      formData.memberType === "Employee"
                        ? "btn-primary text-white"
                        : "btn-white text-secondary-light"
                    }`}
                    onClick={() =>
                      handleChange({
                        target: { name: "memberType", value: "Employee" },
                      })
                    }
                    disabled={loading}
                  >
                    <Icon icon="solar:case-round-bold" className="me-6" />
                    Employee
                  </button>
                  <button
                    type="button"
                    className={`btn btn-sm px-20 py-8 radius-6 fw-medium transition-2 ${
                      formData.memberType === "Relative"
                        ? "btn-primary text-white"
                        : "btn-white text-secondary-light"
                    }`}
                    onClick={() =>
                      handleChange({
                        target: { name: "memberType", value: "Relative" },
                      })
                    }
                    disabled={loading}
                  >
                    <Icon
                      icon="solar:users-group-rounded-bold"
                      className="me-6"
                    />
                    Relative
                  </button>
                </div>
              </div>
            </div>

            {/* Basic Information */}
            <h6 className="text-md fw-semibold mb-12 mt-24">
              Basic Information
            </h6>
            <div className="row gy-3">
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  First Name <span className="text-danger-600">*</span>
                </label>
                <input
                  type="text"
                  name="firstName"
                  className="form-control radius-8"
                  placeholder="Enter first name"
                  value={formData.firstName}
                  onChange={handleChange}
                  required
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Last Name
                </label>
                <input
                  type="text"
                  name="lastName"
                  className="form-control radius-8"
                  placeholder="Enter last name"
                  value={formData.lastName}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Email<span className="text-danger-600">*</span>
                </label>
                <input
                  type="email"
                  name="email"
                  className="form-control radius-8"
                  placeholder="Enter email address"
                  value={formData.email}
                  onChange={handleChange}
                  required
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Password <span className="text-danger-600">*</span>
                </label>
                <input
                  type="password"
                  name="password"
                  className="form-control radius-8"
                  placeholder="Enter password"
                  value={formData.password}
                  onChange={handleChange}
                  required
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Phone
                </label>
                <input
                  type="tel"
                  name="phone"
                  className="form-control radius-8"
                  placeholder="Enter phone number"
                  value={formData.phone}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Gender
                </label>
                <select
                  name="gender"
                  className="form-select radius-8"
                  value={formData.gender}
                  onChange={handleChange}
                  disabled={loading}
                >
                  <option value="Male">Male</option>
                  <option value="Female">Female</option>
                  <option value="Other">Other</option>
                </select>
              </div>

              {/* Profile Picture Upload */}
              <div className="col-12">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Profile Picture (Optional)
                </label>
                <div className="d-flex align-items-center gap-3">
                  <div className="position-relative">
                    {photoPreview ? (
                      <img
                        src={photoPreview}
                        alt="Preview"
                        className="rounded-circle"
                        style={{
                          width: "80px",
                          height: "80px",
                          objectFit: "cover",
                        }}
                      />
                    ) : (
                      <div
                        className="rounded-circle bg-neutral-200 d-flex align-items-center justify-content-center"
                        style={{ width: "80px", height: "80px" }}
                      >
                        <Icon
                          icon="solar:user-bold"
                          className="text-4xl text-secondary-light"
                        />
                      </div>
                    )}
                  </div>
                  <div className="flex-grow-1">
                    <input
                      type="file"
                      id="photo-upload"
                      className="d-none"
                      accept="image/*"
                      onChange={handlePhotoChange}
                      disabled={loading}
                    />
                    <label
                      htmlFor="photo-upload"
                      className="btn btn-outline-primary btn-sm"
                      style={{ cursor: loading ? "not-allowed" : "pointer" }}
                    >
                      <Icon icon="solar:camera-bold" className="me-2" />
                      Choose Photo
                    </label>
                    <p className="text-xs text-secondary-light mt-2 mb-0">
                      Max 5MB • JPG, PNG, GIF
                    </p>
                  </div>
                </div>
              </div>
            </div>

            {/* Dynamic Fields Based on Member Type */}
            {formData.memberType === "Student" && (
              <div className="row gy-3 mt-16">
                <div className="col-12">
                  <h6 className="text-md fw-semibold mb-12">Student Details</h6>
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    University Code <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="universityCode"
                    className="form-control radius-8"
                    placeholder="Enter university code"
                    value={formData.universityCode}
                    onChange={handleChange}
                    required
                    disabled={loading}
                  />
                </div>
              </div>
            )}

            {formData.memberType === "Employee" && (
              <div className="row gy-3 mt-16">
                <div className="col-12">
                  <h6 className="text-md fw-semibold mb-12">
                    Employee Details
                  </h6>
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Employee Code <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="employeeCode"
                    className="form-control radius-8"
                    placeholder="Enter employee code"
                    value={formData.employeeCode}
                    onChange={handleChange}
                    required
                    disabled={loading}
                  />
                </div>
              </div>
            )}

            {formData.memberType === "Relative" && (
              <div className="row gy-3 mt-16">
                <div className="col-12">
                  <h6 className="text-md fw-semibold mb-12">
                    Relative Details
                  </h6>
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Sponsor Employee Code{" "}
                    <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="sponsorEmployeeCode"
                    className="form-control radius-8"
                    placeholder="Enter sponsor employee code"
                    value={formData.sponsorEmployeeCode}
                    onChange={handleChange}
                    required
                    disabled={loading}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Relationship Type <span className="text-danger-600">*</span>
                  </label>
                  <select
                    name="relationshipType"
                    className="form-select radius-8"
                    value={formData.relationshipType}
                    onChange={handleChange}
                    required
                    disabled={loading}
                  >
                    <option value="">Select relationship</option>
                    <option value="Spouse">Spouse</option>
                    <option value="Child">Child</option>
                    <option value="Parent">Parent</option>
                    <option value="Sibling">Sibling</option>
                  </select>
                </div>
              </div>
            )}

            {/* Additional Details */}
            <h6 className="text-md fw-semibold mb-12 mt-24">
              Additional Details
            </h6>
            <div className="row gy-3">
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Date of Birth
                </label>
                <input
                  type="date"
                  name="dob"
                  className="form-control radius-8"
                  value={formData.dob}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Blood Group
                </label>
                <select
                  name="bloodGroup"
                  className="form-select radius-8"
                  value={formData.bloodGroup}
                  onChange={handleChange}
                  disabled={loading}
                >
                  <option value="">Select blood group</option>
                  <option value="A+">A+</option>
                  <option value="A-">A-</option>
                  <option value="B+">B+</option>
                  <option value="B-">B-</option>
                  <option value="O+">O+</option>
                  <option value="O-">O-</option>
                  <option value="AB+">AB+</option>
                  <option value="AB-">AB-</option>
                </select>
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Height (cm)
                </label>
                <input
                  type="number"
                  step="0.01"
                  name="heightCm"
                  className="form-control radius-8"
                  placeholder="Enter height in cm"
                  value={formData.heightCm}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Weight (kg)
                </label>
                <input
                  type="number"
                  step="0.01"
                  name="weightKg"
                  className="form-control radius-8"
                  placeholder="Enter weight in kg"
                  value={formData.weightKg}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-12">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Address
                </label>
                <textarea
                  name="address"
                  className="form-control radius-8"
                  rows="3"
                  placeholder="Enter full address"
                  value={formData.address}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
            </div>

            {/* Emergency Contact */}
            <h6 className="text-md fw-semibold mb-12 mt-24">
              Emergency Contact
            </h6>
            <div className="row gy-3">
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Emergency Contact Name
                </label>
                <input
                  type="text"
                  name="emergencyContactName"
                  className="form-control radius-8"
                  placeholder="Enter contact name"
                  value={formData.emergencyContactName}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Emergency Contact Phone
                </label>
                <input
                  type="tel"
                  name="emergencyContactPhone"
                  className="form-control radius-8"
                  placeholder="Enter contact phone"
                  value={formData.emergencyContactPhone}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-12">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Medical History
                </label>
                <textarea
                  name="medicalHistory"
                  className="form-control radius-8"
                  rows="3"
                  placeholder="Enter any medical conditions or concerns"
                  value={formData.medicalHistory}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
            </div>

            {/* Form Actions */}
            <div className="d-flex align-items-center justify-content-center gap-3 mt-24">
              <button
                type="button"
                className="border border-danger-600 bg-hover-danger-200 text-danger-600 text-md px-56 py-11 radius-8"
                onClick={() => navigate("/dashboard")}
                disabled={loading}
              >
                Cancel
              </button>
              <button
                type="submit"
                className="btn btn-primary border border-primary-600 text-md px-56 py-12 radius-8"
                disabled={loading}
              >
                {loading ? (
                  <>
                    <span
                      className="spinner-border spinner-border-sm me-2"
                      role="status"
                      aria-hidden="true"
                    ></span>
                    Registering...
                  </>
                ) : (
                  "Register Member"
                )}
              </button>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
};

export default MemberRegistration;
