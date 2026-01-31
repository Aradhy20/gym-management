import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import apiClient from "../../api/apiClient";
import { useAuth } from "../../context/AuthContext";
import { useNavigate } from "react-router-dom";
import { Dropdown } from "react-bootstrap";
import subscriptionService from "../../api/subscriptionService";
import packageService from "../../api/packageService";
import memberService from "../../api/memberService";
import branchService from "../../api/branchService";
import Pagination from "../../components/Pagination";
import MemberSearchInput from "../../components/MemberSearchInput";

const SubscriptionList = () => {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [subscriptions, setSubscriptions] = useState([]);
  const [members, setMembers] = useState([]);
  const [packages, setPackages] = useState([]);
  const [branches, setBranches] = useState([]);
  const [shifts, setShifts] = useState([]);
  const [loading, setLoading] = useState(true);
  const [renewLoading, setRenewLoading] = useState(false);
  // Removed local error/success state in favor of toasts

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
    branchId: "",
    memberId: "",
    packageId: "",
    shiftId: "",
    startDate: new Date().toISOString().split("T")[0],
    paymentMethod: "cash",
    discountAmount: "",
    transactionRef: "",
    taxes: [], // Array of { type: '', percentage: 0 }
  });

  const [renewForm, setRenewForm] = useState({
    packageId: "",
    paymentMethod: "cash",
    discountAmount: "",
    taxes: [],
  });

  const [freezeForm, setFreezeForm] = useState({
    selectedReason: "",
    customReason: "",
  });

  const [cancelForm, setCancelForm] = useState({
    reason: "",
    proof: null,
  });

  useEffect(() => {
    fetchSubscriptions();
  }, [page, limit, statusFilter, packageFilter, branchFilter, sortBy]);

  useEffect(() => {
    // Fetch packages and branches on mount
    fetchPackages();
    // Fetch branches for everyone (BranchController filters by access)
    fetchBranches();
  }, [user]);

  useEffect(() => {
    if (showAssignModal) {
      // Initialize branch if not set - but let them change it if they have access
      if (
        !user?.roles?.includes("super_admin") &&
        user?.home_branch_id &&
        !assignForm.branchId
      ) {
        setAssignForm((prev) => ({ ...prev, branchId: user.home_branch_id }));
      }

      if (packages.length === 0) {
        fetchPackages(); // Initial fetch for filter dropdowns if empty
      }
      if (branches.length === 0 && user?.role === "super_admin") {
        fetchBranches();
      }
    }
  }, [showAssignModal]);

  // Effect to fetch members and packages based on selected branch in modal
  useEffect(() => {
    if (showAssignModal && assignForm.branchId) {
      fetchModalData(assignForm.branchId);
    } else if (
      showAssignModal &&
      user?.roles?.includes("super_admin") &&
      !assignForm.branchId
    ) {
      // Reset if branch is cleared
      setMembers([]);
    }
  }, [showAssignModal, assignForm.branchId]);

  const fetchModalData = async (branchId) => {
    try {
      const [membersRes, packagesRes, shiftsRes] = await Promise.all([
        memberService.getAll({ limit: 100, branchId, isActive: "true" }),
        packageService.getAll({ limit: 100, branchId, status: "true" }),
        apiClient.get(`/shifts?branchId=${branchId}`),
      ]);

      if (membersRes.success) setMembers(membersRes.data || []);
      if (packagesRes.success) {
        // Filter active packages for that branch
        setPackages(packagesRes.data || []);
      }
      if (shiftsRes.data.success) {
        setShifts(shiftsRes.data.data || []);
      }
    } catch (err) {
      console.error("Failed to fetch modal data:", err);
      toast.error("Failed to fetch branch data");
    }
  };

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
        toast.error(
          err.response?.data?.message || "Failed to fetch subscriptions",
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
      const payload = {
        ...assignForm,
        discountAmount: parseFloat(assignForm.discountAmount) || 0,
      };
      const response = await subscriptionService.assign(payload);
      if (response.success) {
        toast.success("Subscription assigned successfully");
        setShowAssignModal(false);
        resetAssignForm();
        fetchSubscriptions();
      }
    } catch (err) {
      toast.error(
        err.response?.data?.message || "Failed to assign subscription",
      );
    }
  };

  const handleRenew = async (e) => {
    e.preventDefault();
    if (renewLoading) return; // Prevent double submission

    setRenewLoading(true);
    try {
      const payload = {
        ...renewForm,
        discountAmount: parseFloat(renewForm.discountAmount) || 0,
      };
      const response = await subscriptionService.renew(
        selectedSubscription.id,
        payload,
      );
      if (response.success) {
        toast.success("Subscription renewed successfully");
        setShowRenewModal(false);
        resetRenewForm();
        fetchSubscriptions();
      } else {
        toast.error(response.message || "Failed to renew subscription");
      }
    } catch (err) {
      console.error("Renew error:", err);
      toast.error(
        err.response?.data?.message || "Failed to renew subscription",
      );
    } finally {
      setRenewLoading(false);
    }
  };

  const handleFreeze = async (e) => {
    e.preventDefault();
    try {
      const reason =
        freezeForm.selectedReason === "other"
          ? freezeForm.customReason
          : freezeForm.selectedReason;

      const response = await subscriptionService.freeze(
        selectedSubscription.id,
        reason,
      );
      if (response.success) {
        toast.success("Subscription frozen successfully");
        setShowFreezeModal(false);
        resetFreezeForm();

        // Refresh list silently - don't show error if list fetch fails
        fetchSubscriptions(false);
      } else {
        toast.error(response.message || "Failed to freeze subscription");
      }
    } catch (err) {
      toast.error(
        err.response?.data?.message || "Failed to freeze subscription",
      );
    }
  };

  const handleUnfreeze = async (sub) => {
    try {
      const response = await subscriptionService.unfreeze(sub.id);
      if (response.success) {
        toast.success("Subscription unfrozen successfully");
        fetchSubscriptions();
      }
    } catch (err) {
      toast.error(
        err.response?.data?.message || "Failed to unfreeze subscription",
      );
    }
  };

  const handleCancel = async (e) => {
    e.preventDefault();
    try {
      const formData = new FormData();
      formData.append("reason", cancelForm.reason);
      if (cancelForm.proof) {
        formData.append("proof", cancelForm.proof);
      }

      const response = await subscriptionService.requestCancellation(
        selectedSubscription.id,
        formData,
      );

      if (response.success) {
        toast.success("Cancellation requested successfully. Pending approval.");
        setShowCancelModal(false);
        resetCancelForm();
        fetchSubscriptions();
      }
    } catch (err) {
      toast.error(
        err.response?.data?.message || "Failed to request cancellation",
      );
    }
  };

  const openRenewModal = async (sub) => {
    setSelectedSubscription(sub);
    setShowRenewModal(true);

    // Fetch packages for the subscription's branch
    if (sub.branchId) {
      try {
        const response = await packageService.getAll({
          limit: 100,
          branchId: sub.branchId,
          status: "true",
        });
        if (response.success) {
          setPackages(response.data || []);
        }
      } catch (err) {
        console.error("Failed to fetch packages for branch:", err);
        toast.error("Failed to load packages");
      }
    }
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
      branchId: !user?.roles?.includes("super_admin")
        ? user.home_branch_id
        : "",
      memberId: "",
      packageId: "",
      shiftId: "",
      startDate: new Date().toISOString().split("T")[0],
      paymentMethod: "cash",
      discountAmount: "",
      transactionRef: "",
      taxes: [],
    });
  };

  const resetRenewForm = () => {
    setRenewForm({
      packageId: "",
      paymentMethod: "cash",
      discountAmount: "",
      taxes: [],
    });
  };

  const resetFreezeForm = () => {
    setFreezeForm({ selectedReason: "", customReason: "" });
  };

  // ... (other handlers)

  const resetCancelForm = () => {
    setCancelForm({ reason: "", proof: null });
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

  const getDaysLeft = (endDate, startDate = null, status = null) => {
    const end = new Date(endDate);
    let fromDate = new Date();

    // If subscription is upcoming, calculate days from start date (Total Duration)
    // Instead of days from today
    if (status === "upcoming" && startDate) {
      fromDate = new Date(startDate);
    }

    const diff = Math.ceil((end - fromDate) / (1000 * 60 * 60 * 24));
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
      case "upcoming":
        return (
          <span className="badge bg-primary-100 text-primary-600">
            Upcoming
          </span>
        );
      case "frozen":
        return <span className="badge bg-info-100 text-info-600">Frozen</span>;
      case "cancelled":
        return (
          <span className="badge bg-danger-100 text-danger-600">Cancelled</span>
        );
      default:
        return (
          <span className="badge bg-neutral-100 text-neutral-600">
            {status}
          </span>
        );
    }
  };

  // Check if user is a member
  const isMember = user?.roles?.includes("member");

  return (
    <div className="dashboard-main-body">
      {/* Header */}
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">
          {isMember ? "My Subscriptions" : "Subscriptions"}
        </h6>
        {user?.permissions?.includes("subscription.create") && (
          <button
            className="btn btn-primary d-flex align-items-center gap-2"
            onClick={() => setShowAssignModal(true)}
          >
            <Icon icon="solar:add-circle-bold" />
            Assign Subscription
          </button>
        )}
      </div>

      {/* Alerts */}
      {/* Alerts removed in favor of toasts */}

      {/* Filters - Hide for members */}
      {!isMember && (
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
                  <option value="upcoming">Upcoming</option>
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

              {/* Branch Filter */}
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
            </div>
          </div>
        </div>
      )}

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
                      {!isMember && <th>Member</th>}
                      <th>Package</th>
                      <th>Start Date</th>
                      <th>End Date</th>
                      <th>Days Left</th>
                      <th>Status</th>
                      <th>Amount</th>
                      {!isMember && <th>Actions</th>}
                    </tr>
                  </thead>
                  <tbody>
                    {subscriptions.length > 0 ? (
                      subscriptions.map((sub) => {
                        const daysLeft = getDaysLeft(
                          sub.endDate,
                          sub.startDate,
                          sub.status,
                        );
                        return (
                          <tr key={sub.id}>
                            {!isMember && (
                              <td className="fw-medium">{sub.memberName}</td>
                            )}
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
                              {!isMember && (
                                <Dropdown>
                                  <Dropdown.Toggle
                                    variant="outline-secondary"
                                    className="btn-icon circle-btn btn-sm d-flex align-items-center justify-content-center no-caret"
                                    id={`dropdown-actions-${sub.id}`}
                                    style={{
                                      width: "32px",
                                      height: "32px",
                                      padding: 0,
                                      borderRadius: "50%",
                                    }}
                                  >
                                    <Icon
                                      icon="bi:three-dots"
                                      width="20"
                                      height="20"
                                    />
                                  </Dropdown.Toggle>

                                  <Dropdown.Menu className="p-2 border-0 shadow-sm">
                                    {/* View Invoice */}
                                    {sub.invoiceId && (
                                      <Dropdown.Item
                                        onClick={() =>
                                          navigate(`/invoices/${sub.invoiceId}`)
                                        }
                                        className="d-flex align-items-center gap-2 px-3 py-2 rounded-2 mb-1"
                                      >
                                        <Icon
                                          icon="solar:document-text-bold"
                                          className="text-primary"
                                        />
                                        <span>View Invoice</span>
                                      </Dropdown.Item>
                                    )}

                                    {/* Renew */}
                                    {(sub.status === "active" ||
                                      sub.status === "expired") && (
                                      <Dropdown.Item
                                        onClick={() => openRenewModal(sub)}
                                        className="d-flex align-items-center gap-2 px-3 py-2 rounded-2 mb-1"
                                      >
                                        <Icon
                                          icon="solar:refresh-bold"
                                          className="text-success"
                                        />
                                        <span>Renew</span>
                                      </Dropdown.Item>
                                    )}

                                    {/* Freeze */}
                                    {sub.status === "active" && (
                                      <Dropdown.Item
                                        onClick={() => openFreezeModal(sub)}
                                        className="d-flex align-items-center gap-2 px-3 py-2 rounded-2 mb-1"
                                      >
                                        <Icon
                                          icon="solar:pause-bold"
                                          className="text-warning"
                                        />
                                        <span>Freeze</span>
                                      </Dropdown.Item>
                                    )}

                                    {/* Unfreeze */}
                                    {sub.status === "frozen" && (
                                      <Dropdown.Item
                                        onClick={() => {
                                          if (
                                            window.confirm(
                                              "Are you sure you want to unfreeze this subscription?",
                                            )
                                          ) {
                                            handleUnfreeze(sub);
                                          }
                                        }}
                                        className="d-flex align-items-center gap-2 px-3 py-2 rounded-2 mb-1"
                                      >
                                        <Icon
                                          icon="solar:play-bold"
                                          className="text-info"
                                        />
                                        <span>Unfreeze</span>
                                      </Dropdown.Item>
                                    )}

                                    {/* Cancel */}
                                    {(sub.status === "active" ||
                                      sub.status === "frozen" ||
                                      sub.status === "upcoming") &&
                                      (user?.permissions?.includes(
                                        "subscription.cancel_request",
                                      ) ||
                                        user?.permissions?.includes(
                                          "data.access_all",
                                        ) ||
                                        user?.roles?.includes(
                                          "super_admin",
                                        )) && (
                                        <>
                                          <Dropdown.Divider className="my-1" />
                                          <Dropdown.Item
                                            onClick={() => openCancelModal(sub)}
                                            className="d-flex align-items-center gap-2 px-3 py-2 rounded-2 text-danger"
                                          >
                                            <Icon icon="solar:close-circle-bold" />
                                            <span>Cancel</span>
                                          </Dropdown.Item>
                                        </>
                                      )}
                                  </Dropdown.Menu>
                                </Dropdown>
                              )}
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
                  <Pagination
                    currentPage={page}
                    totalPages={totalPages}
                    onPageChange={setPage}
                  />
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
                  {/* Branch Selection for Everyone */}
                  <div className="mb-3">
                    <label className="form-label">Branch *</label>
                    <select
                      className="form-select"
                      value={assignForm.branchId}
                      onChange={(e) =>
                        setAssignForm({
                          ...assignForm,
                          branchId: e.target.value,
                          memberId: "", // Reset dependent fields
                          packageId: "",
                          shiftId: "",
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
                    <label className="form-label">Member *</label>
                    <MemberSearchInput
                      branchId={assignForm.branchId}
                      value={assignForm.memberId}
                      onChange={(memberId, memberData) => {
                        setAssignForm({
                          ...assignForm,
                          memberId: memberId,
                          shiftId: memberData?.shiftId || "",
                        });
                      }}
                      disabled={!assignForm.branchId}
                      required={true}
                    />
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Shift *</label>
                    <select
                      className="form-select"
                      value={assignForm.shiftId}
                      onChange={(e) =>
                        setAssignForm({
                          ...assignForm,
                          shiftId: e.target.value,
                        })
                      }
                      required
                      disabled={!assignForm.branchId}
                    >
                      <option value="">Select Shift</option>
                      {shifts.map((shift) => {
                        const formatTime = (isoString) => {
                          if (!isoString) return "";
                          const date = new Date(isoString);
                          const hours = String(date.getUTCHours()).padStart(
                            2,
                            "0",
                          );
                          const minutes = String(date.getUTCMinutes()).padStart(
                            2,
                            "0",
                          );
                          return `${hours}:${minutes}`;
                        };
                        return (
                          <option key={shift.id} value={shift.id}>
                            {shift.name} ({formatTime(shift.start_time)} -{" "}
                            {formatTime(shift.end_time)})
                          </option>
                        );
                      })}
                    </select>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Package *</label>
                    <select
                      className="form-select"
                      value={assignForm.packageId}
                      onChange={(e) => {
                        const pkg = packages.find(
                          (p) => p.id === parseInt(e.target.value),
                        );
                        setAssignForm({
                          ...assignForm,
                          packageId: e.target.value,
                        });
                      }}
                      required
                      disabled={!assignForm.branchId}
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
                          setAssignForm({
                            ...assignForm,
                            discountAmount: e.target.value,
                          });
                        }}
                        min="0"
                        step="0.01"
                        placeholder="0.00"
                      />
                    </div>
                  </div>

                  <div className="mb-3">
                    <div className="d-flex justify-content-between align-items-center mb-2">
                      <label className="form-label mb-0">Taxes</label>
                      <button
                        type="button"
                        className="btn btn-sm btn-outline-primary"
                        onClick={() =>
                          setAssignForm({
                            ...assignForm,
                            taxes: [
                              ...assignForm.taxes,
                              { type: "", percentage: "" },
                            ],
                          })
                        }
                      >
                        + Add Tax
                      </button>
                    </div>

                    {assignForm.taxes.map((tax, index) => (
                      <div key={index} className="row g-2 mb-2 align-items-end">
                        <div className="col-5">
                          <input
                            type="text"
                            className="form-control form-control-sm"
                            placeholder="Tax Type (e.g. GST)"
                            value={tax.type}
                            onChange={(e) => {
                              const newTaxes = [...assignForm.taxes];
                              newTaxes[index].type = e.target.value;
                              setAssignForm({ ...assignForm, taxes: newTaxes });
                            }}
                          />
                        </div>
                        <div className="col-5">
                          <div className="input-group input-group-sm">
                            <input
                              type="number"
                              className="form-control"
                              placeholder="%"
                              value={tax.percentage}
                              onChange={(e) => {
                                const newTaxes = [...assignForm.taxes];
                                newTaxes[index].percentage = e.target.value;
                                setAssignForm({
                                  ...assignForm,
                                  taxes: newTaxes,
                                });
                              }}
                            />
                            <span className="input-group-text">%</span>
                          </div>
                        </div>
                        <div className="col-2">
                          <button
                            type="button"
                            className="btn btn-sm btn-outline-danger w-100"
                            onClick={() => {
                              const newTaxes = assignForm.taxes.filter(
                                (_, i) => i !== index,
                              );
                              setAssignForm({ ...assignForm, taxes: newTaxes });
                            }}
                          >
                            <Icon icon="solar:trash-bin-trash-bold" />
                          </button>
                        </div>
                      </div>
                    ))}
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
                              (p) => p.id === parseInt(assignForm.packageId),
                            )?.basePrice || 0,
                          )}
                        </strong>
                      </div>
                      {assignForm.taxes.map((tax, i) => {
                        const basePrice =
                          packages.find(
                            (p) => p.id === parseInt(assignForm.packageId),
                          )?.basePrice || 0;
                        const taxAmount =
                          (basePrice * (parseFloat(tax.percentage) || 0)) / 100;
                        if (taxAmount <= 0) return null;
                        return (
                          <div
                            key={i}
                            className="d-flex justify-content-between mb-1 text-secondary"
                          >
                            <span>
                              {tax.type || "Tax"} ({tax.percentage}%):
                            </span>
                            <span>+{formatCurrency(taxAmount)}</span>
                          </div>
                        );
                      })}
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
                            (() => {
                              const basePrice =
                                packages.find(
                                  (p) =>
                                    p.id === parseInt(assignForm.packageId),
                                )?.basePrice || 0;
                              const totalTax = assignForm.taxes.reduce(
                                (acc, tax) =>
                                  acc +
                                  (basePrice *
                                    (parseFloat(tax.percentage) || 0)) /
                                    100,
                                0,
                              );
                              return (
                                basePrice + totalTax - assignForm.discountAmount
                              );
                            })(),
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
                    <strong>Current Package:</strong>{" "}
                    {selectedSubscription?.packageName}
                  </div>
                  <div className="mb-3">
                    <label className="form-label">
                      New Package{" "}
                      <span className="text-muted">
                        (Optional - leave blank to renew same package)
                      </span>
                    </label>
                    <select
                      className="form-select"
                      value={renewForm.packageId}
                      onChange={(e) =>
                        setRenewForm({
                          ...renewForm,
                          packageId: e.target.value,
                        })
                      }
                    >
                      <option value="">
                        Same Package ({selectedSubscription?.packageName})
                      </option>
                      {packages
                        .filter(
                          (pkg) =>
                            pkg.branchId === selectedSubscription?.branchId,
                        )
                        .map((pkg) => (
                          <option key={pkg.id} value={pkg.id}>
                            {pkg.name} - {formatCurrency(pkg.basePrice)} (
                            {pkg.durationDays} days)
                          </option>
                        ))}
                    </select>
                  </div>
                  <div className="mb-3">
                    <strong>Price:</strong>{" "}
                    {formatCurrency(
                      renewForm.packageId
                        ? packages.find(
                            (p) => p.id === parseInt(renewForm.packageId),
                          )?.basePrice ||
                            selectedSubscription?.price ||
                            0
                        : selectedSubscription?.price || 0,
                    )}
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
                          discountAmount: e.target.value,
                        })
                      }
                      min="0"
                      step="0.01"
                    />
                  </div>
                  <div className="mb-3">
                    <div className="d-flex justify-content-between align-items-center mb-2">
                      <label className="form-label mb-0">Taxes</label>
                      <button
                        type="button"
                        className="btn btn-sm btn-outline-primary"
                        onClick={() =>
                          setRenewForm({
                            ...renewForm,
                            taxes: [
                              ...renewForm.taxes,
                              { type: "", percentage: "" },
                            ],
                          })
                        }
                      >
                        + Add Tax
                      </button>
                    </div>

                    {renewForm.taxes.map((tax, index) => (
                      <div key={index} className="row g-2 mb-2 align-items-end">
                        <div className="col-5">
                          <input
                            type="text"
                            className="form-control form-control-sm"
                            placeholder="Tax Type (e.g. GST)"
                            value={tax.type}
                            onChange={(e) => {
                              const newTaxes = [...renewForm.taxes];
                              newTaxes[index].type = e.target.value;
                              setRenewForm({ ...renewForm, taxes: newTaxes });
                            }}
                          />
                        </div>
                        <div className="col-5">
                          <div className="input-group input-group-sm">
                            <input
                              type="number"
                              className="form-control"
                              placeholder="%"
                              value={tax.percentage}
                              onChange={(e) => {
                                const newTaxes = [...renewForm.taxes];
                                newTaxes[index].percentage = e.target.value;
                                setRenewForm({
                                  ...renewForm,
                                  taxes: newTaxes,
                                });
                              }}
                            />
                            <span className="input-group-text">%</span>
                          </div>
                        </div>
                        <div className="col-2">
                          <button
                            type="button"
                            className="btn btn-sm btn-outline-danger w-100"
                            onClick={() => {
                              const newTaxes = renewForm.taxes.filter(
                                (_, i) => i !== index,
                              );
                              setRenewForm({ ...renewForm, taxes: newTaxes });
                            }}
                          >
                            <Icon icon="solar:trash-bin-trash-bold" />
                          </button>
                        </div>
                      </div>
                    ))}
                  </div>

                  <div className="alert alert-info mb-0">
                    <div className="d-flex justify-content-between mb-1">
                      <span>Package Price:</span>
                      <strong>
                        {formatCurrency(selectedSubscription?.price || 0)}
                      </strong>
                    </div>
                    {renewForm.taxes.map((tax, i) => {
                      const basePrice = selectedSubscription?.price || 0;
                      const taxAmount =
                        (basePrice * (parseFloat(tax.percentage) || 0)) / 100;
                      if (taxAmount <= 0) return null;
                      return (
                        <div
                          key={i}
                          className="d-flex justify-content-between mb-1 text-secondary"
                        >
                          <span>
                            {tax.type || "Tax"} ({tax.percentage}%):
                          </span>
                          <span>+{formatCurrency(taxAmount)}</span>
                        </div>
                      );
                    })}
                    {renewForm.discountAmount > 0 && (
                      <div className="d-flex justify-content-between mb-1 text-success">
                        <span>Discount:</span>
                        <strong>
                          - {formatCurrency(renewForm.discountAmount)}
                        </strong>
                      </div>
                    )}
                    <hr className="my-2" />
                    <div className="d-flex justify-content-between">
                      <span className="fw-bold">Total Amount:</span>
                      <strong className="text-primary fs-5">
                        {formatCurrency(
                          (() => {
                            const basePrice = selectedSubscription?.price || 0;
                            const totalTax = renewForm.taxes.reduce(
                              (acc, tax) =>
                                acc +
                                (basePrice *
                                  (parseFloat(tax.percentage) || 0)) /
                                  100,
                              0,
                            );
                            return (
                              basePrice + totalTax - renewForm.discountAmount
                            );
                          })(),
                        )}
                      </strong>
                    </div>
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
                  <button
                    type="submit"
                    className="btn btn-success"
                    disabled={renewLoading}
                  >
                    {renewLoading ? "Renewing..." : "Renew Subscription"}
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
                      value={freezeForm.selectedReason}
                      onChange={(e) =>
                        setFreezeForm({
                          ...freezeForm,
                          selectedReason: e.target.value,
                        })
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
                  {freezeForm.selectedReason === "other" && (
                    <div className="mb-3">
                      <label className="form-label">
                        Specify Reason <span className="text-danger">*</span>
                      </label>
                      <input
                        type="text"
                        className="form-control"
                        value={freezeForm.customReason}
                        onChange={(e) =>
                          setFreezeForm({
                            ...freezeForm,
                            customReason: e.target.value,
                          })
                        }
                        placeholder="Enter reason"
                        required
                      />
                    </div>
                  )}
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
                    Request cancellation for{" "}
                    <strong>{selectedSubscription?.memberName}</strong>?
                  </p>
                  <p className="text-muted small">
                    This request will be sent for approval.
                  </p>
                  <div className="mb-3">
                    <label className="form-label">
                      Reason <span className="text-danger">*</span>
                    </label>
                    <textarea
                      className="form-control"
                      rows="3"
                      value={cancelForm.reason}
                      onChange={(e) =>
                        setCancelForm({ ...cancelForm, reason: e.target.value })
                      }
                      required
                    ></textarea>
                  </div>
                  <div className="mb-3">
                    <label className="form-label">Proof (Optional)</label>
                    <input
                      type="file"
                      className="form-control"
                      accept="image/*"
                      onChange={(e) =>
                        setCancelForm({
                          ...cancelForm,
                          proof: e.target.files[0],
                        })
                      }
                    />
                    <div className="form-text">
                      Upload an image as proof (optional).
                    </div>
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
                    {user?.roles?.includes("super_admin")
                      ? "Cancel Subscription"
                      : "Submit Request"}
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
