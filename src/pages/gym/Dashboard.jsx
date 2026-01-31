import React, { useState, useEffect } from "react";
import { useAuth } from "../../context/AuthContext";
import { useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import dashboardService from "../../api/dashboardService";
import ReactApexChart from "react-apexcharts";
import StatsCard from "../../components/StatsCard";

const GymDashboard = () => {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [loading, setLoading] = useState(true);
  const [stats, setStats] = useState(null);
  const [error, setError] = useState("");
  const [revenueTimeRange, setRevenueTimeRange] = useState("week");

  useEffect(() => {
    // Redirect members to their attendance page
    if (user?.roles?.includes("member")) {
      navigate("/my-attendance");
      return;
    }
    fetchStats();
  }, [user]);

  const fetchStats = async (timeRange = revenueTimeRange) => {
    try {
      setLoading(true);
      const response = await dashboardService.getStats(timeRange);
      if (response.success) {
        setStats(response.data);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to fetch statistics");
    } finally {
      setLoading(false);
    }
  };

  const handleTimeRangeChange = (e) => {
    const newRange = e.target.value;
    setRevenueTimeRange(newRange);
    fetchStats(newRange);
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: "INR",
      minimumFractionDigits: 0,
    }).format(amount);
  };

  const formatDate = (dateString, includeYear = true) => {
    if (!dateString) return "-";
    const options = { month: "short", day: "numeric" };
    if (includeYear) options.year = "numeric";
    return new Date(dateString).toLocaleDateString("en-IN", options);
  };

  // --- Charts Configuration ---

  // 1. Collection vs Expenses
  const collectionVsExpensesOptions = {
    chart: { type: "bar", toolbar: { show: false } },
    plotOptions: {
      bar: { horizontal: false, columnWidth: "55%", borderRadius: 4 },
    },
    dataLabels: { enabled: false },
    stroke: { show: true, width: 2, colors: ["transparent"] },
    xaxis: {
      categories:
        stats?.revenue?.trend?.map((t) => formatDate(t.date, false)) || [],
    },
    yaxis: { title: { text: "Amount (₹)" } },
    fill: { opacity: 1 },
    colors: ["#28a745", "#dc3545"], // Green for Collection, Red for Expenses
    tooltip: {
      y: { formatter: (val) => formatCurrency(val) },
    },
  };

  const collectionVsExpensesSeries = [
    {
      name: "Collection",
      data: stats?.revenue?.trend?.map((t) => t.revenue) || [],
    },
    {
      name: "Expenses",
      data: stats?.extra?.expensesTrend?.map((t) => t.amount) || [],
    },
  ];

  // 2. New Memberships Chart
  const membershipOptions = {
    chart: { type: "area", toolbar: { show: false }, zoom: { enabled: false } },
    dataLabels: { enabled: true },
    stroke: { curve: "smooth", width: 2 },
    xaxis: {
      type: "category",
      categories: ["Week 1", "Week 2", "Week 3", "Week 4"],
    }, // Placeholder as we lack daily new member trend in controller
    colors: ["#6f42c1"],
    fill: {
      type: "gradient",
      gradient: {
        shadeIntensity: 1,
        opacityFrom: 0.7,
        opacityTo: 0.9,
        stops: [0, 90, 100],
      },
    },
  };

  // Mock data for new membership curve as detailed trend wasn't fetched
  const membershipSeries = [
    {
      name: "New Members",
      data: stats?.members?.trend || [],
    },
  ];

  if (loading) {
    return (
      <div className="text-center py-5">
        <div className="spinner-border text-primary" role="status">
          <span className="visually-hidden">Loading...</span>
        </div>
      </div>
    );
  }

  return (
    <div className="dashboard-main-body">
      {/* Header */}
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <div>
          <h6 className="fw-semibold mb-0">Dashboard</h6>
          <p className="text-secondary-light mb-0">
            Welcome back, {user?.firstName}!
          </p>
        </div>
        <div>
          <button
            className="btn btn-primary d-flex align-items-center gap-2"
            onClick={() => navigate("/members/register")}
          >
            <Icon icon="solar:user-plus-bold" /> Register Member
          </button>
        </div>
      </div>

      {error && <div className="alert alert-danger">{error}</div>}

      {/* --- 1. Summary Cards (8 Grid) --- */}
      <div className="row g-3 mb-24">
        {/* Row 1 */}
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Total Active Members"
            value={stats?.members?.active || 0}
            percentage={`+${stats?.members?.newThisMonth || 0}`}
            trendText="Currently enrolled members"
            trend="up"
            icon="solar:users-group-rounded-bold"
            iconColor="bg-info"
            onClick={() => navigate("/dashboard/analytics/active_members")}
            className="cursor-pointer"
          />
        </div>
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Today's Check-Ins"
            value={stats?.extra?.memberPresentCount || 0}
            trendText="Present today"
            trend="up"
            icon="solar:user-check-bold"
            iconColor="bg-success"
            onClick={() => navigate("/dashboard/analytics/checkins_today")}
            className="cursor-pointer"
          />
        </div>
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Members Registered Today"
            value={stats?.members?.registeredToday || 0}
            trendText="Joined today"
            trend="up"
            icon="solar:user-plus-bold"
            iconColor="bg-primary"
            onClick={() => navigate("/dashboard/analytics/registered_today")}
            className="cursor-pointer"
          />
        </div>
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Plans Expiring Today"
            value={stats?.extra?.todayExpiryCount || 0}
            trendText="Memberships ending today"
            trend="neutral"
            icon="solar:calendar-date-bold"
            iconColor="bg-warning"
            onClick={() => navigate("/dashboard/analytics/expiring_today")}
            className="cursor-pointer"
          />
        </div>
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Today's Revenue"
            value={formatCurrency(stats?.extra?.todayCollection || 0)}
            trendText="Amount collected today"
            trend="up"
            icon="solar:wallet-bold"
            iconColor="bg-success"
            onClick={() => navigate("/dashboard/analytics/today_revenue")}
            className="cursor-pointer"
          />
        </div>
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="This Week's Revenue"
            value={formatCurrency(stats?.extra?.weekCollection || 0)}
            trendText="Total collected this week"
            trend="up"
            icon="solar:wad-of-money-bold"
            iconColor="bg-primary"
            onClick={() => navigate("/dashboard/analytics/week_revenue")}
            className="cursor-pointer"
          />
        </div>

        {/* Row 2 */}

        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Renewals Due Today"
            value={stats?.extra?.todayExpiryCount || 0}
            trendText="Members requiring renewal today"
            trend="neutral"
            icon="solar:refresh-circle-bold"
            iconColor="bg-warning"
            onClick={() => navigate("/dashboard/analytics/expiring_today")} // Reuse expiring today or make new for renewals due
            className="cursor-pointer"
          />
        </div>
        <div className="col-12 col-sm-6 col-lg-3">
          <StatsCard
            title="Monthly Renewals"
            value={stats?.extra?.monthExpiryCount || 0}
            trendText="Due this month"
            trend="neutral"
            icon="solar:calendar-mark-bold"
            iconColor="bg-info"
            onClick={() => navigate("/dashboard/analytics/monthly_renewals")}
            className="cursor-pointer"
          />
        </div>
      </div>

      {/* --- 2. Charts Section --- */}
      <div className="row g-3 mb-24">
        {/* Revenue Analytics */}
        <div className="col-lg-8">
          <div className="card h-100">
            <div className="dashboard-card-header">
              <h6 className="text-lg mb-0 text-xl fw-bold">
                Revenue Analytics
              </h6>
              <select
                className="form-select form-select-sm w-auto bg-base border-0 fw-semibold text-secondary-light"
                value={revenueTimeRange}
                onChange={handleTimeRangeChange}
              >
                <option value="today">Today</option>
                <option value="week">This Week</option>
                <option value="month">This Month</option>
                <option value="year">This Year</option>
              </select>
            </div>
            <div className="card-body p-4">
              {!stats?.revenue?.trend ||
              stats.revenue.trend.every((t) => t.revenue === 0) ? (
                <div className="d-flex flex-column align-items-center justify-content-center h-100 py-5 opacity-50">
                  <Icon
                    icon="solar:graph-new-bold"
                    className="text-6xl text-secondary-light mb-2"
                    width="64"
                  />
                  <p className="text-secondary-light text-lg">
                    No revenue data available for this week
                  </p>
                </div>
              ) : (
                <ReactApexChart
                  options={{
                    chart: {
                      type: "area",
                      toolbar: { show: false },
                      zoom: { enabled: false },
                    },
                    dataLabels: { enabled: true },
                    stroke: { curve: "smooth", width: 2 },
                    xaxis: {
                      categories:
                        stats?.revenue?.trend?.map((t) =>
                          revenueTimeRange === "today" ||
                          revenueTimeRange === "year"
                            ? t.date
                            : formatDate(t.date, false),
                        ) || [],
                      labels: {
                        style: {
                          colors: "var(--text-secondary-light)",
                          fontSize: "13px",
                        },
                      },
                    },
                    yaxis: {
                      title: {
                        text: "Amount (₹)",
                        style: { color: "var(--text-secondary-light)" },
                      },
                      labels: {
                        style: {
                          colors: "var(--text-secondary-light)",
                          fontSize: "13px",
                        },
                      },
                    },
                    fill: {
                      type: "gradient",
                      gradient: {
                        shadeIntensity: 1,
                        opacityFrom: 0.7,
                        opacityTo: 0.9,
                        stops: [0, 90, 100],
                      },
                    },
                    colors: ["#6f42c1"],
                    grid: { borderColor: "var(--border-color)" },
                    tooltip: { y: { formatter: (val) => formatCurrency(val) } },
                  }}
                  series={[
                    {
                      name: "Revenue",
                      data: stats?.revenue?.trend?.map((t) => t.revenue) || [],
                    },
                  ]}
                  type="area"
                  height={320}
                />
              )}
            </div>
          </div>
        </div>

        {/* New Memberships */}
        <div className="col-lg-4">
          <div className="card h-100">
            <div className="dashboard-card-header">
              <h6 className="text-lg mb-0 text-xl fw-bold">New Memberships</h6>
            </div>
            <div className="card-body p-4">
              {!stats?.members?.newThisMonth &&
              stats?.members?.newThisMonth !== 0 ? (
                <div className="d-flex flex-column align-items-center justify-content-center h-100 py-5 opacity-50">
                  <Icon
                    icon="solar:users-group-rounded-bold"
                    className="text-6xl text-secondary-light mb-2"
                    width="64"
                  />
                  <p className="text-secondary-light text-lg">
                    No new memberships
                  </p>
                </div>
              ) : (
                <ReactApexChart
                  options={membershipOptions}
                  series={membershipSeries}
                  type="area"
                  height={320}
                />
              )}
            </div>
          </div>
        </div>
      </div>

      {/* --- 3. Widgtes & Lists --- */}
      <div className="row g-3">
        {/* Membership Expiries / Overdues */}
        <div className="col-lg-6">
          <div className="card h-100">
            <div className="dashboard-card-header">
              <h6 className="text-lg mb-0 d-flex align-items-center gap-2 text-xl fw-bold">
                <Icon
                  icon="solar:clipboard-list-bold"
                  className="text-primary-600 text-2xl"
                />
                Membership Expiries
              </h6>
              <small className="text-primary-600 fw-semibold cursor-pointer text-md">
                View All
              </small>
            </div>
            <div className="card-body p-0">
              <ul className="list-group list-group-flush">
                {stats?.extra?.upcomingExpiries?.length > 0 ? (
                  stats.extra.upcomingExpiries.map((user) => (
                    <li
                      key={user.id + user.package_name} // Unique key composite
                      className="list-group-item d-flex align-items-center gap-3 px-24 py-16 border-bottom-0"
                    >
                      <div className="flex-shrink-0 w-48-px h-48-px rounded-circle overflow-hidden">
                        <img
                          src={
                            user.profile_photo_url
                              ? `${import.meta.env.VITE_API_BASE_URL.replace(
                                  /\/api\/?$/,
                                  "",
                                )}${user.profile_photo_url?.replace(
                                  /^\/api/,
                                  "",
                                )}`
                              : `https://ui-avatars.com/api/?name=${user.first_name}+${user.last_name}`
                          }
                          alt="user"
                          className="w-100 h-100 object-fit-cover"
                        />
                      </div>
                      <div className="flex-grow-1">
                        <h6 className="text-md fw-semibold mb-1">
                          {user.first_name} {user.last_name}
                        </h6>
                        <small className="text-secondary-light text-sm">
                          {user.package_name} • Expires:{" "}
                          {formatDate(user.expiry_date)}
                        </small>
                      </div>
                      <Icon
                        icon="solar:clipboard-remove-bold"
                        className="text-danger-500 text-2xl"
                      />
                    </li>
                  ))
                ) : (
                  <div className="d-flex flex-column align-items-center justify-content-center py-5 text-center min-vh-25">
                    <div className="bg-base-50 rounded-circle p-4 mb-4">
                      <Icon
                        icon="solar:clipboard-check-bold"
                        className="text-5xl text-secondary-light"
                        width="48"
                      />
                    </div>
                    <h5 className="text-xl fw-bold mb-2">
                      No membership expiry soon
                    </h5>
                    <p className="text-secondary-light text-md">
                      Great! No memberships expiring in next 5 days.
                    </p>
                  </div>
                )}
              </ul>
            </div>
          </div>
        </div>

        {/* Birthdays & Anniversaries */}
        <div className="col-lg-6">
          <div className="card h-100">
            <div className="dashboard-card-header">
              <h6 className="text-lg mb-0 d-flex align-items-center gap-2 text-xl fw-bold">
                <Icon
                  icon="solar:cake-bold"
                  className="text-warning-600 text-2xl"
                />
                Birthdays
              </h6>
            </div>
            <div className="card-body p-0">
              <ul className="list-group list-group-flush">
                {stats?.extra?.upcomingBirthdays?.length > 0 ? (
                  stats.extra.upcomingBirthdays.map((user) => (
                    <li
                      key={user.id}
                      className="list-group-item d-flex align-items-center gap-3 px-24 py-16 border-bottom-0"
                    >
                      <div className="flex-shrink-0 w-48-px h-48-px rounded-circle overflow-hidden">
                        <img
                          src={
                            user.profile_photo_url
                              ? `${import.meta.env.VITE_API_BASE_URL.replace(
                                  /\/api\/?$/,
                                  "",
                                )}${user.profile_photo_url?.replace(
                                  /^\/api/,
                                  "",
                                )}`
                              : `https://ui-avatars.com/api/?name=${user.first_name}+${user.last_name}`
                          }
                          alt="user"
                          className="w-100 h-100 object-fit-cover"
                        />
                      </div>
                      <div className="flex-grow-1">
                        <h6 className="text-md fw-semibold mb-1">
                          {user.first_name} {user.last_name}
                        </h6>
                        <small className="text-secondary-light text-sm">
                          Birthday: {formatDate(user.dob)}
                        </small>
                      </div>
                      <Icon
                        icon="solar:gift-bold"
                        className="text-warning-500 text-2xl"
                      />
                    </li>
                  ))
                ) : (
                  <div className="d-flex flex-column align-items-center justify-content-center py-5 min-vh-25">
                    <Icon
                      icon="solar:confetti-minimalistic-bold"
                      className="text-5xl text-secondary-light mb-3"
                      width="48"
                    />
                    <p className="text-secondary-light text-md">
                      No upcoming birthdays this week
                    </p>
                  </div>
                )}
              </ul>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default GymDashboard;
