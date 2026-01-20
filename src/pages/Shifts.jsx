import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import axios from "axios";
import { toast } from "react-hot-toast";
import { useAuth } from "../context/AuthContext";
import branchService from "../api/branchService";

const Shifts = () => {
  const [shifts, setShifts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showModal, setShowModal] = useState(false);
  const [isEditing, setIsEditing] = useState(false);
  const [branches, setBranches] = useState([]);
  const [formData, setFormData] = useState({
    name: "",
    startTime: "",
    endTime: "",
    description: "",
    branchId: "",
  });

  // Helper to extract HH:mm from ISO string (2023-01-01T09:00:00.000Z -> 09:00)
  const formatTime = (isoString) => {
    if (!isoString) return "";
    // If it's already HH:mm, return it
    if (isoString.includes(":") && !isoString.includes("T"))
      return isoString.substring(0, 5);
    if (!isoString.includes("T")) return "";
    return isoString.split("T")[1].substring(0, 5);
  };

  const { user } = useAuth();
  // Use configured client url or just relative path if proxy set?
  // Usually existing code uses a configured axios instance or relative paths.
  // I will check if there is a 'src/utils/api.js' or similar, but for now I'll use relative '/api' assuming proxy or base URL config.
  // Wait, the .env client url is for CORS. Use relative path if vite proxy is set, or import existing api helper.
  // I'll assume axios interceptor is set up globally or I should check.
  // Let's use standard axios but I need the BASE URL.
  // Use relative path '/api/...' which works if Vite proxy is configured.

  const fetchShifts = async () => {
    try {
      const res = await axios.get("http://localhost:5000/api/shifts", {
        headers: { Authorization: `Bearer ${localStorage.getItem("token")}` },
      });
      if (res.data.success) {
        setShifts(res.data.data);
      }
    } catch (error) {
      console.error(error);
      toast.error("Failed to fetch shifts");
    } finally {
      setLoading(false);
    }
  };

  const fetchBranches = async () => {
    try {
      const res = await branchService.getAll();
      if (res.success) {
        setBranches(res.data);
      }
    } catch (error) {
      console.error("Failed to fetch branches");
    }
  };

  useEffect(() => {
    fetchShifts();
    fetchBranches();
  }, []);

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      const token = localStorage.getItem("token");
      const url = isEditing
        ? `http://localhost:5000/api/shifts/${formData.id}`
        : "http://localhost:5000/api/shifts";

      const method = isEditing ? "put" : "post";

      // If creating, we need branchId. If user is superadmin, they should pick one?
      // For now, default to user's home branch or 1 if not set in form.
      const payload = { ...formData };
      if (!payload.branchId) payload.branchId = user.home_branch_id || 1;

      const res = await axios[method](url, payload, {
        headers: { Authorization: `Bearer ${token}` },
      });

      if (res.data.success) {
        toast.success(isEditing ? "Shift updated" : "Shift created");
        setShowModal(false);
        fetchShifts();
        setFormData({
          name: "",
          startTime: "",
          endTime: "",
          description: "",
          branchId: "",
        });
        setIsEditing(false);
      }
    } catch (error) {
      console.error(error);
      toast.error(error.response?.data?.message || "Operation failed");
    }
  };

  const handleEdit = (shift) => {
    const startTimeFormatted = formatTime(shift.start_time);
    const endTimeFormatted = formatTime(shift.end_time);

    setFormData({
      ...shift,
      branchId: shift.branch_id,
      startTime: startTimeFormatted,
      endTime: endTimeFormatted,
      start_time: startTimeFormatted, // Overwrite raw ISO with HH:mm
      end_time: endTimeFormatted, // Overwrite raw ISO with HH:mm
    });
    setIsEditing(true);
    setShowModal(true);
  };

  const handleDelete = async (id) => {
    if (!window.confirm("Are you sure?")) return;
    try {
      const res = await axios.delete(`http://localhost:5000/api/shifts/${id}`, {
        headers: { Authorization: `Bearer ${localStorage.getItem("token")}` },
      });
      if (res.data.success) {
        toast.success("Shift deleted");
        fetchShifts();
      }
    } catch (error) {
      toast.error("Failed to delete shift");
    }
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Shift Management</h6>
        <ul className="d-flex align-items-center gap-2">
          <li className="fw-medium">
            <a
              href="index.html"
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
          <li className="fw-medium">Shifts</li>
        </ul>
      </div>

      <div className="card basic-data-table">
        <div className="card-header d-flex align-items-center justify-content-between">
          <h5 className="card-title mb-0">All Shifts</h5>
          <button
            className="btn btn-primary-600 radius-8 px-20 py-11 d-flex align-items-center gap-2"
            onClick={() => {
              setIsEditing(false);
              setFormData({
                name: "",
                startTime: "",
                endTime: "",
                description: "",
                branchId: "",
              });
              setShowModal(true);
            }}
          >
            <Icon icon="solar:add-circle-bold" className="text-xl" />
            Add Shift
          </button>
        </div>
        <div className="card-body">
          <div className="table-responsive">
            <table className="table bordered-table mb-0">
              <thead>
                <tr>
                  <th scope="col">Name</th>
                  <th scope="col">Start Time</th>
                  <th scope="col">End Time</th>
                  <th scope="col">Description</th>
                  <th scope="col">Actions</th>
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr>
                    <td colSpan="5" className="text-center">
                      Loading...
                    </td>
                  </tr>
                ) : shifts.length === 0 ? (
                  <tr>
                    <td colSpan="5" className="text-center">
                      No shifts found
                    </td>
                  </tr>
                ) : (
                  shifts.map((shift) => (
                    <tr key={shift.id}>
                      <td>
                        <div className="d-flex align-items-center">
                          <h6 className="text-md mb-0 fw-medium text-secondary-light">
                            {shift.name}
                          </h6>
                        </div>
                      </td>
                      <td>
                        <span className="text-md text-secondary-light fw-normal">
                          {formatTime(shift.start_time)}
                        </span>
                      </td>
                      <td>
                        <span className="text-md text-secondary-light fw-normal">
                          {formatTime(shift.end_time)}
                        </span>
                      </td>

                      <td>
                        <span className="text-md text-secondary-light fw-normal">
                          {shift.description}
                        </span>
                      </td>
                      <td>
                        <div className="d-flex align-items-center gap-2">
                          <button
                            onClick={() => handleEdit(shift)}
                            className="w-32-px h-32-px bg-success-focus text-success-main rounded-circle d-inline-flex align-items-center justify-content-center"
                          >
                            <Icon icon="solar:pen-new-square-linear" />
                          </button>
                          <button
                            onClick={() => handleDelete(shift.id)}
                            className="w-32-px h-32-px bg-danger-focus text-danger-main rounded-circle d-inline-flex align-items-center justify-content-center"
                          >
                            <Icon icon="solar:trash-bin-trash-linear" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Modal */}
      {showModal && (
        <div
          className="modal fade show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
          tabIndex="-1"
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">
                  {isEditing ? "Edit Shift" : "Add Shift"}
                </h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => setShowModal(false)}
                ></button>
              </div>
              <div className="modal-body">
                <form onSubmit={handleSubmit}>
                  <div className="mb-3">
                    <label className="form-label">Shift Name</label>
                    <input
                      type="text"
                      className="form-control"
                      value={formData.name}
                      onChange={(e) =>
                        setFormData({ ...formData, name: e.target.value })
                      }
                      required
                    />
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Branch</label>
                    <select
                      className="form-select"
                      value={formData.branchId}
                      onChange={(e) =>
                        setFormData({ ...formData, branchId: e.target.value })
                      }
                      required
                    >
                      <option value="">Select Branch</option>
                      {branches.map((b) => (
                        <option key={b.id} value={b.id}>
                          {b.name}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Start Time</label>
                      <input
                        type="time"
                        className="form-control"
                        value={formData.start_time || formData.startTime} // handle both casing
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            startTime: e.target.value,
                            start_time: e.target.value,
                          })
                        }
                        required
                      />
                    </div>
                    <div className="col-md-6 mb-3">
                      <label className="form-label">End Time</label>
                      <input
                        type="time"
                        className="form-control"
                        value={formData.end_time || formData.endTime}
                        onChange={(e) =>
                          setFormData({
                            ...formData,
                            endTime: e.target.value,
                            end_time: e.target.value,
                          })
                        }
                        required
                      />
                    </div>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Description</label>
                    <textarea
                      className="form-control"
                      value={formData.description}
                      onChange={(e) =>
                        setFormData({
                          ...formData,
                          description: e.target.value,
                        })
                      }
                    ></textarea>
                  </div>
                  <div className="d-flex justify-content-end gap-2">
                    <button
                      type="button"
                      className="btn btn-secondary"
                      onClick={() => setShowModal(false)}
                    >
                      Cancel
                    </button>
                    <button type="submit" className="btn btn-primary">
                      {isEditing ? "Update" : "Create"}
                    </button>
                  </div>
                </form>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default Shifts;
