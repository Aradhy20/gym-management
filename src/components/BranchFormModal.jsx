import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import branchService from "../api/branchService";

const BranchFormModal = ({ show, onClose, onSuccess, branch }) => {
  const [formData, setFormData] = useState({
    name: "",
    code: "",
    address: "",
    phone: "",
    email: "",
    managerName: "",
    isActive: true,
  });
  const [loading, setLoading] = useState(false);

  useEffect(() => {
    if (branch) {
      setFormData({
        name: branch.name || "",
        code: branch.code || "",
        address: branch.address || "", // Mapped correctly now
        phone: branch.phone || "", // Mapped correctly now
        email: branch.email || "",
        managerName: branch.managerName || "",
        isActive: branch.status ?? true,
      });
    } else {
      setFormData({
        name: "",
        code: "",
        address: "",
        phone: "",
        email: "",
        managerName: "",
        isActive: true,
      });
    }
  }, [branch, show]);

  if (!show) return null;

  const handleChange = (e) => {
    const { name, value, type, checked } = e.target;
    setFormData((prev) => ({
      ...prev,
      [name]: type === "checkbox" ? checked : value,
    }));
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);

    try {
      if (branch) {
        await branchService.update(branch.id, formData);
        toast.success("Branch updated successfully");
      } else {
        await branchService.create(formData);
        toast.success("Branch created successfully");
      }
      onSuccess();
      onClose();
    } catch (err) {
      console.error("Branch save error:", err);
      toast.error(err.response?.data?.message || "Failed to save branch");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div
      className="modal fade show d-block"
      tabIndex="-1"
      role="dialog"
      style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
    >
      <div className="modal-dialog modal-dialog-centered modal-lg">
        <div className="modal-content radius-16 bg-base">
          <div className="modal-header py-16 px-24 border border-top-0 border-start-0 border-end-0">
            <h1 className="modal-title fs-5" id="exampleModalLabel">
              {branch ? "Edit Branch" : "Add New Branch"}
            </h1>
            <button
              type="button"
              className="btn-close"
              onClick={onClose}
              aria-label="Close"
            ></button>
          </div>
          <div className="modal-body p-24">
            <form onSubmit={handleSubmit}>
              <div className="row">
                <div className="col-md-6 mb-20">
                  <label
                    htmlFor="name"
                    className="form-label fw-semibold text-primary-light text-sm mb-8"
                  >
                    Branch Name <span className="text-danger-600">*</span>
                  </label>
                  <input
                    type="text"
                    className="form-control radius-8"
                    id="name"
                    name="name"
                    value={formData.name}
                    onChange={handleChange}
                    placeholder="e.g. Main Branch"
                    required
                  />
                </div>
                <div className="col-md-6 mb-20">
                  <label
                    htmlFor="code"
                    className="form-label fw-semibold text-primary-light text-sm mb-8"
                  >
                    Branch Code{" "}
                    <span className="text-secondary-light text-xs">
                      (Optional)
                    </span>
                  </label>
                  <input
                    type="text"
                    className="form-control radius-8"
                    id="code"
                    name="code"
                    value={formData.code}
                    onChange={handleChange}
                    placeholder="Auto-generated if empty"
                    disabled={!!branch} // Disable if editing
                  />
                </div>
                <div className="col-md-6 mb-20">
                  <label
                    htmlFor="managerName"
                    className="form-label fw-semibold text-primary-light text-sm mb-8"
                  >
                    Manager Name
                  </label>
                  <input
                    type="text"
                    className="form-control radius-8"
                    id="managerName"
                    name="managerName"
                    value={formData.managerName}
                    onChange={handleChange}
                    placeholder="e.g. John Doe"
                  />
                </div>
                <div className="col-md-6 mb-20">
                  <label
                    htmlFor="phone"
                    className="form-label fw-semibold text-primary-light text-sm mb-8"
                  >
                    Contact Number
                  </label>
                  <input
                    type="text"
                    className="form-control radius-8"
                    id="phone"
                    name="phone"
                    value={formData.phone}
                    onChange={handleChange}
                    placeholder="Enter phone number"
                  />
                </div>
                <div className="col-md-6 mb-20">
                  <label
                    htmlFor="email"
                    className="form-label fw-semibold text-primary-light text-sm mb-8"
                  >
                    Email
                  </label>
                  <input
                    type="email"
                    className="form-control radius-8"
                    id="email"
                    name="email"
                    value={formData.email}
                    onChange={handleChange}
                    placeholder="Enter email address"
                  />
                </div>
                <div className="col-12 mb-20">
                  <label
                    htmlFor="address"
                    className="form-label fw-semibold text-primary-light text-sm mb-8"
                  >
                    Address / Location
                  </label>
                  <textarea
                    className="form-control radius-8"
                    id="address"
                    name="address"
                    value={formData.address}
                    onChange={handleChange}
                    rows="3"
                    placeholder="Enter full address"
                  ></textarea>
                </div>
                <div className="col-12 mb-20">
                  <div className="form-check d-flex align-items-center gap-2">
                    <input
                      className="form-check-input"
                      type="checkbox"
                      id="isActive"
                      name="isActive"
                      checked={formData.isActive}
                      onChange={handleChange}
                    />
                    <label
                      className="form-check-label text-secondary-light"
                      htmlFor="isActive"
                    >
                      Active
                    </label>
                  </div>
                </div>
              </div>
              <div className="d-flex align-items-center justify-content-end gap-3 mt-24">
                <button
                  type="button"
                  className="btn btn-secondary border radius-8 px-20 py-11 text-md"
                  onClick={onClose}
                >
                  Cancel
                </button>
                <button
                  type="submit"
                  className="btn btn-primary radius-8 px-20 py-11 text-md"
                  disabled={loading}
                >
                  {loading
                    ? "Saving..."
                    : branch
                      ? "Update Changes"
                      : "Create Branch"}
                </button>
              </div>
            </form>
          </div>
        </div>
      </div>
    </div>
  );
};

export default BranchFormModal;
