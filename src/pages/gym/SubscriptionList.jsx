import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { useAuth } from "../../context/AuthContext";
import { useNavigate } from "react-router-dom";
import subscriptionService from "../../api/subscriptionService";
import packageService from "../../api/packageService";
import memberService from "../../api/memberService";
import branchService from "../../api/branchService";

const SubscriptionList = () => {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [subscriptions, setSubscriptions] = useState([]);
  const [members, setMembers] = useState([]);
  const [packages, setPackages] = useState([]);
  const [branches, setBranches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState("");

  // Pagination
  const [page, setPage] = useState(1);
  const [limit, setLimit] = useState(10);
  const [total, setTotal] = useState(0);
  const [totalPages, setTotalPages] = useState(0);
  const [hasNextPage, setHasNextPage] = useState(false);
  const [hasPreviousPage, setHasPreviousPage] = useState(false);

  // Filters
  const [statusFilter, setStatusFilter] = useState("");
  const [packageFilter, setPackageFilter] = useState("");
  const [branchFilter, setBranchFilter] = useState("");
  const [sortBy, setSortBy] = useState("newest");

  // Modals
  const [showAssignModal, setShowAssignModal] = useState(false);
  const [showRenewModal, setShowRenewModal] = useState(false);
  const [showFreezeModal, setShowFreezeModal] = useState(false);
  const [showCancelModal, setShowCancelModal] = useState(false);
  const [selectedSubscription, setSelectedSubscription] = useState(null);

  // Form data
  const [assignForm, setAssignForm] = useState({
    memberId: "",
    packageId: "",
    startDate: new Date().toISOString().split("T")[0],
    paymentMethod: "cash",
    discountAmount: 0,
    transactionRef: "",
  });

  const [renewForm, setRenewForm] = useState({
    paymentMethod: "cash",
    discountAmount: 0,
  });

  const [freezeForm, setFreezeForm] = useState({
    reason: "",
  });

  const [cancelForm, setCancelForm] = useState({
    reason: "",
  });

  useEffect(() => {
    fetchSubscriptions();
  }, [page, limit, statusFilter, packageFilter, branchFilter, sortBy]);

  useEffect(() => {
    // Fetch packages and branches on mount
    fetchPackages();
    if (user?.role === "super_admin") {
      fetchBranches();
    }
  }, [user]);

  useEffect(() => {
    if (showAssignModal) {
      fetchMembers();
      if (packages.length === 0) {
        fetchPackages();
      }
    }
  }, [showAssignModal]);

  const fetchSubscriptions = async (showError = true) => {
    try {
      setLoading(true);
      const params = {
        page,
        limit,
        status: statusFilter,
        packageId: packageFilter,
        branchId: branchFilter,
        sortBy,
      };
      const response = await subscriptionService.getAll(params);
      if (response.success) {
        setSubscriptions(response.data || []);
        setTotal(response.pagination?.total || 0);
        setTotalPages(response.pagination?.totalPages || 0);
        setHasNextPage(response.pagination?.hasNextPage || false);
        setHasPreviousPage(response.pagination?.hasPreviousPage || false);
      }
    } catch (err) {
      if (showError) {
        setError(
          err.response?.data?.message || "Failed to fetch subscriptions"
        );
      } else {
        console.error("Failed to fetch subscriptions:", err);
      }
    } finally {
      setLoading(false);
    }
  };

  const fetchMembers = async () => {
    try {
      const response = await memberService.getAll({ limit: 100 });
      if (response.success) {
        setMembers(response.data || []);
      }
    } catch (err) {
      console.error("Failed to fetch members:", err);
    }
  };

  const fetchPackages = async () => {
    try {
      const response = await packageService.getAll({ limit: 100 });
      if (response.success) {
        setPackages(response.data || []);
      }
    } catch (err) {
      console.error("Failed to fetch packages:", err);
    }
  };

  const fetchBranches = async () => {
    try {
      const response = await branchService.getAll({ limit: 100 });
      if (response.success) {
        setBranches(response.data || []);
      }
    } catch (err) {
      console.error("Failed to fetch branches:", err);
    }
  };

  const handleAssign = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await subscriptionService.assign(assignForm);
      if (response.success) {
        setSuccess("Subscription assigned successfully");
        setShowAssignModal(false);
        resetAssignForm();
        fetchSubscriptions();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to assign subscription");
    }
  };

  const handleRenew = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await subscriptionService.renew(
        selectedSubscription.id,
        renewForm
      );
      if (response.success) {
        setSuccess("Subscription renewed successfully");
        setShowRenewModal(false);
        resetRenewForm();
        fetchSubscriptions();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to renew subscription");
    }
  };

  const handleFreeze = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await subscriptionService.freeze(
        selectedSubscription.id,
        freezeForm.reason
      );
      if (response.success) {
        setSuccess("Subscription frozen successfully");
        setShowFreezeModal(false);
        resetFreezeForm();
        setTimeout(() => setSuccess(""), 3000);

        // Refresh list silently - don't show error if list fetch fails
        fetchSubscriptions(false);
      } else {
        setError(response.message || "Failed to freeze subscription");
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to freeze subscription");
    }
  };

  const handleUnfreeze = async (sub) => {
    try {
      setError("");
      const response = await subscriptionService.unfreeze(sub.id);
      if (response.success) {
        setSuccess("Subscription unfrozen successfully");
        fetchSubscriptions();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(
        err.response?.data?.message || "Failed to unfreeze subscription"
      );
    }
  };

  const handleCancel = async (e) => {
    e.preventDefault();
    try {
      setError("");
      const response = await subscriptionService.cancel(
        selectedSubscription.id,
        cancelForm.reason
      );
      if (response.success) {
        setSuccess("Subscription cancelled successfully");
        setShowCancelModal(false);
        resetCancelForm();
        fetchSubscriptions();
        setTimeout(() => setSuccess(""), 3000);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to cancel subscription");
    }
  };

  const openRenewModal = (sub) => {
    setSelectedSubscription(sub);
    setShowRenewModal(true);
  };

  const openFreezeModal = (sub) => {
    setSelectedSubscription(sub);
    setShowFreezeModal(true);
  };

  const openCancelModal = (sub) => {
    setSelectedSubscription(sub);
    setShowCancelModal(true);
  };

  const resetAssignForm = () => {
    setAssignForm({
      memberId: "",
      packageId: "",
      startDate: new Date().toISOString().split("T")[0],
      paymentMethod: "cash",
      discountAmount: 0,
      transactionRef: "",
    });
  };

  const resetRenewForm = () => {
    setRenewForm({
      paymentMethod: "cash",
      discountAmount: 0,
    });
  };

  const resetFreezeForm = () => {
    setFreezeForm({ reason: "" });
  };

  const resetCancelForm = () => {
    setCancelForm({ reason: "" });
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

  const getDaysLeft = (endDate) => {
    const end = new Date(endDate);
    const now = new Date();
    const diff = Math.ceil((end - now) / (1000 * 60 * 60 * 24));
    return diff;
  };

  const getStatusBadge = (status, endDate) => {
    const daysLeft = getDaysLeft(endDate);

    if (status === "active" && daysLeft <= 7 && daysLeft >= 0) {
      return (
        <span className="badge bg-warning-100 text-warning-600">
          Expiring Soon
        </span>
      );
    }

    switch (status) {
      case "active":
        return (
          <span className="badge bg-success-100 text-success-600">Active</span>
        );
      case "expired":
        return (
          <span className="badge bg-danger-100 text-danger-600">Expired</span>
        );
      case "frozen":
        return <span className="badge bg-info-100 text-info-600">Frozen</span>;
      case "cancelled":
        return (
          <span className="badge bg-secondary-100 text-secondary-600">
            Cancelled
          </span>
        );
      default:
        return (
          <span className="badge bg-neutral-100 text-neutral-600">
            {status}
          </span>
        );
    }
  };

  return (
    <div className="dashboard-main-body">
      {/* Header */}
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Subscriptions</h6>
        <button
          className="btn btn-primary d-flex align-items-center gap-2"
          onClick={() => setShowAssignModal(true)}
        >
          <Icon icon="solar:add-circle-bold" />
          Assign Subscription
        </button>
      </div>

      {/* Alerts */}
      {error && (
        <div className="alert alert-danger mb-24" role="alert">
          {error}
        </div>
      )}
      {success && (
        <div className="alert alert-success mb-24" role="alert">
          {success}
        </div>
      )}

      {/* Filters */}
      <div className="card mb-24">
        <div className="card-body">
          <div className="row g-3">
            {/* Sort Dropdown */}
            <div className="col-md-3">
              <label className="form-label">Sort By</label>
              <select
                className="form-select"
                value={sortBy}
                onChange={(e) => {
                  setSortBy(e.target.value);
                  setPage(1); // Reset to first page when changing sort
                }}
              >
                <option value="newest">Newest First</option>
                <option value="oldest">Oldest First</option>
              </select>
            </div>

            {/* Status Filter */}
            <div className="col-md-3">
              <label className="form-label">Status</label>
              <select
                className="form-select"
                value={statusFilter}
                onChange={(e) => {
                  setStatusFilter(e.target.value);
                  setPage(1); // Reset to first page when changing filter
                }}
              >
                <option value="">All Status</option>
                <option value="active">Active</option>
                <option value="expired">Expired</option>
                <option value="frozen">Frozen</option>
                <option value="cancelled">Cancelled</option>
              </select>
            </div>

            {/* Package Filter */}
            <div className="col-md-3">
              <label className="form-label">Package</label>
              <select
                className="form-select"
                value={packageFilter}
                onChange={(e) => {
                  setPackageFilter(e.target.value);
                  setPage(1); // Reset to first page when changing filter
                }}
              >
                <option value="">All Packages</option>
                {packages.map((pkg) => (
                  <option key={pkg.id} value={pkg.id}>
                    {pkg.name}
                  </option>
                ))}
              </select>
            </div>

            {/* Branch Filter - Only for super_admin */}
            {user?.role === "super_admin" && (
              <div className="col-md-3">
                <label className="form-label">Branch</label>
                <select
                  className="form-select"
                  value={branchFilter}
                  onChange={(e) => {
                    setBranchFilter(e.target.value);
                    setPage(1); // Reset to first page when changing filter
                  }}
                >
                  <option value="">All Branches</option>
                  {branches.map((branch) => (
                    <option key={branch.id} value={branch.id}>
                      {branch.name}
                    </option>
                  ))}
                </select>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* Subscription Table */}
      <div className="card">
        <div className="card-body">
          {loading ? (
            <div className="text-center py-5">
              <div className="spinner-border text-primary" role="status">
                <span className="visually-hidden">Loading...</span>
              </div>
            </div>
          ) : (
            <>
              <div className="table-responsive">
                <table className="table table-hover">
                  <thead>
                    <tr>
                      <th>Member</th>
                      <th>Package</th>
                      <th>Start Date</th>
                      <th>End Date</th>
                      <th>Days Left</th>
                      <th>Status</th>
                      <th>Amount</th>
                      <th>Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {subscriptions.length > 0 ? (
                      subscriptions.map((sub) => {
                        const daysLeft = getDaysLeft(sub.endDate);
                        return (
                          <tr key={sub.id}>
                            <td className="fw-medium">{sub.memberName}</td>
                            <td>{sub.packageName}</td>
                            <td>{formatDate(sub.startDate)}</td>
                            <td>{formatDate(sub.endDate)}</td>
                            <td>
                              <span
                                className={
                                  daysLeft < 0
                                    ? "text-danger"
                                    : daysLeft <= 7
                                    ? "text-warning"
                                    : ""
                                }
                              >
                                {daysLeft < 0
                                  ? `Expired ${Math.abs(daysLeft)} days ago`
                                  : `${daysLeft} days`}
                              </span>
                            </td>
                            <td>{getStatusBadge(sub.status, sub.endDate)}</td>
                            <td>{formatCurrency(sub.price)}</td>
                            <td>
                              <div className="d-flex gap-2">
                                {/* View Invoice Button */}
                                {sub.invoiceId && (
                                  <button
                                    className="btn btn-sm btn-outline-primary"
                                    onClick={() =>
                                      navigate(`/invoices/${sub.invoiceId}`)
                                    }
                                    title="View Invoice"
                                  >
                                    <Icon icon="solar:document-text-bold" />
                                  </button>
                                )}

                                {/* Renew Button */}
                                {(sub.status === "active" ||
                                  sub.status === "expired") && (
                                  <button
                                    className="btn btn-sm btn-outline-success"
                                    onClick={() => openRenewModal(sub)}
                                    title="Renew"
                                  >
                                    <Icon icon="solar:refresh-bold" />
                                  </button>
                                )}

                                {/* Freeze/Unfreeze Button */}
                                {sub.status === "active" && (
                                  <button
                                    className="btn btn-sm btn-outline-warning"
                                    onClick={() => openFreezeModal(sub)}
                                    title="Freeze"
                                  >
                                    <Icon icon="solar:pause-bold" />
                                  </button>
                                )}
                                {sub.status === "frozen" && (
                                  <button
                                    className="btn btn-sm btn-outline-info"
                                    onClick={() => handleUnfreeze(sub)}
                                    title="Unfreeze"
                                  >
                                    <Icon icon="solar:play-bold" />
                                  </button>
                                )}

                                {/* Cancel Button */}
                                {(sub.status === "active" ||
                                  sub.status === "frozen") && (
                                  <button
                                    className="btn btn-sm btn-outline-danger"
                                    onClick={() => openCancelModal(sub)}
                                    title="Cancel"
                                  >
                                    <Icon icon="solar:close-circle-bold" />
                                  </button>
                                )}
                              </div>
                            </td>
                          </tr>
                        );
                      })
                    ) : (
                      <tr>
                        <td colSpan="8" className="text-center py-4">
                          No subscriptions found
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>

              {/* Pagination */}
              {total > limit && (
                <div className="d-flex justify-content-between align-items-center mt-3">
                  <span className="text-secondary-light">
                    Showing {(page - 1) * limit + 1} to{" "}
                    {Math.min(page * limit, total)} of {total} subscriptions
                  </span>
                  <div className="d-flex align-items-center gap-3">
                    <span className="text-secondary-light">
                      Page {page} of {totalPages}
                    </span>
                    <div className="d-flex gap-2">
                      <button
                        className="btn btn-sm btn-outline-primary"
                        disabled={!hasPreviousPage}
                        onClick={() => setPage(page - 1)}
                      >
                        Previous
                      </button>
                      <button
                        className="btn btn-sm btn-outline-primary"
                        disabled={!hasNextPage}
                        onClick={() => setPage(page + 1)}
                      >
                        Next
                      </button>
                    </div>
                  </div>
                </div>
              )}
            </>
          )}
        </div>
      </div>

      {/* Assign Subscription Modal */}
      {showAssignModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Assign Subscription</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowAssignModal(false);
                    resetAssignForm();
                  }}
                ></button>
              </div>
              <form onSubmit={handleAssign}>
                <div className="modal-body">
                  <div className="mb-3">
                    <label className="form-label">Member *</label>
                    <select
                      className="form-select"
                      value={assignForm.memberId}
                      onChange={(e) =>
                        setAssignForm({
                          ...assignForm,
                          memberId: e.target.value,
                        })
                      }
                      required
                    >
                      <option value="">Select Member</option>
                      {members.map((member) => (
                        <option key={member.id} value={member.id}>
                          {member.firstName} {member.lastName} - {member.email}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Package *</label>
                    <select
                      className="form-select"
                      value={assignForm.packageId}
                      onChange={(e) => {
                        const pkg = packages.find(
                          (p) => p.id === parseInt(e.target.value)
                        );
                        setAssignForm({
                          ...assignForm,
                          packageId: e.target.value,
                        });
                      }}
                      required
                    >
                      <option value="">Select Package</option>
                      {packages.map((pkg) => (
                        <option key={pkg.id} value={pkg.id}>
                          {pkg.name} - {pkg.durationDays} days -{" "}
                          {formatCurrency(pkg.basePrice)}
                        </option>
                      ))}
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Start Date *</label>
                    <input
                      type="date"
                      className="form-control"
                      value={assignForm.startDate}
                      onChange={(e) =>
                        setAssignForm({
                          ...assignForm,
                          startDate: e.target.value,
                        })
                      }
                      required
                    />
                  </div>

                  {/* Payment Details Section */}
                  <hr />
                  <h6 className="mb-3">Payment Details</h6>

                  <div className="row">
                    <div className="col-md-6 mb-3">
                      <label className="form-label">Payment Method *</label>
                      <select
                        className="form-select"
                        value={assignForm.paymentMethod}
                        onChange={(e) =>
                          setAssignForm({
                            ...assignForm,
                            paymentMethod: e.target.value,
                          })
                        }
                        required
                      >
                        <option value="cash">Cash</option>
                        <option value="card">Card</option>
                        <option value="upi">UPI</option>
                        <option value="bank_transfer">Bank Transfer</option>
                      </select>
                    </div>

                    <div className="col-md-6 mb-3">
                      <label className="form-label">Discount Amount</label>
                      <input
                        type="number"
                        className="form-control"
                        value={assignForm.discountAmount}
                        onChange={(e) => {
                          const value =
                            e.target.value === ""
                              ? 0
                              : parseFloat(e.target.value);
                          setAssignForm({
                            ...assignForm,
                            discountAmount: value,
                          });
                        }}
                        min="0"
                        step="0.01"
                        placeholder="0.00"
                      />
                    </div>
                  </div>

                  {(assignForm.paymentMethod === "card" ||
                    assignForm.paymentMethod === "upi") && (
                    <div className="mb-3">
                      <label className="form-label">
                        Transaction Reference
                      </label>
                      <input
                        type="text"
                        className="form-control"
                        value={assignForm.transactionRef}
                        onChange={(e) =>
                          setAssignForm({
                            ...assignForm,
                            transactionRef: e.target.value,
                          })
                        }
                        placeholder="Enter transaction ID"
                      />
                    </div>
                  )}

                  {/* Amount Summary */}
                  {assignForm.packageId && (
                    <div className="alert alert-info mb-0">
                      <div className="d-flex justify-content-between mb-1">
                        <span>Package Price:</span>
                        <strong>
                          {formatCurrency(
                            packages.find(
                              (p) => p.id === parseInt(assignForm.packageId)
                            )?.basePrice || 0
                          )}
                        </strong>
                      </div>
                      {assignForm.discountAmount > 0 && (
                        <div className="d-flex justify-content-between mb-1 text-success">
                          <span>Discount:</span>
                          <strong>
                            - {formatCurrency(assignForm.discountAmount)}
                          </strong>
                        </div>
                      )}
                      <hr className="my-2" />
                      <div className="d-flex justify-content-between">
                        <span className="fw-bold">Total Amount:</span>
                        <strong className="text-primary fs-5">
                          {formatCurrency(
                            (packages.find(
                              (p) => p.id === parseInt(assignForm.packageId)
                            )?.basePrice || 0) - assignForm.discountAmount
                          )}
                        </strong>
                      </div>
                    </div>
                  )}
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setShowAssignModal(false);
                      resetAssignForm();
                    }}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-primary">
                    Assign Subscription
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Renew Modal */}
      {showRenewModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Renew Subscription</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowRenewModal(false);
                    resetRenewForm();
                  }}
                ></button>
              </div>
              <form onSubmit={handleRenew}>
                <div className="modal-body">
                  <div className="mb-3">
                    <strong>Member:</strong> {selectedSubscription?.memberName}
                  </div>
                  <div className="mb-3">
                    <strong>Package:</strong>{" "}
                    {selectedSubscription?.packageName}
                  </div>
                  <div className="mb-3">
                    <strong>Price:</strong>{" "}
                    {formatCurrency(selectedSubscription?.price || 0)}
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Payment Method</label>
                    <select
                      className="form-select"
                      value={renewForm.paymentMethod}
                      onChange={(e) =>
                        setRenewForm({
                          ...renewForm,
                          paymentMethod: e.target.value,
                        })
                      }
                    >
                      <option value="cash">Cash</option>
                      <option value="card">Card</option>
                      <option value="upi">UPI</option>
                      <option value="bank_transfer">Bank Transfer</option>
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Discount Amount</label>
                    <input
                      type="number"
                      className="form-control"
                      value={renewForm.discountAmount}
                      onChange={(e) =>
                        setRenewForm({
                          ...renewForm,
                          discountAmount: parseFloat(e.target.value) || 0,
                        })
                      }
                      min="0"
                      step="0.01"
                    />
                  </div>
                  <div className="mb-3">
                    <strong>Final Amount:</strong>{" "}
                    {formatCurrency(
                      (selectedSubscription?.price || 0) -
                        renewForm.discountAmount
                    )}
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setShowRenewModal(false);
                      resetRenewForm();
                    }}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-success">
                    Renew Subscription
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Freeze Modal */}
      {showFreezeModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Freeze Subscription</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowFreezeModal(false);
                    resetFreezeForm();
                  }}
                ></button>
              </div>
              <form onSubmit={handleFreeze}>
                <div className="modal-body">
                  <p>
                    Freeze subscription for{" "}
                    <strong>{selectedSubscription?.memberName}</strong>?
                  </p>
                  <div className="mb-3">
                    <label className="form-label">Reason for Freezing</label>
                    <select
                      className="form-select"
                      value={freezeForm.reason}
                      onChange={(e) =>
                        setFreezeForm({ reason: e.target.value })
                      }
                      required
                    >
                      <option value="">Select Reason</option>
                      <option value="injury">Injury</option>
                      <option value="travel">Travel</option>
                      <option value="medical">Medical Leave</option>
                      <option value="personal">Personal Reasons</option>
                      <option value="other">Other</option>
                    </select>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setShowFreezeModal(false);
                      resetFreezeForm();
                    }}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-warning">
                    Freeze Subscription
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}

      {/* Cancel Modal */}
      {showCancelModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Cancel Subscription</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => {
                    setShowCancelModal(false);
                    resetCancelForm();
                  }}
                ></button>
              </div>
              <form onSubmit={handleCancel}>
                <div className="modal-body">
                  <p>
                    Are you sure you want to cancel subscription for{" "}
                    <strong>{selectedSubscription?.memberName}</strong>?
                  </p>
                  <p className="text-danger">This action cannot be undone.</p>
                  <div className="mb-3">
                    <label className="form-label">Cancellation Reason</label>
                    <textarea
                      className="form-control"
                      value={cancelForm.reason}
                      onChange={(e) =>
                        setCancelForm({ reason: e.target.value })
                      }
                      rows="3"
                      required
                    ></textarea>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => {
                      setShowCancelModal(false);
                      resetCancelForm();
                    }}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-danger">
                    Cancel Subscription
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}
    </div>
  );
};

export default SubscriptionList;
