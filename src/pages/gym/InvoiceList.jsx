import React, { useState, useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import { useAuth } from "../../context/AuthContext";
import apiClient from "../../api/apiClient";
import branchService from "../../api/branchService";
import Pagination from "../../components/Pagination";

const InvoiceList = () => {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [invoices, setInvoices] = useState([]);
  const [branches, setBranches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [stats, setStats] = useState({ today: 0, week: 0, month: 0, total: 0 });

  // Pagination
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  // Filters
  /* Initialize statusFilter to empty to show all by default */
  const [statusFilter, setStatusFilter] = useState("");
  const [branchFilter, setBranchFilter] = useState("");
  const [search, setSearch] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [hasStatsAccess, setHasStatsAccess] = useState(true);

  useEffect(() => {
    const timer = setTimeout(() => {
      setDebouncedSearch(search);
      setPage(1); // Reset to page 1 on search
    }, 500);
    return () => clearTimeout(timer);
  }, [search]);

  useEffect(() => {
    fetchInvoices();
  }, [page, limit, statusFilter, branchFilter, debouncedSearch]);

  useEffect(() => {
    if (user?.role === "super_admin") {
      fetchBranches();
    }
  }, [user]);

  useEffect(() => {
    fetchStats();
  }, [user]);

  const fetchStats = async () => {
    try {
      const response = await apiClient.get("/payments/stats", {
        params: { branchId: branchFilter }, // Optional: filter stats by branch if needed, but currently global/home branch based
      });
      if (response.data.success) {
        setStats(response.data.data);
      }
    } catch (error) {
      if (error.response && error.response.status === 403) {
        setHasStatsAccess(false);
        // Suppress 403 error from console as it's expected for some roles
      } else {
        console.error("Failed to fetch invoice stats", error);
      }
    }
  };

  const fetchBranches = async () => {
    // ... existing fetchBranches ...
  };

  const fetchInvoices = async () => {
    console.log("fetchInvoices started");
    try {
      setLoading(true);
      const params = {
        page,
        limit,
        status: statusFilter,
        branchId: branchFilter,
        search: debouncedSearch,
      };

      const response = await apiClient.get("/invoices", { params });
      console.log("fetchInvoices response:", response.status);

      if (response.data.success) {
        setInvoices(response.data.data || []);
        setTotal(response.data.pagination?.total || 0);
        setTotalPages(response.data.pagination?.totalPages || 0);
      }
    } catch (err) {
      console.error("fetchInvoices error:", err);
      if (err.response && err.response.status === 403) {
        setInvoices([]);
        setTotal(0);
      } else {
        console.error("Error fetching invoices:", err);
        setError("Failed to fetch invoices");
      }
    } finally {
      console.log("fetchInvoices finished");
      setLoading(false);
    }
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: "INR",
    }).format(amount);
  };

  const formatDate = (dateString) => {
    if (!dateString) return "N/A";
    return new Date(dateString).toLocaleDateString("en-IN", {
      day: "2-digit",
      month: "short",
      year: "numeric",
    });
  };

  const getStatusBadge = (status) => {
    switch (status) {
      case "Paid":
        return "bg-success-focus text-success-main";
      case "Unpaid":
        return "bg-danger-focus text-danger-main";
      case "Partial":
        return "bg-warning-focus text-warning-main";
      default:
        return "bg-neutral-200 text-neutral-600";
    }
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Invoices</h6>
        <ul className="d-flex align-items-center gap-2">
          <li className="fw-medium">
            <Link
              to="/"
              className="d-flex align-items-center gap-1 hover-text-primary"
            >
              <Icon
                icon="solar:home-smile-angle-outline"
                className="icon text-lg"
              />
              Dashboard
            </Link>
          </li>
          <li>-</li>
          <li className="fw-medium">Invoices</li>
        </ul>
      </div>

      {/* Stats Widgets */}
      {user?.role !== "member" && hasStatsAccess && (
        <div className="row mb-24">
          <div className="col-xxl-3 col-sm-6">
            <div className="card h-100 p-20 radius-12 p-3">
              <div className="d-flex align-items-center gap-3">
                <span className="mb-0 w-48-px h-48-px rounded-circle flex-shrink-0 d-flex justify-content-center align-items-center bg-primary-600 text-white text-2xl">
                  <Icon icon="mingcute:currency-rupee-2-line" />
                </span>
                <div>
                  <span className="mb-1 text-secondary-light text-sm">
                    Today's Earnings
                  </span>
                  <h6 className="mb-0">{formatCurrency(stats.today)}</h6>
                </div>
              </div>
            </div>
          </div>
          <div className="col-xxl-3 col-sm-6">
            <div className="card h-100 p-20 radius-12 p-3">
              <div className="d-flex align-items-center gap-3">
                <span className="mb-0 w-48-px h-48-px rounded-circle flex-shrink-0 d-flex justify-content-center align-items-center bg-success-600 text-white text-2xl">
                  <Icon icon="mingcute:calendar-week-line" />
                </span>
                <div>
                  <span className="mb-1 text-secondary-light text-sm">
                    This Week Earnings
                  </span>
                  <h6 className="mb-0">{formatCurrency(stats.week)}</h6>
                </div>
              </div>
            </div>
          </div>
          <div className="col-xxl-3 col-sm-6">
            <div className="card h-100 p-20 radius-12 p-3">
              <div className="d-flex align-items-center gap-3">
                <span className="mb-0 w-48-px h-48-px rounded-circle flex-shrink-0 d-flex justify-content-center align-items-center bg-warning-600 text-white text-2xl">
                  <Icon icon="mingcute:calendar-month-line" />
                </span>
                <div>
                  <span className="mb-1 text-secondary-light text-sm">
                    This Month Earnings
                  </span>
                  <h6 className="mb-0">{formatCurrency(stats.month)}</h6>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      <div className="card basic-data-table">
        <div className="card-header">
          <div className="row g-3">
            <div className="col-md-3">
              <div className="position-relative">
                <input
                  type="text"
                  className="form-control"
                  placeholder="Search invoice #"
                  value={search}
                  onChange={(e) => setSearch(e.target.value)}
                />
                <Icon
                  icon="solar:magnifer-linear"
                  className="position-absolute top-50 end-0 translate-middle-y me-3 text-secondary"
                />
              </div>
            </div>
            <div className="col-md-3">
              <select
                className="form-select"
                value={statusFilter}
                onChange={(e) => {
                  setStatusFilter(e.target.value);
                  setPage(1);
                }}
              >
                <option value="">All Status</option>
                <option value="Paid">Paid</option>
                <option value="Unpaid">Unpaid</option>
                <option value="Partial">Partial</option>
              </select>
            </div>
            {user?.role === "super_admin" && (
              <div className="col-md-3">
                <select
                  className="form-select"
                  value={branchFilter}
                  onChange={(e) => {
                    setBranchFilter(e.target.value);
                    setPage(1);
                  }}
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
          </div>
        </div>

        <div className="card-body">
          {loading ? (
            <div className="d-flex justify-content-center py-5">
              <div className="spinner-border text-primary" role="status">
                <span className="visually-hidden">Loading...</span>
              </div>
            </div>
          ) : (
            <div className="table-responsive">
              <table className="table bordered-table mb-0">
                <thead>
                  <tr>
                    <th>Invoice #</th>
                    <th>Member</th>
                    {user?.role === "super_admin" && <th>Branch</th>}
                    <th>Date</th>
                    <th>Amount</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {invoices.length > 0 ? (
                    invoices.map((invoice) => (
                      <tr key={invoice.id}>
                        <td>
                          <Link
                            to={`/invoices/${invoice.id}`}
                            className="text-primary fw-medium"
                          >
                            {invoice.invoiceNumber}
                          </Link>
                        </td>
                        <td>
                          <div className="d-flex flex-column">
                            <span className="fw-medium text-secondary-light">
                              {invoice.memberName}
                            </span>
                            <span className="text-xs text-secondary-light">
                              {invoice.email}
                            </span>
                          </div>
                        </td>
                        {user?.role === "super_admin" && (
                          <td>{invoice.branchName}</td>
                        )}
                        <td>{formatDate(invoice.generatedAt)}</td>
                        <td>
                          <div className="d-flex flex-column">
                            <span className="fw-medium">
                              {formatCurrency(invoice.totalAmount)}
                            </span>
                            {invoice.dueAmount > 0 && (
                              <span className="text-xs text-danger">
                                Due: {formatCurrency(invoice.dueAmount)}
                              </span>
                            )}
                          </div>
                        </td>
                        <td>
                          <span
                            className={`badge px-2 py-1 ${getStatusBadge(
                              invoice.status,
                            )}`}
                          >
                            {invoice.status}
                          </span>
                        </td>
                        <td>
                          <button
                            className="w-32-px h-32-px bg-primary-light text-primary-600 rounded-circle d-inline-flex align-items-center justify-content-center"
                            onClick={() => navigate(`/invoices/${invoice.id}`)}
                            title="View Invoice"
                          >
                            <Icon icon="solar:document-text-outline" />
                          </button>
                        </td>
                      </tr>
                    ))
                  ) : (
                    <tr>
                      <td
                        colSpan={user?.role === "super_admin" ? 7 : 6}
                        className="text-center py-4"
                      >
                        No invoices found
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          )}

          {/* Pagination */}
          {totalPages > 1 && (
            <div className="d-flex align-items-center justify-content-between mt-3">
              <div className="text-secondary">
                Showing {(page - 1) * limit + 1} to{" "}
                {Math.min(page * limit, total)} of {total} entries
              </div>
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

export default InvoiceList;
