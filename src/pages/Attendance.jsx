import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import attendanceService from "../api/attendanceService";
import branchService from "../api/branchService";
import packageService from "../api/packageService";
import { useAuth } from "../context/AuthContext";
import Pagination from "../components/Pagination";

const Attendance = () => {
  const { user, can } = useAuth();
  const [logs, setLogs] = useState([]);
  const [loading, setLoading] = useState(false);
  const [syncing, setSyncing] = useState(false);

  // Data for Filters
  const [branches, setBranches] = useState([]);
  const [packages, setPackages] = useState([]);

  // Analytics Data
  const [analytics, setAnalytics] = useState({
    totalPresent: 0,
    breakdown: [],
  });

  // State
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(1);

  const [filters, setFilters] = useState({
    search: "",
    fromDate: new Date().toISOString().split("T")[0], // Default today
    toDate: new Date().toISOString().split("T")[0], // Default today
    memberType: "",
    branchId: "",
    packageId: "",
  });

  const canAccessAll = can("data.access_all"); // Replaces isSuperAdmin

  useEffect(() => {
    fetchDependencies();
  }, []);

  useEffect(() => {
    fetchLogs();
    fetchAnalytics();
  }, [page, filters, limit]);

  const fetchDependencies = async () => {
    try {
      if (canAccessAll) {
        const res = await branchService.getAll({ limit: 100 });
        if (res.success) setBranches(res.data);
      }
      const pkgRes = await packageService.getAll({ limit: 100, status: true });
      if (pkgRes.success) setPackages(pkgRes.data);
    } catch (e) {
      console.error("Failed to fetch dependencies", e);
    }
  };

  const fetchLogs = async () => {
    setLoading(true);
    try {
      const res = await attendanceService.getLogs({ ...filters, page, limit });
      if (res.success) {
        setLogs(res.data);
        setTotal(res.pagination.total);
        setTotalPages(res.pagination.totalPages);
      }
    } catch (err) {
      toast.error(err.response?.data?.message || "Failed to fetch logs");
    } finally {
      setLoading(false);
    }
  };

  const fetchAnalytics = async () => {
    if (hasRole("member")) return; // Memhers don't need analytics
    try {
      // Analytics currently for "today" (based on fromDate/toDate logic or just today?
      // Plan said "Today, This Week", but simplest is to match the date filter or default to today).
      // For now, let's pass the 'fromDate' as the reference date for "Daily" stats.
      const res = await attendanceService.getAnalytics({
        date: filters.fromDate,
        branchId: filters.branchId,
      });
      if (res.success) {
        setAnalytics(res.data);
      }
    } catch (e) {
      console.error("Analytics error", e);
    }
  };

  const handleSync = async () => {
    setSyncing(true);
    try {
      const res = await attendanceService.sync();
      if (res.success) {
        toast.success("Sync completed successfully");
        fetchLogs();
        fetchAnalytics();
      }
    } catch (err) {
      toast.error(err.response?.data?.message || "Sync failed");
    } finally {
      setSyncing(false);
    }
  };

  const handleFilterChange = (e) => {
    setFilters({ ...filters, [e.target.name]: e.target.value });
    setPage(1);
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Attendance</h6>
        {(canAccessAll || user?.role === "branch_manager") && (
          <button
            onClick={handleSync}
            disabled={syncing}
            className="btn btn-primary d-flex align-items-center gap-2"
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

      {/* Analytics Widgets */}
      {user?.role !== "member" && (
        <div className="row gy-4 mb-24">
          <div className="col-xxl-3 col-sm-6">
            <div className="card p-3 radius-12 h-100 d-flex flex-column justify-content-center align-items-center text-center">
              <span className="mb-1 text-secondary-light">Total Present</span>
              <h4 className="mb-0 text-primary-600">
                {analytics.totalPresent}
              </h4>
              <small className="text-secondary-light">
                on{" "}
                {new Date(filters.fromDate || new Date()).toLocaleDateString(
                  "en-IN"
                )}
              </small>
            </div>
          </div>
          <div className="col-xxl-9 col-sm-6">
            <div className="card p-3 radius-12 h-100">
              <span className="text-secondary-light mb-2 d-block">
                Member Breakdown
              </span>
              <div className="d-flex flex-wrap gap-4">
                {analytics.breakdown.length > 0 ? (
                  analytics.breakdown.map((item, idx) => (
                    <div key={idx} className="d-flex align-items-center gap-2">
                      <span className="badge bg-primary-50 text-primary-600 radius-8 px-10 py-4">
                        {item.type}
                      </span>
                      <span className="fw-semibold fs-5">{item.count}</span>
                    </div>
                  ))
                ) : (
                  <span className="text-sm text-secondary-light">No data</span>
                )}
              </div>
            </div>
          </div>
        </div>
      )}

      {/* Filters */}
      <div className="card mb-24">
        <div className="card-body">
          <div className="row gy-3">
            <div className="col-md-3">
              <label className="form-label">Search</label>
              <input
                type="text"
                name="search"
                className="form-control"
                placeholder="Name, Code, Email..."
                value={filters.search}
                onChange={handleFilterChange}
              />
            </div>
            {canAccessAll && (
              <div className="col-md-3">
                <label className="form-label">Branch</label>
                <select
                  name="branchId"
                  className="form-select"
                  value={filters.branchId}
                  onChange={handleFilterChange}
                >
                  <option value="">All Branches</option>
                  {branches.map((b) => (
                    <option key={b.id} value={b.id}>
                      {b.name}
                    </option>
                  ))}
                </select>
              </div>
            )}
            <div className="col-md-3">
              <label className="form-label">Member Type</label>
              <select
                name="memberType"
                className="form-select"
                value={filters.memberType}
                onChange={handleFilterChange}
              >
                <option value="">All Types</option>
                <option value="student">Student</option>
                <option value="faculty">Faculty</option>
                <option value="staff">Staff</option>
                <option value="member">General Member</option>
              </select>
            </div>
            <div className="col-md-3">
              <label className="form-label">Package</label>
              <select
                name="packageId"
                className="form-select"
                value={filters.packageId}
                onChange={handleFilterChange}
              >
                <option value="">All Packages</option>
                {packages.map((p) => (
                  <option key={p.id} value={p.id}>
                    {p.name}
                  </option>
                ))}
              </select>
            </div>
            <div className="col-md-3">
              <label className="form-label">From Date</label>
              <input
                type="date"
                name="fromDate"
                className="form-control"
                value={filters.fromDate}
                onChange={handleFilterChange}
              />
            </div>
            <div className="col-md-3">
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
        </div>
      </div>

      <div className="card h-100 p-0 radius-12">
        <div className="card-body p-24">
          <div className="table-responsive scroll-sm">
            <table className="table bordered-table sm-table hover-table">
              <thead>
                <tr>
                  <th>Date & Time</th>
                  <th>User</th>
                  <th>Access ID</th>
                  <th>Branch</th>
                  <th>Device</th>
                  <th>Type</th>
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr>
                    <td colSpan="6" className="text-center py-4">
                      <div
                        className="spinner-border text-primary"
                        role="status"
                      >
                        <span className="visually-hidden">Loading...</span>
                      </div>
                    </td>
                  </tr>
                ) : logs.length > 0 ? (
                  logs.map((log) => (
                    <tr key={log.id}>
                      <td>
                        <div className="d-flex flex-column">
                          <span className="fw-medium text-primary-light">
                            {new Date(log.punchTime).toLocaleDateString(
                              "en-IN"
                            )}
                          </span>
                          <span className="text-xs text-secondary-light">
                            {new Date(log.punchTime).toLocaleTimeString(
                              "en-IN",
                              { hour: "2-digit", minute: "2-digit" }
                            )}
                          </span>
                        </div>
                      </td>
                      <td>
                        <div className="d-flex align-items-center gap-2">
                          <span className="fw-medium">
                            {log.firstName} {log.lastName}
                          </span>
                          <span className="badge bg-info-100 text-info-600 radius-4 text-xs">
                            {log.memberType}
                          </span>
                        </div>
                      </td>
                      <td>{log.universityCode}</td>
                      <td>{log.branchName || "N/A"}</td>
                      <td>
                        <div className="d-flex flex-column">
                          <span>{log.deviceName}</span>
                          <small className="text-secondary-light">
                            {log.location}
                          </small>
                        </div>
                      </td>
                      <td>
                        <span
                          className={`badge ${
                            log.punchType === "0" || log.punchType === "CheckIn"
                              ? "bg-success-100 text-success-600"
                              : "bg-neutral-100 text-neutral-600"
                          }`}
                        >
                          {log.punchType === "0"
                            ? "Check In"
                            : log.punchType === "1"
                            ? "Check Out"
                            : log.punchType}
                        </span>
                      </td>
                    </tr>
                  ))
                ) : (
                  <tr>
                    <td colSpan="6" className="text-center py-4">
                      No logs found
                    </td>
                  </tr>
                )}
              </tbody>
            </table>
          </div>

          {total > limit && (
            <div className="d-flex justify-content-between align-items-center mt-3">
              <span className="text-secondary-light">
                Showing {(page - 1) * limit + 1} to{" "}
                {Math.min(page * limit, total)} of {total}
              </span>
              <Pagination
                currentPage={page}
                totalPages={totalPages}
                onPageChange={setPage}
              />
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default Attendance;
