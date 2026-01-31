import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import dashboardService from "../../api/dashboardService";
import { toast } from "react-hot-toast";
import * as XLSX from "xlsx";

const DashboardAnalytics = () => {
  const { type } = useParams();
  const navigate = useNavigate();
  const [loading, setLoading] = useState(true);
  const [data, setData] = useState([]);
  const [heading, setHeading] = useState("Analytics Detail");

  useEffect(() => {
    fetchAnalytics();
    setHeading(formatHeading(type));
  }, [type]);

  const fetchAnalytics = async () => {
    try {
      setLoading(true);
      const response = await dashboardService.getAnalyticsDetail(type);
      if (response.success) {
        setData(response.data);
      }
    } catch (err) {
      console.error(err);
      toast.error("Failed to load analytics data");
    } finally {
      setLoading(false);
    }
  };

  const formatHeading = (slug) => {
    if (!slug) return "Analytics";
    return slug
      .split("_")
      .map((word) => word.charAt(0).toUpperCase() + word.slice(1))
      .join(" ");
  };

  const exportToExcel = () => {
    if (!data || data.length === 0) {
      toast.error("No data to export");
      return;
    }

    const worksheet = XLSX.utils.json_to_sheet(flattenData(data));
    const workbook = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(workbook, worksheet, "Analytics");
    XLSX.writeFile(
      workbook,
      `${type}_export_${new Date().toISOString().split("T")[0]}.xlsx`,
    );
  };

  const flattenData = (rawData) => {
    // Flatten nested objects for table/excel
    return rawData.map((item) => {
      const flat = {};
      for (const key in item) {
        if (
          typeof item[key] === "object" &&
          item[key] !== null &&
          !Array.isArray(item[key])
        ) {
          // Check simple nested objects (like user in payments)
          for (const subKey in item[key]) {
            // 2nd level
            if (
              typeof item[key][subKey] === "object" &&
              item[key][subKey] !== null
            ) {
              for (const deepKey in item[key][subKey]) {
                flat[`${key}_${subKey}_${deepKey}`] =
                  item[key][subKey][deepKey];
              }
            } else {
              flat[`${key}_${subKey}`] = item[key][subKey];
            }
          }
        } else if (Array.isArray(item[key])) {
          // Arrays join
          flat[key] = item[key].length;
        } else {
          flat[key] = item[key];
        }
      }
      return flat;
    });
  };

  // Columns config
  const getColumns = () => {
    switch (type) {
      case "active_members":
      case "registered_today":
        return [
          {
            label: "Name",
            key: "name",
            render: (r) => `${r.first_name} ${r.last_name || ""}`,
          },
          { label: "Phone", key: "phone" },
          { label: "Email", key: "email" },
          { label: "Type", key: "member_type" },
          {
            label: "Joined",
            key: "created_at",
            render: (r) => new Date(r.created_at).toLocaleDateString(),
          },
        ];
      case "expiring_today":
      case "monthly_renewals":
        return [
          {
            label: "Name",
            key: "user",
            render: (r) =>
              r.users
                ? `${r.users.first_name} ${r.users.last_name || ""}`
                : "-",
          },
          {
            label: "Phone",
            key: "phone",
            render: (r) => r.users?.phone || "-",
          },
          {
            label: "Package",
            key: "package",
            render: (r) => r.packages?.name || "-",
          },
          {
            label: "Expiry Date",
            key: "end_date",
            render: (r) => new Date(r.end_date).toLocaleDateString(),
          },
        ];
      case "today_revenue":
      case "week_revenue":
        return [
          {
            label: "Date",
            key: "paid_at",
            render: (r) => new Date(r.paid_at).toLocaleString(),
          },
          { label: "Amount", key: "amount" },
          {
            label: "Member",
            key: "member",
            render: (r) =>
              r.invoices?.users
                ? `${r.invoices.users.first_name} ${r.invoices.users.last_name || ""}`
                : "-",
          },
          {
            label: "Invoice #",
            key: "invoice",
            render: (r) => r.invoices?.invoice_number || "-",
          },
          {
            label: "Plan",
            key: "plan",
            render: (r) =>
              r.invoices?.subscriptions?.packages?.name || "Manual",
          },
        ];
      case "checkins_today":
        return [
          {
            label: "Name",
            key: "name",
            render: (r) =>
              r.users
                ? `${r.users.first_name} ${r.users.last_name || ""}`
                : "-",
          },
          {
            label: "Branch",
            key: "branch",
            render: (r) =>
              r.users?.user_branches?.[0]?.gym_branches?.name || "-",
          },
          {
            label: "Punch Time",
            key: "punch_time",
            render: (r) => new Date(r.punch_time).toLocaleTimeString(),
          },
          {
            label: "Type",
            key: "member_type",
            render: (r) => r.users?.member_type || "-",
          },
        ];
      default:
        return [{ label: "Data", key: "id" }]; // Fallback
    }
  };

  const columns = getColumns();

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <div className="d-flex align-items-center gap-2">
          <button
            className="btn btn-outline-secondary btn-sm"
            onClick={() => navigate("/dashboard")}
          >
            <Icon icon="solar:arrow-left-outline" /> Back
          </button>
          <h6 className="fw-semibold mb-0">{heading}</h6>
        </div>
        <button
          className="btn btn-success d-flex align-items-center gap-2"
          onClick={exportToExcel}
        >
          <Icon icon="solar:file-download-bold" /> Export Excel
        </button>
      </div>

      <div className="card h-100 p-0 section-bg">
        <div className="card-body p-0">
          <div className="table-responsive">
            <table className="table align-middle text-nowrap table-hover mb-0">
              <thead>
                <tr>
                  {columns.map((col, idx) => (
                    <th
                      key={idx}
                      className="bg-transparent border-bottom px-3 py-3 font-weight-bold text-secondary-light"
                    >
                      {col.label}
                    </th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {loading && (
                  <tr>
                    <td colSpan={columns.length} className="text-center py-5">
                      Loading...
                    </td>
                  </tr>
                )}
                {!loading && data.length === 0 && (
                  <tr>
                    <td
                      colSpan={columns.length}
                      className="text-center py-5 text-secondary-light"
                    >
                      No records found
                    </td>
                  </tr>
                )}
                {!loading &&
                  data.map((row, idx) => (
                    <tr key={row.id || idx}>
                      {columns.map((col, cIdx) => (
                        <td key={cIdx} className="px-3 py-3 border-bottom-0">
                          {col.render ? col.render(row) : row[col.key]}
                        </td>
                      ))}
                    </tr>
                  ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
    </div>
  );
};

export default DashboardAnalytics;
