import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import Breadcrumb from "../components/Breadcrumb";
import { useAuth } from "../context/AuthContext";
import axios from "axios";
import { toast } from "react-toastify";

// Helper to download file from blob
const downloadFile = (response, filename) => {
  const url = window.URL.createObjectURL(new Blob([response.data]));
  const link = document.createElement("a");
  link.href = url;
  link.setAttribute("download", `${filename}.xlsx`);
  document.body.appendChild(link);
  link.click();
  link.remove();
};

const ReportCard = ({
  title,
  description,
  icon,
  children,
  onDownload,
  isLoading,
}) => (
  <div className="col-xxl-4 col-md-6">
    <div className="card h-100 p-20">
      <div className="d-flex align-items-center gap-3 mb-3">
        <div className="w-50-px h-50-px bg-primary-50 rounded-circle d-flex justify-content-center align-items-center">
          <Icon icon={icon} className="text-primary-600 text-2xl" />
        </div>
        <h6 className="text-lg fw-bold mb-0">{title}</h6>
      </div>
      <p className="text-secondary-light mb-4 text-sm">{description}</p>

      <div className="mt-auto">
        {children}
        <button
          onClick={onDownload}
          disabled={isLoading}
          className="btn btn-primary-600 w-100 d-flex justify-content-center align-items-center gap-2 mt-3"
        >
          {isLoading ? (
            <Icon icon="line-md:loading-loop" className="text-xl" />
          ) : (
            <Icon icon="solar:download-minimalistic-bold" className="text-xl" />
          )}
          Download Excel
        </button>
      </div>
    </div>
  </div>
);

