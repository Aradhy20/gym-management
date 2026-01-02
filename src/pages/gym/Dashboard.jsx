import React, { useState, useEffect } from "react";
import { useAuth } from "../../context/AuthContext";
import { useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import dashboardService from "../../api/dashboardService";

const GymDashboard = () => {
  const { user } = useAuth();
  const navigate = useNavigate();
  const [loading, setLoading] = useState(true);
  const [stats, setStats] = useState(null);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchStats();
  }, []);

  const fetchStats = async () => {
    try {
      setLoading(true);
      const response = await dashboardService.getStats();
      if (response.success) {
        setStats(response.data);
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to fetch statistics");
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

  const formatDate = (dateString) => {
    return new Date(dateString).toLocaleDateString("en-IN", {
      month: "short",
      day: "numeric",
      time: "short",
    });
  };

  return (
    <div className="dashboard-main-body">
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Dashboard</h6>
        <ul className="d-flex align-items-center gap-2">
          <li className="fw-medium">
            <a
              href="/"
              className="d-flex align-items-center gap-1 hover-text-primary"
            >
              <Icon
                icon="solar:home-smile-angle-outline"
                className="icon text-lg"
              />
              Dashboard
            </a>
          </li>
        </ul>
      </div>

      {/* Welcome Card */}
      <div className="card h-100 p-0 radius-12 overflow-hidden mb-24">
        <div className="card-body p-40">
          <div className="row gy-4">
            <div className="col-lg-6">
              <h4 className="mb-2">
                Welcome back, {user?.firstName} {user?.lastName}! 👋
              </h4>
              <p className="text-secondary-light mb-0">
                Here's what's happening with your gym today
              </p>
              <div className="mt-20">
                <div className="d-flex align-items-center gap-2 mb-2">
                  <span className="w-8-px h-8-px bg-success-600 rounded-circle"></span>
                  <span className="text-secondary-light fw-medium">
                    Role:{" "}
                    <span className="text-primary-light fw-semibold">
                      {user?.role?.replace("_", " ").toUpperCase()}
                    </span>
                  </span>
                </div>
                {(user?.branchName || user?.homeBranchId) && (
                  <div className="d-flex align-items-center gap-2">
                    <span className="w-8-px h-8-px bg-primary-600 rounded-circle"></span>
                    <span className="text-secondary-light fw-medium">
                      Branch:{" "}
                      <span className="text-primary-light fw-semibold">
                        {user.branchName || user.homeBranchId}
                      </span>
                    </span>
                  </div>
                )}
              </div>
            </div>
            <div className="col-lg-6">
              <img
                src="/assets/images/auth/auth-img.png"
                alt="Gym Dashboard"
                className="w-100 h-100 object-fit-cover"
              />
            </div>
          </div>
        </div>
      </div>

      {error && (
        <div className="alert alert-danger mb-24" role="alert">
          {error}
        </div>
      )}

      {/* Statistics Cards */}
      {loading ? (
        <div className="text-center py-5">
          <div className="spinner-border text-primary" role="status">
            <span className="visually-hidden">Loading...</span>
          </div>
        </div>
      ) : (
        <>
          <div className="row row-cols-xxxl-5 row-cols-lg-3 row-cols-sm-2 row-cols-1 gy-4">
            <div className="col">
              <div className="card shadow-none border bg-gradient-start-1 h-100">
                <div className="card-body p-20">
                  <div className="d-flex flex-wrap align-items-center justify-content-between gap-3">
                    <div>
                      <p className="fw-medium text-primary-light mb-1">
                        Total Members
                      </p>
                      <h6 className="mb-0">{stats?.members?.total || 0}</h6>
                      <small className="text-secondary-light">
                        {stats?.members?.active || 0} active
                      </small>
                    </div>
                    <div className="w-50-px h-50-px bg-cyan rounded-circle d-flex justify-content-center align-items-center">
                      <Icon
                        icon="gridicons:multiple-users"
                        className="text-white text-2xl mb-0"
                      />
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="col">
              <div className="card shadow-none border bg-gradient-start-2 h-100">
                <div className="card-body p-20">
                  <div className="d-flex flex-wrap align-items-center justify-content-between gap-3">
                    <div>
                      <p className="fw-medium text-primary-light mb-1">
                        Active Subscriptions
                      </p>
                      <h6 className="mb-0">
                        {stats?.subscriptions?.active || 0}
                      </h6>
                      <small className="text-secondary-light">
                        {stats?.subscriptions?.expiringSoon || 0} expiring soon
                      </small>
                    </div>
                    <div className="w-50-px h-50-px bg-purple rounded-circle d-flex justify-content-center align-items-center">
                      <Icon
                        icon="fa-solid:user-check"
                        className="text-white text-2xl mb-0"
                      />
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <div className="col">
              <div className="card shadow-none border bg-gradient-start-3 h-100">
                <div className="card-body p-20">
                  <div className="d-flex flex-wrap align-items-center justify-content-between gap-3">
                    <div>
                      <p className="fw-medium text-primary-light mb-1">
                        New Members
                      </p>
                      <h6 className="mb-0">
                        {stats?.members?.newThisMonth || 0}
                      </h6>
                      <small className="text-secondary-light">This month</small>
                    </div>
                    <div className="w-50-px h-50-px bg-info rounded-circle d-flex justify-content-center align-items-center">
                      <Icon
                        icon="solar:user-plus-bold"
                        className="text-white text-2xl mb-0"
                      />
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {user?.role === "super_admin" && (
              <div className="col">
                <div className="card shadow-none border bg-gradient-start-4 h-100">
                  <div className="card-body p-20">
                    <div className="d-flex flex-wrap align-items-center justify-content-between gap-3">
                      <div>
                        <p className="fw-medium text-primary-light mb-1">
                          Revenue (This Month)
                        </p>
                        <h6 className="mb-0">
                          {formatCurrency(stats?.revenue?.thisMonth || 0)}
                        </h6>
                        <small className="text-secondary-light">
                          Today: {formatCurrency(stats?.revenue?.today || 0)}
                        </small>
                      </div>
                      <div className="w-50-px h-50-px bg-success-main rounded-circle d-flex justify-content-center align-items-center">
                        <Icon
                          icon="solar:wallet-bold"
                          className="text-white text-2xl mb-0"
                        />
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            )}

            <div className="col">
              <div className="card shadow-none border bg-gradient-start-5 h-100">
                <div className="card-body p-20">
                  <div className="d-flex flex-wrap align-items-center justify-content-between gap-3">
                    <div>
                      <p className="fw-medium text-primary-light mb-1">
                        Packages
                      </p>
                      <h6 className="mb-0">{stats?.packages?.length || 0}</h6>
                      <small className="text-secondary-light">Active</small>
                    </div>
                    <div className="w-50-px h-50-px bg-red rounded-circle d-flex justify-content-center align-items-center">
                      <Icon
                        icon="fluent:box-multiple-24-filled"
                        className="text-white text-2xl mb-0"
                      />
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          {/* Charts and Activities */}
          <div className="row gy-4 mt-1">
            {/* Member Distribution */}
            <div className="col-lg-6">
              <div className="card h-100">
                <div className="card-header border-bottom bg-base py-16 px-24">
                  <h6 className="text-lg mb-0">Member Distribution</h6>
                </div>
                <div className="card-body p-24">
                  <div className="mb-3">
                    <div className="d-flex justify-content-between mb-2">
                      <span>Students</span>
                      <span className="fw-semibold">
                        {stats?.members?.byType?.Student || 0}
                      </span>
                    </div>
                    <div className="progress">
                      <div
                        className="progress-bar bg-primary-600"
                        style={{
                          width: `${
                            ((stats?.members?.byType?.Student || 0) /
                              (stats?.members?.total || 1)) *
                            100
                          }%`,
                        }}
                      ></div>
                    </div>
                  </div>
                  <div className="mb-3">
                    <div className="d-flex justify-content-between mb-2">
                      <span>Employees</span>
                      <span className="fw-semibold">
                        {stats?.members?.byType?.Employee || 0}
                      </span>
                    </div>
                    <div className="progress">
                      <div
                        className="progress-bar bg-success-600"
                        style={{
                          width: `${
                            ((stats?.members?.byType?.Employee || 0) /
                              (stats?.members?.total || 1)) *
                            100
                          }%`,
                        }}
                      ></div>
                    </div>
                  </div>
                  <div>
                    <div className="d-flex justify-content-between mb-2">
                      <span>Relatives</span>
                      <span className="fw-semibold">
                        {stats?.members?.byType?.Relative || 0}
                      </span>
                    </div>
                    <div className="progress">
                      <div
                        className="progress-bar bg-info-600"
                        style={{
                          width: `${
                            ((stats?.members?.byType?.Relative || 0) /
                              (stats?.members?.total || 1)) *
                            100
                          }%`,
                        }}
                      ></div>
                    </div>
                  </div>
                </div>
              </div>
            </div>

            {/* Recent Activities */}
            <div className="col-lg-6">
              <div className="card h-100">
                <div className="card-header border-bottom bg-base py-16 px-24">
                  <h6 className="text-lg mb-0">Recent Activities</h6>
                </div>
                <div className="card-body p-24">
                  {stats?.recentActivities?.length > 0 ? (
                    <div className="max-h-360-px overflow-y-auto scroll-sm">
                      {stats.recentActivities.map((activity, index) => (
                        <div
                          key={activity.id}
                          className={`d-flex align-items-start gap-3 ${
                            index !== stats.recentActivities.length - 1
                              ? "mb-3 pb-3 border-bottom"
                              : ""
                          }`}
                        >
                          <div className="w-40-px h-40-px rounded-circle bg-success-100 d-flex align-items-center justify-content-center flex-shrink-0">
                            <Icon
                              icon="solar:user-plus-bold"
                              className="text-success-600"
                            />
                          </div>
                          <div className="flex-grow-1">
                            <p className="mb-1 fw-medium">
                              {activity.description}
                            </p>
                            <small className="text-secondary-light">
                              {formatDate(activity.timestamp)}
                            </small>
                          </div>
                        </div>
                      ))}
                    </div>
                  ) : (
                    <p className="text-secondary-light text-center">
                      No recent activities
                    </p>
                  )}
                </div>
              </div>
            </div>
          </div>
        </>
      )}

      {/* Quick Actions */}
      <div className="row gy-4 mt-1">
        <div className="col-lg-12">
          <div className="card">
            <div className="card-header">
              <h6 className="card-title mb-0">Quick Actions</h6>
            </div>
            <div className="card-body">
              <div className="row g-3">
                <div className="col-md-3">
                  <button
                    className="btn btn-outline-primary w-100 d-flex align-items-center justify-content-center gap-2"
                    onClick={() => navigate("/members/register")}
                  >
                    <Icon icon="solar:user-plus-bold" />
                    Register Member
                  </button>
                </div>
                <div className="col-md-3">
                  <button className="btn btn-outline-success w-100 d-flex align-items-center justify-content-center gap-2">
                    <Icon icon="solar:card-bold" />
                    New Subscription
                  </button>
                </div>
                <div className="col-md-3">
                  <button
                    className="btn btn-outline-info w-100 d-flex align-items-center justify-content-center gap-2"
                    onClick={() => navigate("/members")}
                  >
                    <Icon icon="gridicons:multiple-users" />
                    View Members
                  </button>
                </div>
                <div className="col-md-3">
                  <button className="btn btn-outline-warning w-100 d-flex align-items-center justify-content-center gap-2">
                    <Icon icon="solar:settings-bold" />
                    Settings
                  </button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default GymDashboard;
