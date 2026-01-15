import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import apiClient from "../api/apiClient";
import { toast } from "react-toastify";
import { useAuth } from "../context/AuthContext";

const Biometrics = () => {
  const [devices, setDevices] = useState([]);
  const [loading, setLoading] = useState(true);
  const [showRegisterModal, setShowRegisterModal] = useState(false);
  const [showCommandModal, setShowCommandModal] = useState(false);

  // Forms
  const [deviceForm, setDeviceForm] = useState({
    deviceName: "",
    deviceType: "Face",
    location: "",
    branchId: "",
    serialNumber: "",
    ipAddress: "",
    backupIpAddress: "",
    port: "4370",
    username: "admin",
    password: "",
    direction: "BOTH",
    isActive: true,
  });
  const [isEditing, setIsEditing] = useState(false);
  const [editDeviceId, setEditDeviceId] = useState(null);

  const [commandForm, setCommandForm] = useState({
    userId: "",
    action: "sync",
    deviceId: "",
  });

  const { user } = useAuth();

  const fetchDevices = async () => {
    try {
      const res = await apiClient.get("/biometrics/devices");
      if (res.data.success) {
        setDevices(res.data.data);
      }
    } catch (error) {
      console.error(error);
      toast.error("Failed to fetch devices");
    } finally {
      setLoading(false);
    }
  };

  // Device Group Configuration
  const [shifts, setShifts] = useState([]);
  const [branches, setBranches] = useState([]); // New state for branches
  const [showConfigModal, setShowConfigModal] = useState(false);
  const [configForm, setConfigForm] = useState({
    deviceId: "",
    shiftId: "",
    groupId: "",
  });

  const fetchShifts = async () => {
    try {
      const res = await apiClient.get("/shifts");
      if (res.data.success) {
        setShifts(res.data.data);
      }
    } catch (error) {
      console.error("Failed to fetch shifts");
    }
  };

  const fetchBranches = async () => {
    try {
      const res = await apiClient.get("/branches");
      if (res.data.success) {
        setBranches(res.data.data);
      }
    } catch (error) {
      console.error("Failed to fetch branches");
    }
  };

  useEffect(() => {
    fetchDevices();
    fetchShifts();
    fetchBranches();
  }, []);

  const handleConfigGroup = async (e) => {
    e.preventDefault();
    try {
      const res = await apiClient.post("/biometrics/device-groups", configForm);
      if (res.data.success) {
        toast.success("Device group mapping configured");
        setShowConfigModal(false);
        setConfigForm({ deviceId: "", shiftId: "", groupId: "" });
      }
    } catch (error) {
      toast.error("Failed to configure mapping");
    }
  };

  const openConfigModal = (device) => {
    setConfigForm({ ...configForm, deviceId: device.id });
    setShowConfigModal(true);
  };

  const handleRegister = async (e) => {
    e.preventDefault();
    try {
      let res;
      if (isEditing) {
        res = await apiClient.put(
          `/biometrics/devices/${editDeviceId}`,
          deviceForm
        );
      } else {
        res = await apiClient.post("/biometrics/devices", deviceForm);
      }

      if (res.data.success) {
        toast.success(
          isEditing
            ? "Device updated successfully"
            : "Device registered successfully"
        );
        setShowRegisterModal(false);
        setIsEditing(false);
        setEditDeviceId(null);
        setDeviceForm({
          deviceName: "",
          deviceType: "Face",
          location: "",
          branchId: "",
          serialNumber: "",
          ipAddress: "",
          backupIpAddress: "",
          port: "4370",
          username: "admin",
          password: "",
          direction: "BOTH",
          isActive: true,
        });
        fetchDevices();
      }
    } catch (error) {
      console.error(error);
      toast.error(
        error.response?.data?.message ||
          (isEditing ? "Failed to update device" : "Failed to register device")
      );
    }
  };

  const openEditModal = (device) => {
    setIsEditing(true);
    setEditDeviceId(device.id);
    setDeviceForm({
      deviceName: device.deviceName,
      deviceType: device.deviceType,
      location: device.location || "",
      branchId: device.branchId,
      serialNumber: device.serialNumber || "",
      ipAddress: device.ipAddress || "",
      backupIpAddress: device.backupIpAddress || "",
      port: device.port || "4370",
      username: device.username || "admin",
      password: device.password || "",
      direction: device.direction || "BOTH",
      isActive: device.isActive,
    });
    setShowRegisterModal(true);
  };

  const handleCommand = async (e) => {
    e.preventDefault();
    try {
      const { userId, action, deviceId } = commandForm;
      const res = await apiClient.post(`/biometrics/users/${userId}/command`, {
        action,
        deviceId: deviceId || undefined,
      });
      if (res.data.success) {
        toast.success(res.data.message || "Command executed");
        setShowCommandModal(false);
        setCommandForm({
          userId: "",
          action: "sync",
          deviceId: "",
        });
      }
    } catch (error) {
      console.error(error);
      toast.error(error.response?.data?.message || "Command failed");
    }
  };

  // Render
  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Biometric Devices</h6>
        <div className="d-flex gap-2">
          <button
            className="btn btn-warning-main radius-8 px-20 py-11 d-flex align-items-center gap-2"
            onClick={() => setShowCommandModal(true)}
          >
            <Icon icon="solar:user-id-bold" className="text-xl" />
            User Operations
          </button>
          <button
            className="btn btn-primary-600 radius-8 px-20 py-11 d-flex align-items-center gap-2"
            onClick={() => {
              setIsEditing(false);
              setDeviceForm({
                deviceName: "",
                deviceType: "Face",
                location: "",
                branchId: "",
                serialNumber: "",
                ipAddress: "",
                backupIpAddress: "",
                port: "4370",
                username: "admin",
                password: "",
                direction: "BOTH",
                isActive: true,
              });
              setShowRegisterModal(true);
            }}
          >
            <Icon icon="solar:add-circle-bold" className="text-xl" />
            Register Device
          </button>
        </div>
      </div>

      <div className="card basic-data-table">
        <div className="card-header">
          <h5 className="card-title mb-0">Connected Devices</h5>
        </div>
        <div className="card-body">
          <div className="table-responsive">
            <table className="table bordered-table mb-0">
              <thead>
                <tr>
                  <th scope="col">Name</th>
                  <th scope="col">Type</th>
                  <th scope="col">Location</th>
                  <th scope="col">Status</th>
                  <th scope="col">Direction</th>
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
                ) : devices.length === 0 ? (
                  <tr>
                    <td colSpan="5" className="text-center">
                      No devices found
                    </td>
                  </tr>
                ) : (
                  devices.map((dev) => (
                    <tr key={dev.id}>
                      <td>
                        <h6 className="text-md mb-0 fw-medium text-secondary-light">
                          {dev.deviceName}
                        </h6>
                      </td>
                      <td>{dev.deviceType}</td>
                      <td>{dev.location}</td>
                      <td>
                        <span
                          className={`badge ${
                            dev.isActive
                              ? "bg-success-focus text-success-main"
                              : "bg-danger-focus text-danger-main"
                          } px-24 py-4 rounded-pill fw-medium text-sm`}
                        >
                          {dev.isActive ? "Active" : "Inactive"}
                        </span>
                      </td>
                      <td>
                        <span className="badge bg-info-focus text-info-main px-24 py-4 rounded-pill fw-medium text-sm">
                          {dev.direction}
                        </span>
                      </td>
                      <td>
                        <div className="d-flex align-items-center gap-2">
                          <button
                            className="btn btn-sm btn-outline-primary d-flex align-items-center gap-1"
                            onClick={() => openEditModal(dev)}
                          >
                            <Icon icon="solar:pen-new-square-linear" />
                            Edit
                          </button>
                          <button
                            className="btn btn-sm btn-outline-secondary d-flex align-items-center gap-1"
                            onClick={() => openConfigModal(dev)}
                          >
                            <Icon icon="solar:settings-linear" />
                            Config Groups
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

      {/* Register Modal */}
      {showRegisterModal && (
        <div
          className="modal fade show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
          tabIndex="-1"
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">
                  {isEditing ? "Update Device" : "Register Device"}
                </h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => setShowRegisterModal(false)}
                ></button>
              </div>
              <div className="modal-body">
                <form onSubmit={handleRegister}>
                  <div className="mb-3">
                    <label className="form-label">Branch</label>
                    <select
                      className="form-select"
                      value={deviceForm.branchId}
                      onChange={(e) =>
                        setDeviceForm({
                          ...deviceForm,
                          branchId: e.target.value,
                        })
                      }
                      required
                    >
                      <option value="">Select Branch</option>
                      {branches.map((branch) => (
                        <option key={branch.id} value={branch.id}>
                          {branch.name}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Device Name</label>
                    <input
                      type="text"
                      className="form-control"
                      value={deviceForm.deviceName}
                      onChange={(e) =>
                        setDeviceForm({
                          ...deviceForm,
                          deviceName: e.target.value,
                        })
                      }
                      required
                    />
                  </div>
                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Type</label>
                      <select
                        className="form-select"
                        value={deviceForm.deviceType}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            deviceType: e.target.value,
                          })
                        }
                      >
                        <option value="Face">Face (AiFace)</option>
                        <option value="Fingerprint">Fingerprint</option>
                      </select>
                    </div>
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Status</label>
                      <select
                        className="form-select"
                        value={deviceForm.isActive}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            isActive: e.target.value === "true",
                          })
                        }
                      >
                        <option value={true}>Active</option>
                        <option value={false}>Inactive</option>
                      </select>
                    </div>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Location</label>
                    <input
                      type="text"
                      className="form-control"
                      value={deviceForm.location}
                      onChange={(e) =>
                        setDeviceForm({
                          ...deviceForm,
                          location: e.target.value,
                        })
                      }
                    />
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Serial Number</label>
                    <input
                      type="text"
                      className="form-control"
                      value={deviceForm.serialNumber}
                      onChange={(e) =>
                        setDeviceForm({
                          ...deviceForm,
                          serialNumber: e.target.value,
                        })
                      }
                      placeholder="e.g. A6F2C..."
                    />
                  </div>
                  <div className="row">
                    <div className="col-md-8 mb-3">
                      <label className="form-label">IP Address</label>
                      <input
                        type="text"
                        className="form-control"
                        value={deviceForm.ipAddress}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            ipAddress: e.target.value,
                          })
                        }
                        placeholder="192.168.1.201"
                      />
                    </div>
                    <div className="col-md-4 mb-3">
                      <label className="form-label">Backup IP (Optional)</label>
                      <input
                        type="text"
                        className="form-control"
                        value={deviceForm.backupIpAddress}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            backupIpAddress: e.target.value,
                          })
                        }
                        placeholder="192.168.1.202"
                      />
                    </div>
                  </div>
                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Direction</label>
                      <select
                        className="form-select"
                        value={deviceForm.direction}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            direction: e.target.value,
                          })
                        }
                      >
                        <option value="IN">IN</option>
                        <option value="OUT">OUT</option>
                        <option value="BOTH">BOTH</option>
                      </select>
                    </div>
                    <div className="col-md-4 mb-3">
                      <label className="form-label">Port</label>
                      <input
                        type="number"
                        className="form-control"
                        value={deviceForm.port}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            port: e.target.value,
                          })
                        }
                        placeholder="4370"
                      />
                    </div>
                  </div>
                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Device Username</label>
                      <input
                        type="text"
                        className="form-control"
                        value={deviceForm.username}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            username: e.target.value,
                          })
                        }
                      />
                    </div>
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Device Password</label>
                      <input
                        type="text"
                        className="form-control"
                        value={deviceForm.password}
                        onChange={(e) =>
                          setDeviceForm({
                            ...deviceForm,
                            password: e.target.value,
                          })
                        }
                      />
                    </div>
                  </div>
                  <div className="d-flex justify-content-end gap-2">
                    <button
                      type="button"
                      className="btn btn-secondary"
                      onClick={() => setShowRegisterModal(false)}
                    >
                      Cancel
                    </button>
                    <button type="submit" className="btn btn-primary">
                      {isEditing ? "Save Changes" : "Register"}
                    </button>
                  </div>
                </form>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Command Modal */}
      {showCommandModal && (
        <div
          className="modal fade show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
          tabIndex="-1"
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">User Operations</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => setShowCommandModal(false)}
                ></button>
              </div>
              <div className="modal-body">
                <form onSubmit={handleCommand}>
                  <div className="mb-3">
                    <label className="form-label">User ID (Database ID)</label>
                    <input
                      type="number"
                      className="form-control"
                      placeholder="e.g. 15"
                      value={commandForm.userId}
                      onChange={(e) =>
                        setCommandForm({
                          ...commandForm,
                          userId: e.target.value,
                        })
                      }
                      required
                    />
                    <small className="text-muted">
                      Enter the system User ID
                    </small>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Action</label>
                    <select
                      className="form-select"
                      value={commandForm.action}
                      onChange={(e) =>
                        setCommandForm({
                          ...commandForm,
                          action: e.target.value,
                        })
                      }
                    >
                      <option value="sync">
                        Sync User Details (Update/Add)
                      </option>
                      <option value="block">Block Access</option>
                      <option value="unblock">Unblock Access</option>
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">
                      Target Device (Optional)
                    </label>
                    <select
                      className="form-select"
                      value={commandForm.deviceId}
                      onChange={(e) =>
                        setCommandForm({
                          ...commandForm,
                          deviceId: e.target.value,
                        })
                      }
                    >
                      <option value="">All Branch Devices</option>
                      {devices.map((d) => (
                        <option key={d.id} value={d.id}>
                          {d.deviceName}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div className="d-flex justify-content-end gap-2">
                    <button
                      type="button"
                      className="btn btn-secondary"
                      onClick={() => setShowCommandModal(false)}
                    >
                      Cancel
                    </button>
                    <button type="submit" className="btn btn-primary">
                      Execute
                    </button>
                  </div>
                </form>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Config Group Modal */}
      {showConfigModal && (
        <div
          className="modal fade show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
          tabIndex="-1"
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Configure Device Groups</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => setShowConfigModal(false)}
                ></button>
              </div>
              <div className="modal-body">
                <p className="text-muted text-sm mb-3">
                  Map a System Shift to a specific Group ID on this physical
                  device.
                </p>
                <form onSubmit={handleConfigGroup}>
                  <div className="mb-3">
                    <label className="form-label">System Shift</label>
                    <select
                      className="form-select"
                      value={configForm.shiftId}
                      onChange={(e) =>
                        setConfigForm({
                          ...configForm,
                          shiftId: e.target.value,
                        })
                      }
                      required
                    >
                      <option value="">Select Shift</option>
                      {shifts.map((s) => (
                        <option key={s.id} value={s.id}>
                          {s.name} ({s.start_time} - {s.end_time})
                        </option>
                      ))}
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Device Group ID</label>
                    <input
                      type="number"
                      className="form-control"
                      placeholder="e.g. 1, 2, 7"
                      value={configForm.groupId}
                      onChange={(e) =>
                        setConfigForm({
                          ...configForm,
                          groupId: e.target.value,
                        })
                      }
                      required
                    />
                    <small className="text-muted">
                      The Group ID configured on the machine for this time slot.
                    </small>
                  </div>
                  <div className="d-flex justify-content-end gap-2">
                    <button
                      type="button"
                      className="btn btn-secondary"
                      onClick={() => setShowConfigModal(false)}
                    >
                      Cancel
                    </button>
                    <button type="submit" className="btn btn-primary">
                      Save Mapping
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

export default Biometrics;
