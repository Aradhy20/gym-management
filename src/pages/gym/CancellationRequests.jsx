import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import subscriptionService from "../../api/subscriptionService";
import Pagination from "../../components/Pagination";
import { useNavigate } from "react-router-dom";

const API_BASE_URL =
  import.meta.env.VITE_API_BASE_URL || "http://localhost:5000/api";
const SERVER_URL = API_BASE_URL.replace(/\/api$/, "");

const CancellationRequests = () => {
  const navigate = useNavigate();
  const [requests, setRequests] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(1);
  const [limit] = useState(10);

  // Modal State
  const [showApproveModal, setShowApproveModal] = useState(false);
  const [selectedRequest, setSelectedRequest] = useState(null);
  const [approvalFile, setApprovalFile] = useState(null);

  // For filtering locally if needed, but API returns all pending by default
  const [statusFilter, setStatusFilter] = useState("pending");

  useEffect(() => {
    fetchRequests();
  }, [statusFilter]);

  const fetchRequests = async () => {
    try {
      setLoading(true);
      const data = await subscriptionService.getCancellationRequests({
        status: statusFilter,
      });
      // API returns array directly based on controller implementation
      if (Array.isArray(data)) {
        setRequests(data);
      } else if (data.data) {
        setRequests(data.data);
      } else {
        setRequests([]);
      }
    } catch (err) {
      console.error("Failed to fetch cancellation requests:", err);
      toast.error("Failed to fetch cancellation requests");
    } finally {
      setLoading(false);
    }
  };

  const handleApprove = (request) => {
    setSelectedRequest(request);
    setApprovalFile(null);
    setShowApproveModal(true);
  };

  const confirmApproval = async (e) => {
    e.preventDefault();
    if (!selectedRequest) return;

    try {
      const formData = new FormData();
      if (approvalFile) {
        formData.append("proof", approvalFile);
      }

      await subscriptionService.approveCancellation(
        selectedRequest.id,
        formData,
      );
      toast.success("Cancellation approved successfully");
      setShowApproveModal(false);
      fetchRequests();
    } catch (err) {
      toast.error(
        err.response?.data?.message || "Failed to approve cancellation",
      );
    }
  };

  const handleReject = async (requestId) => {
    if (!window.confirm("Are you sure you want to reject this cancellation?"))
      return;
    try {
      await subscriptionService.rejectCancellation(requestId);
      toast.success("Cancellation rejected");
      fetchRequests();
    } catch (err) {
      toast.error(
        err.response?.data?.message || "Failed to reject cancellation",
      );
    }
  };

  const formatDate = (date) => {
    return new Date(date).toLocaleDateString("en-IN", {
      day: "2-digit",
      month: "short",
      year: "numeric",
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Cancellation Requests</h6>
      </div>

      <div className="card mb-24">
        <div className="card-body">
          <div className="mb-3">
            <label className="form-label">Status Filter</label>
            <select
              className="form-select w-auto"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="pending">Pending</option>
              <option value="approved">Approved</option>
              <option value="rejected">Rejected</option>
              <option value="">All</option>
            </select>
          </div>

          {loading ? (
            <div className="text-center py-5">
              <div className="spinner-border text-primary" role="status">
                <span className="visually-hidden">Loading...</span>
              </div>
            </div>
          ) : (
            <div className="table-responsive">
              <table className="table table-hover">
                <thead>
                  <tr>
                    <th>Member</th>
                    <th>Package</th>
                    <th>Proof</th>
                    <th>Reason</th>
                    <th>Requested By</th>
                    <th>Requested At</th>
                    <th>Status</th>
                    <th>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {requests.length > 0 ? (
                    requests.map((req) => (
                      <tr key={req.id}>
                        <td>
                          <div className="d-flex flex-column">
                            <span className="fw-medium">
                              {req.subscriptions?.users?.first_name}{" "}
                              {req.subscriptions?.users?.last_name}
                            </span>
                            <small className="text-muted">
                              {req.subscriptions?.users?.email}
                            </small>
                          </div>
                        </td>
                        <td>{req.subscriptions?.packages?.name}</td>
                        <td>
                          {req.request_proof_url ? (
                            <a
                              href={`${SERVER_URL}${req.request_proof_url}`}
                              target="_blank"
                              rel="noopener noreferrer"
                              className="btn btn-sm btn-outline-primary d-inline-flex align-items-center gap-1"
                            >
                              <Icon icon="solar:eye-bold" /> View
                            </a>
                          ) : (
                            <span className="text-muted small">No proof</span>
                          )}
                        </td>
                        <td className="text-wrap" style={{ maxWidth: "300px" }}>
                          {req.reason}
                        </td>
                        <td>
                          {req.requester?.first_name} {req.requester?.last_name}
                        </td>
                        <td>{formatDate(req.created_at)}</td>
                        <td>
                          <span
                            className={`badge ${
                              req.status === "pending"
                                ? "bg-warning-100 text-warning-600"
                                : req.status === "approved"
                                  ? "bg-success-100 text-success-600"
                                  : "bg-danger-100 text-danger-600"
                            }`}
                          >
                            {req.status?.charAt(0).toUpperCase() +
                              req.status?.slice(1)}
                          </span>
                        </td>
                        <td>
                          {req.status === "pending" && (
                            <div className="d-flex gap-2">
                              <button
                                className="btn btn-sm btn-success d-flex align-items-center gap-1"
                                onClick={() => handleApprove(req)}
                                title="Approve"
                              >
                                <Icon icon="solar:check-circle-bold" />
                                <span className="d-none d-md-inline">
                                  Approve
                                </span>
                              </button>
                              <button
                                className="btn btn-sm btn-danger d-flex align-items-center gap-1"
                                onClick={() => handleReject(req.id)}
                                title="Reject"
                              >
                                <Icon icon="solar:close-circle-bold" />
                                <span className="d-none d-md-inline">
                                  Reject
                                </span>
                              </button>
                            </div>
                          )}
                          {req.status !== "pending" && req.approver && (
                            <small className="text-muted">
                              by {req.approver.first_name}
                            </small>
                          )}
                        </td>
                      </tr>
                    ))
                  ) : (
                    <tr>
                      <td colSpan="7" className="text-center py-4">
                        No requests found
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          )}
        </div>
      </div>

      {/* Approve Modal */}
      {showApproveModal && (
        <div
          className="modal show d-block"
          style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
        >
          <div className="modal-dialog modal-dialog-centered">
            <div className="modal-content">
              <div className="modal-header">
                <h5 className="modal-title">Approve Cancellation</h5>
                <button
                  type="button"
                  className="btn-close"
                  onClick={() => setShowApproveModal(false)}
                ></button>
              </div>
              <form onSubmit={confirmApproval}>
                <div className="modal-body">
                  <p>
                    Are you sure you want to approve this cancellation request?
                  </p>

                  <div className="mb-3">
                    <label className="form-label">
                      Approval Proof (Optional)
                    </label>
                    <input
                      type="file"
                      className="form-control"
                      accept="image/*"
                      onChange={(e) => setApprovalFile(e.target.files[0])}
                    />
                    <div className="form-text">
                      Upload any supporting document/image for approval.
                    </div>
                  </div>
                </div>
                <div className="modal-footer">
                  <button
                    type="button"
                    className="btn btn-secondary"
                    onClick={() => setShowApproveModal(false)}
                  >
                    Cancel
                  </button>
                  <button type="submit" className="btn btn-success">
                    Confirm Approval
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

export default CancellationRequests;
