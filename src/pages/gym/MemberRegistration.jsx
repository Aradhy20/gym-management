import { useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import memberService from "../../api/memberService";
import branchService from "../../api/branchService";
import apiClient from "../../api/apiClient";
import React, { useState } from "react";
import { useAuth } from "../../context/AuthContext";
import ImageCropperModal from "../../components/ImageCropperModal";

const MemberRegistration = () => {
  const navigate = useNavigate();
  const { user, hasRole } = useAuth();
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");
  const [branches, setBranches] = useState([]);

  const [formData, setFormData] = useState({
    homeBranchId: "",
    branchIds: [],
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
    heightFt: "",
    heightIn: "",
  });

  const [heightUnit, setHeightUnit] = useState("cm"); // 'cm' or 'ft'

  const [photoFile, setPhotoFile] = useState(null);
  const [photoPreview, setPhotoPreview] = useState(null);
  const [showCropper, setShowCropper] = useState(false);
  const [originalImage, setOriginalImage] = useState(null);

  React.useEffect(() => {
    fetchBranches();
  }, []);

  React.useEffect(() => {
    if (user && branches.length > 0) {
      if (hasRole("super_admin")) {
        // Optionally set a default or leave empty
      } else {
        // For branch managers, pre-select their home branch (they can add others if available)
        if (
          user.home_branch_id &&
          !formData.branchIds.includes(user.home_branch_id)
        ) {
          setFormData((prev) => ({
            ...prev,
            branchIds: [user.home_branch_id],
            homeBranchId: user.home_branch_id,
          }));
        }
      }
    }
  }, [user, branches]);

  const fetchBranches = async () => {
    try {
      const response = await branchService.getAll();
      if (response.success) {
        setBranches(response.data);
      }
    } catch (err) {
      console.error("Failed to fetch branches", err);
    }
  };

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

      // Read file for cropper
      const reader = new FileReader();
      reader.onloadend = () => {
        setOriginalImage(reader.result);
        setShowCropper(true);
      };
      reader.readAsDataURL(file);
      setError("");
    }
  };

  const handleCropComplete = (croppedBlob) => {
    // Create a File from the Blob
    const file = new File([croppedBlob], "profile-pic.jpg", {
      type: "image/jpeg",
    });
    setPhotoFile(file);

    // Create preview
    const reader = new FileReader();
    reader.onloadend = () => {
      setPhotoPreview(reader.result);
    };
    reader.readAsDataURL(file);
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

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setSuccess("");

    if (emailError || phoneError) {
      setError("Please fix the validation errors before submitting.");
      return;
    }

    // Required Field Validation
    if (!formData.firstName) {
      setError("First Name is required");
      return;
    }
    if (!formData.email) {
      setError("Email is required");
      return;
    }
    if (!formData.password) {
      setError("Password is required");
      return;
    }
    if (!formData.phone) {
      setError("Phone is required");
      return;
    }
    if (!formData.dob) {
      setError("Date of Birth is required");
      return;
    }
    if (!formData.gender) {
      setError("Gender is required");
      return;
    }
    if (!formData.weightKg) {
      setError("Weight is required");
      return;
    }
    if (!formData.emergencyContactName) {
      setError("Emergency Contact Name is required");
      return;
    }
    if (!formData.emergencyContactPhone) {
      setError("Emergency Contact Phone is required");
      return;
    }

    // Height Validation
    if (heightUnit === "cm") {
      if (!formData.heightCm) {
        setError("Height (cm) is required");
        return;
      }
    } else {
      if (!formData.heightFt && !formData.heightIn) {
        setError("Height (ft/in) is required");
        return;
      }
    }

    // Validations
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(formData.email)) {
      setError("Please enter a valid email address");
      return;
    }

    const phoneRegex = /^\d{10}$/; // Simple 10 digit validation
    if (formData.phone && !phoneRegex.test(formData.phone)) {
      setError("Please enter a valid 10-digit phone number");
      return;
    }

    if (!formData.branchIds || formData.branchIds.length === 0) {
      setError("Please select at least one branch");
      return;
    }

    setLoading(true);

    try {
      // First, register the member
      // CHANGE: Construct FormData instead of JSON
      const formDataToSend = new FormData();

      // Append standard fields
      Object.keys(formData).forEach((key) => {
        if (key === "branchIds") {
          // Append branchIds as a JSON string for simple parsing or loop
          // Let's loop to be standard form-data array style (or JSON string if backend prefers)
          // Backend logic I wrote attempts JSON.parse first, then array wrap.
          // Sending as JSON string is safer for complex arrays in FormData if not using qs
          formDataToSend.append(
            "branchIds",
            JSON.stringify(formData.branchIds)
          );
        } else if (key === "heightCm" && heightUnit === "ft") {
          formDataToSend.append("heightCm", "");
        } else if (
          (key === "heightFt" || key === "heightIn") &&
          heightUnit === "cm"
        ) {
          formDataToSend.append(key, "");
        } else {
          formDataToSend.append(key, formData[key] || "");
        }
      });

      // Append Photo
      if (photoFile) {
        formDataToSend.append("photo", photoFile);
      }

      // API call - explicitly set content-type? usually axios auto-sets multipart/form-data with boundary
      // But we need to ensure memberService.create handles it.
      // memberService.create calls apiClient.post('', data).
      // apiClient.post supports FormData.

      const response = await memberService.create(formDataToSend);

      // No separate upload step needed now!

      // Redirect immediately with success message
      navigate("/members", {
        state: { message: "Member registered successfully!" },
      });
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
                <div className="position-relative d-inline-flex bg-neutral-50 radius-8 p-1 gap-2 border border-neutral-200">
                  {/* Slider Background */}
                  <div
                    className="position-absolute bg-primary radius-6"
                    style={{
                      height: "calc(100% - 8px)",
                      top: "4px",
                      left: `calc(4px + ${
                        ["Student", "Employee", "Relative"].indexOf(
                          formData.memberType || "Student"
                        ) * 33.333
                      }%)`,
                      width: "calc(33.333% - 8px)", // approximate, simplified for p-1
                      // Accurate math: (100% - 8px gap total) / 3 ? No p-1 is 4px. total padding 8px?
                      // With p-1 (0.25rem = 4px).
                      // left = 4px + (index * ((100%-8px)/3))
                      // width = ((100%-8px)/3)
                      // Ideally use flexbox logic or simple % if padding is small.
                      // Let's stick to the previous working math for p-1 from Step 695:
                      // left: `calc(${index * 33.333}% + 4px)`
                      // width: "calc(33.333% - 8px)"
                      transition: "all 0.3s cubic-bezier(0.4, 0, 0.2, 1)",
                      opacity: formData.memberType ? 1 : 0,
                    }}
                  />

                  {/* Tab Buttons */}
                  {[
                    { type: "Student", icon: "solar:user-id-bold" },
                    { type: "Employee", icon: "solar:case-round-bold" },
                    {
                      type: "Relative",
                      icon: "solar:users-group-rounded-bold",
                    },
                  ].map((item) => (
                    <button
                      key={item.type}
                      type="button"
                      onClick={() =>
                        handleChange({
                          target: { name: "memberType", value: item.type },
                        })
                      }
                      disabled={loading}
                      className={`position-relative z-1 btn btn-sm px-20 py-8 radius-6 fw-medium transition-2 border-0 d-flex align-items-center justify-content-center gap-2 ${
                        formData.memberType === item.type
                          ? "text-white"
                          : "text-secondary-light hover-text-primary"
                      }`}
                      style={{
                        minWidth: "120px",
                        background: "transparent",
                      }}
                    >
                      <Icon icon={item.icon} className="text-lg" />
                      {item.type}
                    </button>
                  ))}
                </div>
              </div>

              {/* Branch Selection */}
              <div className="col-12 mt-3">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Assign Branches <span className="text-danger-600">*</span>
                  <span className="text-xs text-secondary-light ms-2">
                    (Select multiple if needed)
                  </span>
                </label>
                <div className="d-flex flex-wrap gap-2">
                  {branches.map((branch) => {
                    const isSelected = formData.branchIds?.includes(branch.id);
                    return (
                      <button
                        key={branch.id}
                        type="button"
                        onClick={() => {
                          const currentIds = formData.branchIds || [];
                          const newIds = isSelected
                            ? currentIds.filter((id) => id !== branch.id)
                            : [...currentIds, branch.id];
                          setFormData({ ...formData, branchIds: newIds });
                        }}
                        className={`btn btn-sm px-3 py-2 radius-8 fw-medium transition-2 border ${
                          isSelected
                            ? "btn-primary border-primary"
                            : "btn-outline-light border-neutral-200 text-secondary-light hover-bg-neutral-50"
                        }`}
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
                  })}
                </div>
                {(!formData.branchIds || formData.branchIds.length === 0) && (
                  <p className="text-danger-600 text-xs mt-1">
                    Please select at least one branch
                  </p>
                )}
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
                  Email <span className="text-danger-600">*</span>
                </label>
                <input
                  type="email"
                  name="email"
                  className={`form-control radius-8 ${
                    emailError ? "is-invalid" : ""
                  }`}
                  placeholder="Enter email address"
                  value={formData.email}
                  onChange={handleChange}
                  onBlur={handleBlur}
                  required
                  disabled={loading}
                />
                {emailError && (
                  <div className="invalid-feedback">{emailError}</div>
                )}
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
                  Phone <span className="text-danger-600">*</span>
                </label>
                <input
                  type="tel"
                  name="phone"
                  className={`form-control radius-8 ${
                    phoneError ? "is-invalid" : ""
                  }`}
                  placeholder="Enter phone number"
                  value={formData.phone}
                  onChange={handleChange}
                  onBlur={handleBlur}
                  required
                  disabled={loading}
                />
                {phoneError && (
                  <div className="invalid-feedback">{phoneError}</div>
                )}
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Gender <span className="text-danger-600">*</span>
                </label>
                <select
                  name="gender"
                  className="form-select radius-8"
                  value={formData.gender}
                  onChange={handleChange}
                  required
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
                  Date of Birth <span className="text-danger-600">*</span>
                </label>
                <input
                  type="date"
                  name="dob"
                  className="form-control radius-8"
                  value={formData.dob}
                  onChange={handleChange}
                  required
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
                  Height <span className="text-danger-600">*</span>
                </label>
                <div className="d-flex gap-2 mb-2">
                  <div className="form-check">
                    <input
                      className="form-check-input"
                      type="radio"
                      name="heightUnit"
                      id="unitCm"
                      checked={heightUnit === "cm"}
                      onChange={() => setHeightUnit("cm")}
                      disabled={loading}
                    />
                    <label className="form-check-label" htmlFor="unitCm">
                      CM
                    </label>
                  </div>
                  <div className="form-check">
                    <input
                      className="form-check-input"
                      type="radio"
                      name="heightUnit"
                      id="unitFt"
                      checked={heightUnit === "ft"}
                      onChange={() => setHeightUnit("ft")}
                      disabled={loading}
                    />
                    <label className="form-check-label" htmlFor="unitFt">
                      Feet/Inches
                    </label>
                  </div>
                </div>

                {heightUnit === "cm" ? (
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
                ) : (
                  <div className="d-flex gap-2">
                    <input
                      type="number"
                      step="1"
                      name="heightFt"
                      className="form-control radius-8"
                      placeholder="Ft"
                      value={formData.heightFt}
                      onChange={handleChange}
                      disabled={loading}
                    />
                    <input
                      type="number"
                      step="0.1"
                      name="heightIn"
                      className="form-control radius-8"
                      placeholder="In"
                      value={formData.heightIn}
                      onChange={handleChange}
                      disabled={loading}
                    />
                  </div>
                )}
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Weight (kg) <span className="text-danger-600">*</span>
                </label>
                <input
                  type="number"
                  step="0.01"
                  name="weightKg"
                  className="form-control radius-8"
                  placeholder="Enter weight in kg"
                  value={formData.weightKg}
                  onChange={handleChange}
                  required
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
                  Emergency Contact Name{" "}
                  <span className="text-danger-600">*</span>
                </label>
                <input
                  type="text"
                  name="emergencyContactName"
                  className="form-control radius-8"
                  placeholder="Enter contact name"
                  value={formData.emergencyContactName}
                  onChange={handleChange}
                  required
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Emergency Contact Phone{" "}
                  <span className="text-danger-600">*</span>
                </label>
                <input
                  type="tel"
                  name="emergencyContactPhone"
                  className="form-control radius-8"
                  placeholder="Enter contact phone"
                  value={formData.emergencyContactPhone}
                  onChange={handleChange}
                  required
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
      <ImageCropperModal
        show={showCropper}
        image={originalImage}
        onClose={() => setShowCropper(false)}
        onCropComplete={handleCropComplete}
      />
    </div>
  );
};

export default MemberRegistration;
