import { Icon } from "@iconify/react/dist/iconify.js";
import { Link } from "react-router-dom";
import { useState, useEffect } from "react";
import apiClient from "../../api/apiClient";

const InvoiceListLayer = () => {
  const [invoices, setInvoices] = useState([]);
  const [loading, setLoading] = useState(true);
  const [stats, setStats] = useState({ today: 0, week: 0, month: 0, total: 0 });
  const [page, setPage] = useState(1);
  const [totalPages, setTotalPages] = useState(1);
  const [limit, setLimit] = useState(10);
  const [search, setSearch] = useState("");
  const [statusFilter, setStatusFilter] = useState("");

  // Simple local debounce
  const [debouncedSearch, setDebouncedSearch] = useState("");

  useEffect(() => {
    const handler = setTimeout(() => {
      setDebouncedSearch(search);
    }, 500);
    return () => clearTimeout(handler);
  }, [search]);

  useEffect(() => {
    fetchStats();
  }, []);

  useEffect(() => {
    fetchInvoices();
  }, [page, limit, statusFilter, debouncedSearch]);

  const fetchStats = async () => {
    try {
      const response = await apiClient.get("/payments/stats");
      if (response.data.success) {
        setStats(response.data.data);
      }
    } catch (error) {
      console.error("Failed to fetch invoice stats", error);
    }
  };

  const fetchInvoices = async () => {
    try {
      setLoading(true);
      const params = {
        page,
        limit,
        search: debouncedSearch,
        status: statusFilter === "Select Status" ? "" : statusFilter,
      };

      const response = await apiClient.get("/invoices", { params });

      if (response.data.success) {
        setInvoices(response.data.data);
        setTotalPages(response.data.pagination.totalPages);
      }
    } catch (error) {
      console.error("Failed to fetch invoices", error);
    } finally {
      setLoading(false);
    }
  };

  const handleSearchChange = (e) => {
    setSearch(e.target.value);
    setPage(1); // Reset to page 1 on search
  };

  const handleStatusChange = (e) => {
    setStatusFilter(e.target.value);
    setPage(1);
  };

  const handleLimitChange = (e) => {
    setLimit(parseInt(e.target.value));
    setPage(1);
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: "INR",
    }).format(amount);
  };

  const formatDate = (dateStr) => {
    return new Date(dateStr).toLocaleDateString("en-GB", {
      day: "2-digit",
      month: "short",
      year: "numeric",
    });
  };

  return (
    <>
      {/* Stats Widgets */}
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
        {/* Total Earnings Widget - Optional, user asked for Day, Week, Month. Adding Total for completeness if space allows, or skip. User said "etc". */}
      </div>

      <div className="card">
        <div className="card-header d-flex flex-wrap align-items-center justify-content-between gap-3">
          <div className="d-flex flex-wrap align-items-center gap-3">
            <div className="d-flex align-items-center gap-2">
              <span>Show</span>
              <select
                className="form-select form-select-sm w-auto"
                value={limit}
                onChange={handleLimitChange}
              >
                <option value="10">10</option>
                <option value="15">15</option>
                <option value="20">20</option>
                <option value="50">50</option>
              </select>
            </div>
            <div className="icon-field">
              <input
                type="text"
                className="form-control form-control-sm w-auto"
                placeholder="Search Invoice, Name..."
                value={search}
                onChange={handleSearchChange}
              />
              <span className="icon">
                <Icon icon="ion:search-outline" />
              </span>
            </div>
          </div>
          <div className="d-flex flex-wrap align-items-center gap-3">
            <select
              className="form-select form-select-sm w-auto"
              value={statusFilter}
              onChange={handleStatusChange}
            >
              <option value="">All Status</option>
              <option value="Paid">Paid</option>
              <option value="Unpaid">Unpaid</option>
              <option value="Pending">Pending</option>
            </select>
            <Link to="/invoice-add" className="btn btn-sm btn-primary-600">
              <i className="ri-add-line" /> Create Invoice
            </Link>
          </div>
        </div>
        <div className="card-body">
          <div className="table-responsive">
            <table className="table bordered-table mb-0">
              <thead>
                <tr>
                  <th scope="col">Invoice</th>
                  <th scope="col">Name</th>
                  <th scope="col">Issued Date</th>
                  <th scope="col">Amount</th>
                  <th scope="col">Paid</th>
                  <th scope="col">Status</th>
                  <th scope="col">Action</th>
                </tr>
              </thead>
              <tbody>
                {loading ? (
                  <tr>
                    <td colSpan="7" className="text-center py-4">
                      <div
                        className="spinner-border text-primary"
                        role="status"
                      >
                        <span className="visually-hidden">Loading...</span>
                      </div>
                    </td>
                  </tr>
                ) : invoices.length === 0 ? (
                  <tr>
                    <td colSpan="7" className="text-center py-4">
                      No invoices found
                    </td>
                  </tr>
                ) : (
                  invoices.map((inv) => (
                    <tr key={inv.id}>
                      <td>
                        <Link
                          to={`/invoice-preview/${inv.id}`}
                          className="text-primary-600"
                        >
                          {inv.invoiceNumber}
                        </Link>
                      </td>
                      <td>
                        <div className="d-flex align-items-center">
                          <h6 className="text-md mb-0 fw-medium flex-grow-1">
                            {inv.memberName}
                          </h6>
                        </div>
                        <span className="text-xs text-secondary-light">
                          {inv.email}
                        </span>
                      </td>
                      <td>{formatDate(inv.generatedAt)}</td>
                      <td>{formatCurrency(inv.totalAmount)}</td>
                      <td>{formatCurrency(inv.paidAmount)}</td>
                      <td>
                        <span
                          className={`px-24 py-4 rounded-pill fw-medium text-sm ${
                            inv.status === "Paid"
                              ? "bg-success-focus text-success-main"
                              : inv.status === "Unpaid"
                              ? "bg-danger-focus text-danger-main"
                              : "bg-warning-focus text-warning-main"
                          }`}
                        >
                          {inv.status}
                        </span>
                      </td>
                      <td>
                        <Link
                          to={`/invoice-preview/${inv.id}`}
                          className="w-32-px h-32-px me-8 bg-primary-light text-primary-600 rounded-circle d-inline-flex align-items-center justify-content-center"
                          title="View"
                        >
                          <Icon icon="iconamoon:eye-light" />
                        </Link>
                        {inv.status !== "Paid" && (
                          <Link
                            to={`/invoice-edit/${inv.id}`}
                            className="w-32-px h-32-px me-8 bg-success-focus text-success-main rounded-circle d-inline-flex align-items-center justify-content-center"
                            title="Edit"
                          >
                            <Icon icon="lucide:edit" />
                          </Link>
                        )}
                      </td>
                    </tr>
                  ))
                )}
              </tbody>
            </table>
          </div>

          {/* Pagination */}
          {!loading && totalPages > 1 && (
            <div className="d-flex flex-wrap align-items-center justify-content-between gap-2 mt-24">
              <span>
                Showing page {page} of {totalPages}
              </span>
              <ul className="pagination d-flex flex-wrap align-items-center gap-2 justify-content-center">
                <li className={`page-item ${page === 1 ? "disabled" : ""}`}>
                  <button
                    className="page-link text-secondary-light fw-medium radius-4 border-0 px-10 py-10 d-flex align-items-center justify-content-center h-32-px me-8 w-32-px bg-base"
                    onClick={() => setPage((p) => Math.max(1, p - 1))}
                    disabled={page === 1}
                  >
                    <Icon icon="ep:d-arrow-left" className="text-xl" />
                  </button>
                </li>
                {Array.from({ length: totalPages }, (_, i) => i + 1)
                  .filter(
                    (p) =>
                      p === 1 || p === totalPages || Math.abs(page - p) <= 1
                  )
                  .map((p) => {
                    return (
                      <li key={p} className="page-item">
                        <button
                          className={`page-link fw-medium radius-4 border-0 px-10 py-10 d-flex align-items-center justify-content-center h-32-px me-8 w-32-px ${
                            p === page
                              ? "bg-primary-600 text-white"
                              : "bg-primary-50 text-secondary-light"
                          }`}
                          onClick={() => setPage(p)}
                        >
                          {p}
                        </button>
                      </li>
                    );
                  })}
                <li
                  className={`page-item ${
                    page === totalPages ? "disabled" : ""
                  }`}
                >
                  <button
                    className="page-link text-secondary-light fw-medium radius-4 border-0 px-10 py-10 d-flex align-items-center justify-content-center h-32-px me-8 w-32-px bg-base"
                    onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
                    disabled={page === totalPages}
                  >
                    <Icon icon="ep:d-arrow-right" className="text-xl" />
                  </button>
                </li>
              </ul>
            </div>
          )}
        </div>
      </div>
    </>
  );
};

export default InvoiceListLayer;
