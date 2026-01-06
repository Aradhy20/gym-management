import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import attendanceService from "../api/attendanceService";
import { useAuth } from "../context/AuthContext";

const Attendance = () => {
  const { user } = useAuth();
  const [logs, setLogs] = useState([]);
  const [loading, setLoading] = useState(false);
  const [syncing, setSyncing] = useState(false);
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [filters, setFilters] = useState({
    userId: "",
    fromDate: "",
    toDate: "",
  });

  useEffect(() => {
    fetchLogs();
  }, [page, filters]);

  const fetchLogs = async () => {
    setLoading(true);
    try {
      const res = await attendanceService.getLogs({ ...filters, page });
      if (res.success) {
        setLogs(res.data);
        setTotalPages(res.pagination.totalPages);
      }
    } catch (err) {
      toast.error(err);
    } finally {
      setLoading(false);
    }
  };

  const handleSync = async () => {
    setSyncing(true);
    try {
      const res = await attendanceService.sync();
      if (res.success) {
        toast.success("Sync completed successfully");
        fetchLogs(); // Refresh logs
      }
    } catch (err) {
      toast.error(err);
    } finally {
      setSyncing(false);
    }
  };

  const handleFilterChange = (e) => {
    setFilters({ ...filters, [e.target.name]: e.target.value });
    setPage(1); // Reset to page 1
  };

  return (
    <div className="card h-100 p-0 radius-12">
      <div className="card-header border-bottom bg-base py-16 px-24 d-flex align-items-center justify-content-between">
        <h6 className="text-lg fw-semibold mb-0">Attendance Logs</h6>
        <div className="d-flex align-items-center gap-2">
          {(user.role === "super_admin" || user.role === "branch_manager") && (
            <button
              onClick={handleSync}
              disabled={syncing}
              className="btn btn-primary-600 d-flex align-items-center gap-2"
            >
              <Icon
                icon={
                  syncing
                    ? "line-md:loading-twotone-loop"
                    : "solar:refresh-linear"
                }
                className="text-xl"
              />
              {syncing ? "Syncing..." : "Sync Now"}
            </button>
          )}
        </div>
      </div>

      <div className="card-body p-24">
        {/* Filters */}
        <div className="row gy-3 mb-24">
          <div className="col-lg-3">
            <label className="form-label">From Date</label>
            <input
              type="date"
              name="fromDate"
              className="form-control"
              value={filters.fromDate}
              onChange={handleFilterChange}
            />
          </div>
          <div className="col-lg-3">
            <label className="form-label">To Date</label>
            <input
              type="date"
              name="toDate"
              className="form-control"
              value={filters.toDate}
              onChange={handleFilterChange}
            />
          </div>
        </div>

        {/* Table */}
        <div className="table-responsive scroll-sm">
          <table className="table bordered-table sm-table hover-table">
            <thead>
              <tr>
                <th>Date & Time</th>
                <th>User</th>
                <th>Access ID</th>
                <th>Device</th>
                <th>Type</th>
              </tr>
            </thead>
            <tbody>
              {loading ? (
                <tr>
                  <td colSpan="5" className="text-center py-4">
                    Loading...
                  </td>
                </tr>
              ) : logs.length > 0 ? (
                logs.map((log) => (
                  <tr key={log.id}>
                    <td>
                      <div className="d-flex flex-column">
                        <span className="fw-medium text-primary-light">
                          {new Date(log.punch_time).toLocaleDateString("en-IN")}
                        </span>
                        <span className="text-xs text-secondary-light">
                          {new Date(log.punch_time).toLocaleTimeString("en-IN")}
                        </span>
                      </div>
                    </td>
                    <td>
                      <div className="d-flex align-items-center gap-2">
                        <span className="fw-medium">
                          {log.first_name} {log.last_name}
                        </span>
                        <span className="badge bg-info-100 text-info-600 radius-4 text-xs">
                          {log.member_type}
                        </span>
                      </div>
                    </td>
                    <td>{log.university_code}</td>
                    <td>
                      <div className="d-flex flex-column">
                        <span>{log.device_name}</span>
                        <small className="text-secondary-light">
                          {log.location}
                        </small>
                      </div>
                    </td>
                    <td>
                      <span
                        className={`badge ${
                          log.punch_type === "0" || log.punch_type === "CheckIn"
                            ? "bg-success-100 text-success-600"
                            : "bg-neutral-100 text-neutral-600"
                        }`}
                      >
                        {log.punch_type === "0"
                          ? "Check In"
                          : log.punch_type === "1"
                          ? "Check Out"
                          : log.punch_type}
                      </span>
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="5" className="text-center py-4">
                    No logs found
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>

        {/* Pagination */}
        {totalPages > 1 && (
          <div className="d-flex align-items-center justify-content-between mt-4">
            <button
              className="btn btn-sm btn-outline-primary"
              disabled={page === 1}
              onClick={() => setPage((p) => p - 1)}
            >
              Previous
            </button>
            <span className="fw-medium">
              Page {page} of {totalPages}
            </span>
            <button
              className="btn btn-sm btn-outline-primary"
              disabled={page === totalPages}
              onClick={() => setPage((p) => p + 1)}
            >
              Next
            </button>
          </div>
        )}
      </div>
    </div>
  );
};

export default Attendance;