const Reports = () => {
  const { user } = useAuth();
  const [branches, setBranches] = useState([]);
  const [selectedBranch, setSelectedBranch] = useState("all");
  const [loading, setLoading] = useState(false);

  // Filter States
  const [dateRange, setDateRange] = useState({
    start: new Date().toISOString().split("T")[0],
    end: new Date().toISOString().split("T")[0],
  });

  // Specific Loading States
  const [loadingStates, setLoadingStates] = useState({});

  useEffect(() => {
    fetchBranches();
  }, []);

  const fetchBranches = async () => {
    try {
      const token = localStorage.getItem("token");
      const response = await axios.get("http://localhost:5000/api/branches", {
        headers: { Authorization: `Bearer ${token}` },
      });
      if (response.data.success) {
        setBranches(response.data.data);
      }
    } catch (error) {
      console.error("Failed to load branches");
    }
  };

  const handleDownload = async (reportType, params = {}) => {
    try {
      setLoadingStates((prev) => ({ ...prev, [reportType]: true }));
      const token = localStorage.getItem("token");

      // Merge global branch filter if not overridden
      const queryParams = {
        branchId: selectedBranch,
        ...params,
      };

      const response = await axios.get(
        `http://localhost:5000/api/reports/${reportType}`,
        {
          headers: { Authorization: `Bearer ${token}` },
          params: queryParams,
          responseType: "blob",
        }
      );

      const timestamp = new Date().toISOString().slice(0, 10);
      downloadFile(response, `${reportType}_Report_${timestamp}`);
      toast.success("Report downloaded successfully");
    } catch (error) {
      console.error(error);
      toast.error("Failed to download report");
    } finally {
      setLoadingStates((prev) => ({ ...prev, [reportType]: false }));
    }
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <Breadcrumb title="Reports & Analytics" />

        {/* Global Branch Selector */}
        <div className="d-flex align-items-center gap-2">
          <span className="text-sm fw-medium text-secondary-light">
            Branch Context:
          </span>
          <select
            className="form-select form-select-sm w-auto"
            value={selectedBranch}
            onChange={(e) => setSelectedBranch(e.target.value)}
          >
            <option value="all">All Accessible Branches</option>
            {branches.map((b) => (
              <option key={b.id} value={b.id}>
                {b.name}
              </option>
            ))}
          </select>
        </div>
      </div>

      <div className="row gy-4">
        {/* MIR Report */}
        <ReportCard
          title="Member Information (MIR)"
          description="Complete directory of members with current plan details, expiry dates, and profile info."
          icon="solar:users-group-two-rounded-bold"
          isLoading={loadingStates["mir"]}
          onDownload={() =>
            handleDownload("mir", { memberType: "all", status: "all" })
          }
        >
          <div className="d-flex gap-2">
            {/* Additional MIR filters could go here */}
          </div>
        </ReportCard>

        {/* Collection Report */}
        <ReportCard
          title="Financial Collection"
          description="Detailed revenue report based on actual payments received. Includes method breakdown."
          icon="solar:dollar-minimalistic-bold"
          isLoading={loadingStates["collection"]}
          onDownload={() =>
            handleDownload("collection", {
              startDate: dateRange.start,
              endDate: dateRange.end,
            })
          }
        >
          <div className="d-flex flex-column gap-2 mb-2">
            <label className="text-xs fw-semibold">Date Range</label>
            <div className="d-flex gap-2">
              <input
                type="date"
                className="form-control form-control-sm"
                value={dateRange.start}
                onChange={(e) =>
                  setDateRange((prev) => ({ ...prev, start: e.target.value }))
                }
              />
              <input
                type="date"
                className="form-control form-control-sm"
                value={dateRange.end}
                onChange={(e) =>
                  setDateRange((prev) => ({ ...prev, end: e.target.value }))
                }
              />
            </div>
          </div>
        </ReportCard>

        {/* Inactive Members */}
        <ReportCard
          title="Inactive / Cancelled"
          description="Members who have been deactivated or have cancelled subscriptions. Time based on last status change."
          icon="solar:user-block-bold"
          isLoading={loadingStates["inactive"]}
          onDownload={() =>
            handleDownload("inactive", {
              startDate: dateRange.start,
              endDate: dateRange.end,
            })
          }
        >
          <p className="text-xs text-warning-600 mb-2">
            * Note: 'Date Deleted' reflects the last status update timestamp.
          </p>
          <div className="d-flex flex-column gap-2">
            <div className="d-flex gap-2">
              <input
                type="date"
                className="form-control form-control-sm"
                value={dateRange.start}
                onChange={(e) =>
                  setDateRange((prev) => ({ ...prev, start: e.target.value }))
                }
              />
              <input
                type="date"
                className="form-control form-control-sm"
                value={dateRange.end}
                onChange={(e) =>
                  setDateRange((prev) => ({ ...prev, end: e.target.value }))
                }
              />
            </div>
          </div>
        </ReportCard>

        {/* Expiring Subscriptions */}
        <ReportCard
          title="Expiring Subscriptions"
          description="Active memberships expiring within the next 30 days. Bucketized by 0-7, 8-15, 16-30 days."
          icon="solar:clock-circle-bold"
          isLoading={loadingStates["expiring"]}
          onDownload={() => handleDownload("expiring", { days: 30 })}
        >
          <div className="badge bg-info-100 text-info-600 mb-2">
            Lookahead: 30 Days
          </div>
        </ReportCard>

        {/* Attendance Summary */}
        <ReportCard
          title="Attendance Summary"
          description="Unique daily visits per member. Useful for analyzing footfall trends."
          icon="solar:calendar-check-bold"
          isLoading={loadingStates["attendance"]}
          onDownload={() =>
            handleDownload("attendance", {
              startDate: dateRange.start,
              endDate: dateRange.end,
            })
          }
        >
          <div className="d-flex flex-column gap-2">
            <label className="text-xs fw-semibold">Reporting Period</label>
            <div className="d-flex gap-2">
              <input
                type="date"
                className="form-control form-control-sm"
                value={dateRange.start}
                onChange={(e) =>
                  setDateRange((prev) => ({ ...prev, start: e.target.value }))
                }
              />
              <input
                type="date"
                className="form-control form-control-sm"
                value={dateRange.end}
                onChange={(e) =>
                  setDateRange((prev) => ({ ...prev, end: e.target.value }))
                }
              />
            </div>
          </div>
        </ReportCard>
      </div>
    </div>
  );
};

export default Reports;
