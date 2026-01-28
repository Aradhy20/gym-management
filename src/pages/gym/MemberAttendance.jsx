import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import attendanceService from "../../api/attendanceService";
import { useAuth } from "../../context/AuthContext";

const MemberAttendance = () => {
  const { user } = useAuth();
  const [loading, setLoading] = useState(false);
  const [attendanceData, setAttendanceData] = useState([]);
  const [meta, setMeta] = useState({
    totalDays: 0,
    totalPunches: 0,
    page: 1,
    limit: 31,
    totalPages: 0,
  });

  // Filters
  const [viewType, setViewType] = useState("month"); // day, week, month
  const [selectedDate, setSelectedDate] = useState(new Date());

  useEffect(() => {
    fetchAttendance();
  }, [viewType, selectedDate]);

  const fetchAttendance = async () => {
    setLoading(true);
    try {
      const params = {
        type: viewType,
      };

      if (viewType === "day" || viewType === "week") {
        params.date = selectedDate.toISOString().split("T")[0];
      } else {
        params.month = selectedDate.getMonth() + 1;
        params.year = selectedDate.getFullYear();
      }

      const response = await attendanceService.getMemberAttendance(
        user.id,
        params,
      );

      if (response.success) {
        setAttendanceData(response.data || []);
        setMeta(response.meta || {});
      }
    } catch (error) {
      toast.error(error || "Failed to fetch attendance");
    } finally {
      setLoading(false);
    }
  };

  const calculateDuration = (firstPunch, lastPunch) => {
    if (!firstPunch || !lastPunch) return "N/A";
    const first = new Date(firstPunch);
    const last = new Date(lastPunch);
    const diffMs = last - first;
    const hours = Math.floor(diffMs / (1000 * 60 * 60));
    const minutes = Math.floor((diffMs % (1000 * 60 * 60)) / (1000 * 60));
    return `${hours}h ${minutes}m`;
  };

  const formatTime = (isoString) => {
    if (!isoString) return "N/A";
    return new Date(isoString).toLocaleTimeString("en-IN", {
      hour: "2-digit",
      minute: "2-digit",
    });
  };

  const formatDate = (dateString) => {
    if (!dateString) return "N/A";
    return new Date(dateString).toLocaleDateString("en-IN", {
      day: "2-digit",
      month: "short",
      year: "numeric",
    });
  };

  const handlePreviousPeriod = () => {
    const newDate = new Date(selectedDate);
    if (viewType === "day") {
      newDate.setDate(newDate.getDate() - 1);
    } else if (viewType === "week") {
      newDate.setDate(newDate.getDate() - 7);
    } else {
      newDate.setMonth(newDate.getMonth() - 1);
    }
    setSelectedDate(newDate);
  };

  const handleNextPeriod = () => {
    const newDate = new Date(selectedDate);
    if (viewType === "day") {
      newDate.setDate(newDate.getDate() + 1);
    } else if (viewType === "week") {
      newDate.setDate(newDate.getDate() + 7);
    } else {
      newDate.setMonth(newDate.getMonth() + 1);
    }
    setSelectedDate(newDate);
  };

  const handleToday = () => {
    setSelectedDate(new Date());
  };

  const avgPunchesPerDay =
    meta.totalDays > 0 ? (meta.totalPunches / meta.totalDays).toFixed(1) : 0;

  return (
    <div className="dashboard-main-body">
      {/* Header */}
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">My Attendance</h6>
        <button
          onClick={handleToday}
          className="btn btn-outline-primary d-flex align-items-center gap-2"
        >
          <Icon icon="solar:calendar-bold" />
          Today
        </button>
      </div>

      {/* View Type Tabs & Date Navigation */}
      <div className="card mb-24">
        <div className="card-body">
          <div className="d-flex flex-wrap align-items-center justify-content-between gap-3">
            {/* View Type Tabs */}
            <div className="btn-group" role="group">
              <button
                type="button"
                className={`btn ${viewType === "day" ? "btn-primary" : "btn-outline-primary"}`}
                onClick={() => setViewType("day")}
              >
                Day
              </button>
              <button
                type="button"
                className={`btn ${viewType === "week" ? "btn-primary" : "btn-outline-primary"}`}
                onClick={() => setViewType("week")}
              >
                Week
              </button>
              <button
                type="button"
                className={`btn ${viewType === "month" ? "btn-primary" : "btn-outline-primary"}`}
                onClick={() => setViewType("month")}
              >
                Month
              </button>
            </div>

            {/* Date Navigation */}
            <div className="d-flex align-items-center gap-2">
              <button
                onClick={handlePreviousPeriod}
                className="btn btn-sm btn-outline-secondary"
              >
                <Icon icon="solar:alt-arrow-left-linear" />
              </button>
              <span className="fw-medium px-3">
                {viewType === "month"
                  ? selectedDate.toLocaleDateString("en-IN", {
                      month: "long",
                      year: "numeric",
                    })
                  : viewType === "week"
                    ? `Week of ${formatDate(selectedDate)}`
                    : formatDate(selectedDate)}
              </span>
              <button
                onClick={handleNextPeriod}
                className="btn btn-sm btn-outline-secondary"
              >
                <Icon icon="solar:alt-arrow-right-linear" />
              </button>
            </div>
          </div>
        </div>
      </div>

      {/* Statistics Cards */}
      <div className="row gy-4 mb-24">
        <div className="col-xxl-4 col-sm-6">
          <div className="card p-3 radius-12 h-100">
            <div className="d-flex align-items-center gap-3">
              <div className="w-48-px h-48-px radius-8 bg-primary-100 d-flex align-items-center justify-content-center">
                <Icon
                  icon="solar:calendar-mark-bold"
                  className="text-primary-600 text-2xl"
                />
              </div>
              <div>
                <span className="mb-1 text-secondary-light d-block">
                  Days Present
                </span>
                <h4 className="mb-0 text-primary-600">{meta.totalDays}</h4>
              </div>
            </div>
          </div>
        </div>

        <div className="col-xxl-4 col-sm-6">
          <div className="card p-3 radius-12 h-100">
            <div className="d-flex align-items-center gap-3">
              <div className="w-48-px h-48-px radius-8 bg-success-100 d-flex align-items-center justify-content-center">
                <Icon
                  icon="solar:hand-shake-bold"
                  className="text-success-600 text-2xl"
                />
              </div>
              <div>
                <span className="mb-1 text-secondary-light d-block">
                  Total Punches
                </span>
                <h4 className="mb-0 text-success-600">{meta.totalPunches}</h4>
              </div>
            </div>
          </div>
        </div>

        <div className="col-xxl-4 col-sm-6">
          <div className="card p-3 radius-12 h-100">
            <div className="d-flex align-items-center gap-3">
              <div className="w-48-px h-48-px radius-8 bg-info-100 d-flex align-items-center justify-content-center">
                <Icon
                  icon="solar:chart-2-bold"
                  className="text-info-600 text-2xl"
                />
              </div>
              <div>
                <span className="mb-1 text-secondary-light d-block">
                  Avg Per Day
                </span>
                <h4 className="mb-0 text-info-600">{avgPunchesPerDay}</h4>
              </div>
            </div>
          </div>
        </div>
      </div>

      {/* Attendance Table */}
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
                      <th>Date</th>
                      <th>Check In</th>
                      <th>Check Out</th>
                      <th>Total Punches</th>
                      <th>Duration</th>
                    </tr>
                  </thead>
                  <tbody>
                    {attendanceData.length > 0 ? (
                      attendanceData.map((day, index) => (
                        <tr key={index}>
                          <td className="fw-medium">{formatDate(day.date)}</td>
                          <td>
                            <span className="badge bg-success-100 text-success-600">
                              {formatTime(day.firstPunch)}
                            </span>
                          </td>
                          <td>
                            <span className="badge bg-danger-100 text-danger-600">
                              {formatTime(day.lastPunch)}
                            </span>
                          </td>
                          <td>
                            <span className="badge bg-primary-100 text-primary-600">
                              {day.punchCount}
                            </span>
                          </td>
                          <td className="text-secondary-light">
                            {calculateDuration(day.firstPunch, day.lastPunch)}
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan="5" className="text-center py-4">
                          <div className="d-flex flex-column align-items-center gap-2">
                            <Icon
                              icon="solar:calendar-search-linear"
                              className="text-secondary-light"
                              style={{ fontSize: "48px" }}
                            />
                            <span className="text-secondary-light">
                              No attendance records found for this period
                            </span>
                          </div>
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </>
          )}
        </div>
      </div>
    </div>
  );
};

export default MemberAttendance;
