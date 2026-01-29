import { useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import memberService from "../../api/memberService";
import branchService from "../../api/branchService";
import integrationService from "../../api/integrationService";
import apiClient from "../../api/apiClient";
import React, { useState, useEffect } from "react";
import { useAuth } from "../../context/AuthContext";
import ImageCropperModal from "../../components/ImageCropperModal";

const countries = [
  "India",
  "Afghanistan",
  "Albania",
  "Algeria",
  "Andorra",
  "Angola",
  "Antigua and Barbuda",
  "Argentina",
  "Armenia",
  "Australia",
  "Austria",
  "Azerbaijan",
  "Bahamas",
  "Bahrain",
  "Bangladesh",
  "Barbados",
  "Belarus",
  "Belgium",
  "Belize",
  "Benin",
  "Bhutan",
  "Bolivia",
  "Bosnia and Herzegovina",
  "Botswana",
  "Brazil",
  "Brunei",
  "Bulgaria",
  "Burkina Faso",
  "Burundi",
  "Cabo Verde",
  "Cambodia",
  "Cameroon",
  "Canada",
  "Central African Republic",
  "Chad",
  "Chile",
  "China",
  "Colombia",
  "Comoros",
  "Congo (Congo-Brazzaville)",
  "Costa Rica",
  "Croatia",
  "Cuba",
  "Cyprus",
  "Czechia (Czech Republic)",
  "Democratic Republic of the Congo",
  "Denmark",
  "Djibouti",
  "Dominica",
  "Dominican Republic",
  "Ecuador",
  "Egypt",
  "El Salvador",
  "Equatorial Guinea",
  "Eritrea",
  "Estonia",
  "Eswatini (fmr. 'Swaziland')",
  "Ethiopia",
  "Fiji",
  "Finland",
  "France",
  "Gabon",
  "Gambia",
  "Georgia",
  "Germany",
  "Ghana",
  "Greece",
  "Grenada",
  "Guatemala",
  "Guinea",
  "Guinea-Bissau",
  "Guyana",
  "Haiti",
  "Holy See",
  "Honduras",
  "Hungary",
  "Iceland",
  "Indonesia",
  "Iran",
  "Iraq",
  "Ireland",
  "Israel",
  "Italy",
  "Jamaica",
  "Japan",
  "Jordan",
  "Kazakhstan",
  "Kenya",
  "Kiribati",
  "Kuwait",
  "Kyrgyzstan",
  "Laos",
  "Latvia",
  "Lebanon",
  "Lesotho",
  "Liberia",
  "Libya",
  "Liechtenstein",
  "Lithuania",
  "Luxembourg",
  "Madagascar",
  "Malawi",
  "Malaysia",
  "Maldives",
  "Mali",
  "Malta",
  "Marshall Islands",
  "Mauritania",
  "Mauritius",
  "Mexico",
  "Micronesia",
  "Moldova",
  "Monaco",
  "Mongolia",
  "Montenegro",
  "Morocco",
  "Mozambique",
  "Myanmar (formerly Burma)",
  "Namibia",
  "Nauru",
  "Nepal",
  "Netherlands",
  "New Zealand",
  "Nicaragua",
  "Niger",
  "Nigeria",
  "North Korea",
  "North Macedonia",
  "Norway",
  "Oman",
  "Pakistan",
  "Palau",
  "Palestine State",
  "Panama",
  "Papua New Guinea",
  "Paraguay",
  "Peru",
  "Philippines",
  "Poland",
  "Portugal",
  "Qatar",
  "Romania",
  "Russia",
  "Rwanda",
  "Saint Kitts and Nevis",
  "Saint Lucia",
  "Saint Vincent and the Grenadines",
  "Samoa",
  "San Marino",
  "Sao Tome and Principe",
  "Saudi Arabia",
  "Senegal",
  "Serbia",
  "Seychelles",
  "Sierra Leone",
  "Singapore",
  "Slovakia",
  "Slovenia",
  "Solomon Islands",
  "Somalia",
  "South Africa",
  "South Korea",
  "South Sudan",
  "Spain",
  "Sri Lanka",
  "Sudan",
  "Suriname",
  "Sweden",
  "Switzerland",
  "Syria",
  "Tajikistan",
  "Tanzania",
  "Thailand",
  "Timor-Leste",
  "Togo",
  "Tonga",
  "Trinidad and Tobago",
  "Tunisia",
  "Turkey",
  "Turkmenistan",
  "Tuvalu",
  "Uganda",
  "Ukraine",
  "United Arab Emirates",
  "United States of America",
  "Uruguay",
  "Uzbekistan",
  "Vanuatu",
  "Venezuela",
  "Vietnam",
  "Yemen",
  "Zambia",
  "Zimbabwe",
];

const MemberRegistration = () => {
  const navigate = useNavigate();
  const { user, can } = useAuth();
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
    // New Fields for Main App Sync
    nationality: "",
    programme: "",
    batch: "",
    currentYear: "",
    admissionDate: "",
    designation: "",
    department: "",
    dateOfJoining: "",
    designation: "",
    department: "",
    dateOfJoining: "",
    fatherName: "",
    biometricId: "", // Added biometricId
  });

  const [heightUnit, setHeightUnit] = useState("cm"); // 'cm' or 'ft'

  const [photoFile, setPhotoFile] = useState(null);
  const [photoPreview, setPhotoPreview] = useState(null);
  const [showCropper, setShowCropper] = useState(false);
  const [originalImage, setOriginalImage] = useState(null);

  // Search & Lock State
  const [isLocked, setIsLocked] = useState(false);
  const [searchLoading, setSearchLoading] = useState(false);

  React.useEffect(() => {
    fetchBranches();
  }, []);

  React.useEffect(() => {
    if (user && branches.length > 0) {
      if (can("data.access_all")) {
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

    setFormData((prev) => {
      const updated = {
        ...prev,
        [name]: value,
      };

      // Auto-generate password from DOB if DOB changes
      if (name === "dob" && value) {
        // value is YYYY-MM-DD, convert to DDMMYYYY
        const parts = value.split("-");
        if (parts.length === 3) {
          updated.password = `${parts[2]}${parts[1]}${parts[0]}`;
        }
      }

      return updated;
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
        password: "", // Reset password on type change? Maybe not needed if DOB stays.
        // Actually, let's keep DOB if it stays.
      }));
      setIsLocked(false);
    }

    setError("");
    setSuccess("");
  };

  const [emailError, setEmailError] = useState("");
  const [phoneError, setPhoneError] = useState("");

  const [searchResults, setSearchResults] = useState([]);
  const [showDropdown, setShowDropdown] = useState(false);

  // Debounce helper
  useEffect(() => {
    const timer = setTimeout(async () => {
      // Decide which field to search based on memberType
      const query =
        formData.memberType === "Student"
          ? formData.universityCode
          : formData.memberType === "Employee"
            ? formData.employeeCode
            : "";
      const type = formData.memberType === "Student" ? "student" : "employee";

      if (
        query &&
        query.length >= 3 &&
        !isLocked &&
        (formData.memberType === "Student" ||
          formData.memberType === "Employee")
      ) {
        try {
          const res = await apiClient.get(
            `/integrations/search-list?type=${type}&query=${query}`,
          );
          if (res.data.success) {
            setSearchResults(res.data.data);
            setShowDropdown(true);
          }
        } catch (e) {
          console.error("Search list failed", e);
        }
      } else {
        setSearchResults([]);
        setShowDropdown(false);
      }
    }, 500);
    return () => clearTimeout(timer);
  }, [
    formData.universityCode,
    formData.employeeCode,
    formData.memberType,
    isLocked,
  ]);

  const handleSelectUser = (user, typeField) => {
    // Determine code
    let code = "";
    if (formData.memberType === "Student")
      code = user.student_id || user.studentId || user.userCode;
    if (formData.memberType === "Employee")
      code = user.employee_id || user.employeeId || user.userCode;

    // Update form
    setFormData((prev) => ({ ...prev, [typeField]: code }));
    setShowDropdown(false);

    // Trigger full fetch
    handleSearch(code, formData.memberType.toLowerCase());
  };

  const handleClear = () => {
    setIsLocked(false);
    setFormData((prev) => ({
      ...prev,
      firstName: "",
      lastName: "",
      email: "",
      phone: "",
      dob: "",
      gender: "",
      bloodGroup: "",
      nationality: "",
      // Student specific reset
      universityCode: "",
      programme: "",
      batch: "",
      currentYear: "",
      admissionDate: "",
      // Employee specific reset
      employeeCode: "",
      designation: "",
      department: "",
      dateOfJoining: "",
      // Password auto-gen reset
      password: "",
    }));
    setSearchResults([]);
    setSuccess("");
    setError("");
  };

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

  const handleSearch = async (code, type) => {
    setSearchLoading(true);
    setError("");
    setSuccess("");
    try {
      const response = await integrationService.searchUser(code, type);
      if (response.success && response.data) {
        const user = response.data;

        // Helper to capitalize
        const capitalize = (s) =>
          s && typeof s === "string"
            ? s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
            : "";

        // Helper to strip 91 prefix
        const stripPrefix = (ph) =>
          ph && typeof ph === "string" && ph.startsWith("91")
            ? ph.slice(2)
            : ph;

        // Populate Form
        setFormData((prev) => ({
          ...prev,
          firstName:
            user.firstName ||
            user.userDetails?.firstName ||
            user.user?.first_name ||
            prev.firstName,
          lastName:
            user.lastName ||
            user.userDetails?.lastName ||
            user.user?.last_name ||
            prev.lastName,
          // Check various email/phone paths
          email:
            user.email ||
            user.userDetails?.email ||
            user.user?.email ||
            prev.email,
          phone: stripPrefix(
            user.phone ||
              user.userDetails?.phone ||
              user.user?.phone ||
              prev.phone,
          ),

          dob:
            (
              user.dateOfBirth ||
              user.userDetails?.dateOfBirth ||
              user.user?.dob ||
              ""
            ).split("T")[0] || prev.dob,

          // Normalize Gender (male -> Male)
          gender: capitalize(
            user.gender ||
              user.userDetails?.gender ||
              user.user?.gender ||
              prev.gender,
          ),

          // Blood Group
          bloodGroup:
            (
              user.bloodGroup ||
              user.userDetails?.bloodGroup ||
              ""
            ).toUpperCase() || prev.bloodGroup,

          // Extra Fields
          nationality:
            user.nationality ||
            user.userDetails?.nationality ||
            prev.nationality,
          // Student
          programme:
            user.programme || user.userDetails?.programme || prev.programme,
          batch: user.batch || user.userDetails?.batch || prev.batch,
          currentYear: user.year || user.userDetails?.year || prev.currentYear,
          admissionDate:
            (user.admissionDate || user.userDetails?.admissionDate || "").split(
              "T",
            )[0] || prev.admissionDate,
          // Employee
          designation:
            user.designation ||
            user.userDetails?.designation ||
            prev.designation,
          department:
            user.department || user.userDetails?.department || prev.department,
          dateOfJoining:
            (user.dateOfJoining || user.userDetails?.dateOfJoining || "").split(
              "T",
            )[0] || prev.dateOfJoining,

          fatherName:
            user.fatherName || user.userDetails?.fatherName || prev.fatherName,

          // Auto-fill password with DOB for Gym App validation
          // Also set biometric Id if available in the user object
          biometricId: user.biometricId || prev.biometricId, // Added support to pre-fill if available

          password:
            user.dateOfBirth || user.userDetails?.dateOfBirth || user.user?.dob
              ? (
                  user.dateOfBirth ||
                  user.userDetails?.dateOfBirth ||
                  user.user?.dob
                )
                  .split("T")[0]
                  .split("-")
                  .reverse()
                  .join("")
              : prev.password,
        }));

        setIsLocked(true);
        setSuccess("User details fetched from University System.");
      }
    } catch (err) {
      // If 404, just unlock and let them type?
      if (err.statusCode === 404) {
        setError(
          "User not found in University System. Please enter details manually.",
        );
        setIsLocked(false);
      } else {
        setError(err.message || "Error searching user.");
      }
    } finally {
      setSearchLoading(false);
    }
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
    if (!formData.password && !isLocked) {
      // Password required only if not locked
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
    // Weight and Height are now optional
    if (!formData.emergencyContactName) {
      setError("Emergency Contact Name is required");
      return;
    }
    if (!formData.emergencyContactPhone) {
      setError("Emergency Contact Phone is required");
      return;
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
            JSON.stringify(formData.branchIds),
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

  const isFormValid = () => {
    const {
      firstName,
      email,
      phone,
      dob,
      gender,
      weightKg,
      emergencyContactName,
      emergencyContactPhone,
      branchIds,
      memberType,
      universityCode,
      employeeCode,
      nationality,
      programme,
      batch,
      currentYear,
      admissionDate,
      designation,
      department,
      dateOfJoining,
      heightCm,
      heightFt,
      heightIn,
      fatherName,
    } = formData;

    if (
      !firstName ||
      !email ||
      !phone ||
      !dob ||
      !gender ||
      !emergencyContactName ||
      !emergencyContactPhone
    )
      return false;
    if (!branchIds || branchIds.length === 0) return false;

    // Height and Weight are now optional

    // Password required if manual entry (not locked)
    if (!isLocked && !formData.password) return false;

    // Nationality - Required ONLY if Creating New User (not locked)
    if (!isLocked && !nationality) return false;

    // Type Specific
    if (memberType === "Student") {
      if (!universityCode) return false;
      // Extra details required ONLY if creating new user
      if (!isLocked) {
        if (!programme || !batch || !currentYear || !admissionDate)
          return false;
      }
    }
    if (memberType === "Employee") {
      if (!employeeCode) return false;
      // Extra details required ONLY if creating new user
      if (!isLocked) {
        if (!designation || !department || !dateOfJoining) return false;
      }
    }

    if (emailError || phoneError) return false;

    return true;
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
                          formData.memberType || "Student",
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
              {/* Home Branch Selection */}
              <div className="col-12 mt-3">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Home Branch <span className="text-danger-600">*</span>
                  <span className="text-xs text-secondary-light ms-2">
                    (Primary location)
                  </span>
                </label>
                <div className="d-flex flex-wrap gap-2">
                  {branches.map((branch) => {
                    const isSelected = formData.homeBranchId === branch.id;
                    return (
                      <button
                        key={`home-${branch.id}`}
                        type="button"
                        onClick={() => {
                          setFormData((prev) => {
                            // If changing home branch, ensure it's also in access list
                            const currentAccess = prev.branchIds || [];
                            const newAccess = currentAccess.includes(branch.id)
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
                            : "btn-outline-light border-neutral-200 text-secondary-light hover-bg-neutral-50"
                        }`}
                      >
                        {branch.name}
                        {isSelected && (
                          <Icon icon="solar:home-bold" className="ms-2" />
                        )}
                      </button>
                    );
                  })}
                </div>
                {!formData.homeBranchId && (
                  <p className="text-danger-600 text-xs mt-1">
                    Please select a home branch
                  </p>
                )}
              </div>

              {/* Access Branches Selection */}
              <div className="col-12 mt-3">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Access Branches
                  <span className="text-xs text-secondary-light ms-2">
                    (Includes Home Branch automatically)
                  </span>
                </label>
                <div className="d-flex flex-wrap gap-2">
                  {branches.map((branch) => {
                    const isSelected = formData.branchIds?.includes(branch.id);
                    const isHome = formData.homeBranchId === branch.id;
                    return (
                      <button
                        key={`access-${branch.id}`}
                        type="button"
                        disabled={isHome} // Cannot remove home branch from access
                        onClick={() => {
                          const currentIds = formData.branchIds || [];
                          const newIds = isSelected
                            ? currentIds.filter((id) => id !== branch.id)
                            : [...currentIds, branch.id];
                          setFormData({ ...formData, branchIds: newIds });
                        }}
                        className={`btn btn-sm px-3 py-2 radius-8 fw-medium transition-2 border ${
                          isSelected
                            ? "btn-primary border-primary" // Keep it primary style even if disabled (home)
                            : "btn-outline-light border-neutral-200 text-secondary-light hover-bg-neutral-50"
                        } ${isHome ? "opacity-75 cursor-not-allowed" : ""}`}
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
                  })}
                </div>
                {(!formData.branchIds || formData.branchIds.length === 0) && (
                  <p className="text-danger-600 text-xs mt-1">
                    At least one branch (Home) is required
                  </p>
                )}
              </div>
            </div>

            {/* Dynamic Fields Based on Member Type */}
            {formData.memberType === "Student" && (
              <div className="row gy-3 mt-16">
                <div className="col-12">
                  <h6 className="text-md fw-semibold mb-12">Student Details</h6>
                </div>
                <div className="d-flex align-items-end gap-2">
                  <div className="flex-grow-1">
                    <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                      University Code <span className="text-danger-600">*</span>
                    </label>
                    <div className="position-relative">
                      <input
                        type="text"
                        name="universityCode"
                        className="form-control radius-8"
                        placeholder="Enter university code"
                        value={formData.universityCode}
                        onChange={handleChange}
                        required
                        disabled={loading || isLocked}
                        autoComplete="off"
                      />
                      {showDropdown &&
                        formData.memberType === "Student" &&
                        searchResults.length > 0 && (
                          <ul
                            className="dropdown-menu show w-100 position-absolute"
                            style={{
                              maxHeight: "200px",
                              overflowY: "auto",
                              top: "100%",
                              zIndex: 1050,
                            }}
                          >
                            {searchResults.map((user, idx) => (
                              <li
                                key={idx}
                                className="dropdown-item cursor-pointer"
                                onClick={() =>
                                  handleSelectUser(user, "universityCode")
                                }
                              >
                                <strong>
                                  {user.first_name || user.firstName}{" "}
                                  {user.last_name || user.lastName}
                                </strong>{" "}
                                -{" "}
                                {user.student_id ||
                                  user.studentId ||
                                  user.userCode}{" "}
                                ({user.phone || user.user?.phone})
                              </li>
                            ))}
                          </ul>
                        )}
                    </div>
                  </div>
                  {isLocked ? (
                    <button
                      type="button"
                      className="btn btn-danger-600"
                      style={{ marginBottom: "2px" }}
                      onClick={handleClear}
                    >
                      Clear
                    </button>
                  ) : (
                    <button
                      type="button"
                      className="btn btn-primary"
                      style={{ marginBottom: "2px" }}
                      disabled={searchLoading || !formData.universityCode}
                      onClick={() =>
                        handleSearch(formData.universityCode, "student")
                      }
                    >
                      {searchLoading ? "Searching..." : "Search"}
                    </button>
                  )}
                </div>
                {/* Student Extra Details */}
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Programme <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="programme"
                    className="form-control radius-8"
                    placeholder="e.g. B.Tech"
                    value={formData.programme}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.programme)}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Batch <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="batch"
                    className="form-control radius-8"
                    placeholder="e.g. 2023-2027"
                    value={formData.batch}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.batch)}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Current Year <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="number"
                    name="currentYear"
                    className="form-control radius-8"
                    placeholder="e.g. 1"
                    value={formData.currentYear}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.currentYear)}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Admission Date <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="date"
                    name="admissionDate"
                    className="form-control radius-8"
                    value={formData.admissionDate}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.admissionDate)}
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
                <div className="d-flex align-items-end gap-2">
                  <div className="flex-grow-1">
                    <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                      Employee Code <span className="text-danger-600">*</span>
                    </label>
                    <div className="position-relative">
                      <input
                        type="text"
                        name="employeeCode"
                        className="form-control radius-8"
                        value={formData.employeeCode}
                        onChange={handleChange}
                        required
                        disabled={loading || isLocked}
                        autoComplete="off"
                      />
                      {showDropdown &&
                        formData.memberType === "Employee" &&
                        searchResults.length > 0 && (
                          <ul
                            className="dropdown-menu show w-100 position-absolute"
                            style={{
                              maxHeight: "200px",
                              overflowY: "auto",
                              top: "100%",
                              zIndex: 1050,
                            }}
                          >
                            {searchResults.map((user, idx) => (
                              <li
                                key={idx}
                                className="dropdown-item cursor-pointer"
                                onClick={() =>
                                  handleSelectUser(user, "employeeCode")
                                }
                              >
                                <strong>
                                  {user.first_name || user.firstName}{" "}
                                  {user.last_name || user.lastName}
                                </strong>{" "}
                                -{" "}
                                {user.employee_id ||
                                  user.employeeId ||
                                  user.userCode}{" "}
                                ({user.phone || user.user?.phone})
                              </li>
                            ))}
                          </ul>
                        )}
                    </div>
                  </div>
                  {isLocked ? (
                    <button
                      type="button"
                      className="btn btn-danger-600"
                      style={{ marginBottom: "2px" }}
                      onClick={handleClear}
                    >
                      Clear
                    </button>
                  ) : (
                    <button
                      type="button"
                      className="btn btn-primary"
                      style={{ marginBottom: "2px" }}
                      disabled={searchLoading || !formData.employeeCode}
                      onClick={() =>
                        handleSearch(formData.employeeCode, "employee")
                      }
                    >
                      {searchLoading ? "Searching..." : "Search"}
                    </button>
                  )}
                </div>
                {/* Employee Extra Details */}
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Designation <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="designation"
                    className="form-control radius-8"
                    placeholder="e.g. Professor"
                    value={formData.designation}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.designation)}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Department <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    name="department"
                    className="form-control radius-8"
                    placeholder="e.g. Computer Science"
                    value={formData.department}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.department)}
                  />
                </div>
                <div className="col-md-6">
                  <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                    Date of Joining <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="date"
                    name="dateOfJoining"
                    className="form-control radius-8"
                    value={formData.dateOfJoining}
                    onChange={handleChange}
                    disabled={loading || (isLocked && !!formData.dateOfJoining)}
                  />
                </div>
              </div>
            )}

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
                  disabled={loading || (isLocked && !!formData.firstName)}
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
                  disabled={loading || (isLocked && !!formData.lastName)}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Father's Name
                </label>
                <input
                  type="text"
                  name="fatherName"
                  className="form-control radius-8"
                  placeholder="Enter father's name"
                  value={formData.fatherName}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Email <span className="text-danger-600">*</span>
                </label>
                <input
                  name="email"
                  className={`form-control radius-8 ${
                    emailError ? "is-invalid" : ""
                  }`}
                  placeholder="Enter email address"
                  value={formData.email}
                  onChange={handleChange}
                  onBlur={handleBlur}
                  required
                  disabled={loading || isLocked}
                />
                {emailError && (
                  <div className="invalid-feedback">{emailError}</div>
                )}
              </div>
              {/* Password Removed - Auto-generated from DOB */}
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
                  disabled={loading || isLocked}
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
                  disabled={loading || (isLocked && !!formData.gender)} // Locked if fetched
                  required
                >
                  <option value="">Select Gender</option>
                  <option value="Male">Male</option>
                  <option value="Female">Female</option>
                  <option value="Other">Other</option>
                </select>
              </div>
              <div className="col-md-6">
                <label className="form-label fw-semibold text-primary-light text-sm mb-8">
                  Nationality <span className="text-danger-600">*</span>
                </label>
                <select
                  name="nationality"
                  className="form-select radius-8"
                  value={formData.nationality}
                  onChange={handleChange}
                  disabled={loading || isLocked}
                >
                  <option value="">Select Nationality</option>
                  {countries.map((c) => (
                    <option key={c} value={c}>
                      {c}
                    </option>
                  ))}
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
                  Biometric ID
                  <span className="text-xs text-secondary-light ms-2">
                    (Optional)
                  </span>
                </label>
                <input
                  type="text"
                  name="biometricId"
                  className="form-control radius-8"
                  placeholder="Enter biometric ID"
                  value={formData.biometricId}
                  onChange={handleChange}
                  disabled={loading}
                />
              </div>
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
                  disabled={loading || (isLocked && !!formData.dob)}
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
                  Height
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
                disabled={loading || !isFormValid()}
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
