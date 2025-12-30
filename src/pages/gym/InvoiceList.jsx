import React, { useState, useEffect } from "react";
import { Link, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import { useAuth } from "../../context/AuthContext";
import apiClient from "../../api/apiClient";
import branchService from "../../api/branchService";

const InvoiceList = () => {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [invoices, setInvoices] = useState([]);
  const [branches, setBranches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  // Pagination
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(0);

  // Filters
  const [statusFilter, setStatusFilter] = useState("");
  const [branchFilter, setBranchFilter] = useState("");
  const [search, setSearch] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");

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

  const fetchBranches = async () => {
    try {
      const response = await branchService.getAll();
      if (response.success) {
        setBranches(response.data);
      }
    } catch (error) {
      console.error("Error fetching branches:", error);
    }
  };

  const fetchInvoices = async () => {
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
      if (response.data.success) {
        setInvoices(response.data.data || []);
        setTotal(response.data.pagination?.total || 0);
        setTotalPages(response.data.pagination?.totalPages || 0);
      }
    } catch (err) {
      console.error("Error fetching invoices:", err);
      setError("Failed to fetch invoices");
    } finally {
      setLoading(false);
    }
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: "INR",
    }).format(amount);
  };

  const formatDate = (date) => {
    return new Date(date).toLocaleDateString("en-IN", {
      day: "2-digit",
      month: "short",
      year: "numeric",
    });
  };

  const getStatusBadge = (status) => {
    const map = {
      Paid: "bg-success-subtle text-success",
      Unpaid: "bg-danger-subtle text-danger",
      Partial: "bg-warning-subtle text-warning",
    };
    return map[status] || "bg-secondary-subtle text-secondary";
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
              <table
                className="table table-bordered"
                id="dataTable"
                width="100%"
                cellSpacing="0"
              >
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
                              invoice.status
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
              <nav aria-label="Page navigation">
                <ul className="pagination mb-0">
                  <li className={`page-item ${page === 1 ? "disabled" : ""}`}>
                    <button
                      className="page-link"
                      onClick={() => setPage((p) => Math.max(1, p - 1))}
                    >
                      <Icon icon="solar:alt-arrow-left-linear" />
                    </button>
                  </li>
                  {[...Array(totalPages)].map((_, i) => (
                    <li
                      key={i + 1}
                      className={`page-item ${page === i + 1 ? "active" : ""}`}
                    >
                      <button
                        className="page-link"
                        onClick={() => setPage(i + 1)}
                      >
                        {i + 1}
                      </button>
                    </li>
                  ))}
                  <li
                    className={`page-item ${
                      page === totalPages ? "disabled" : ""
                    }`}
                  >
                    <button
                      className="page-link"
                      onClick={() =>
                        setPage((p) => Math.min(totalPages, p + 1))
                      }
                    >
                      <Icon icon="solar:alt-arrow-right-linear" />
                    </button>
                  </li>
                </ul>
              </nav>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default InvoiceList;
