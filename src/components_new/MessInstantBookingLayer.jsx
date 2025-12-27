import { useEffect, useState } from "react";
import api from "@/lib/api";        // or "../lib/api" if you didn’t set the alias
import { useAuth } from "@/context/AuthContext";

export default function MessInstantBookingPage() {
  const { hasPerm, isAdmin } = useAuth();
  const [employeeId, setEmployeeId] = useState("");
  const [mealType, setMealType] = useState("lunch");
  const [date, setDate] = useState(() => new Date().toISOString().slice(0, 10));
  const [loading, setLoading] = useState(false);
  const [msg, setMsg] = useState("");

  // Double-safety: hide the form if permission not present (route is already guarded)
  const allowed = isAdmin || hasPerm("mess:Instant Booking");

  useEffect(() => {
    setMsg("");
  }, [employeeId, mealType, date]);

  const submit = async (e) => {
    e.preventDefault();
    if (!allowed) return;

    if (!employeeId) {
      setMsg("Please enter an Employee/Student ID.");
      return;
    }
    setLoading(true);
    setMsg("");

    try {
      // ⚠️ Replace with your real endpoint when available:
      // e.g. POST /api/mess/instant-booking
      const { data } = await api.post("/api/mess/instant-booking", {
        employee_id: employeeId.trim(),
        meal_type: mealType,      // "breakfast" | "lunch" | "dinner" (example)
        date,                     // YYYY-MM-DD
      });

      setMsg(data?.message || "Booking successful.");
      setEmployeeId("");
    } catch (err) {
      const m =
        err?.response?.data?.message ||
        err?.message ||
        "Booking failed.";
      setMsg(m);
    } finally {
      setLoading(false);
    }
  };

  if (!allowed) {
    return (
      <div className="container py-4">
        <div className="alert alert-warning">You do not have access to Instant Booking.</div>
      </div>
    );
  }

  return (
    <div className="container py-4">
      <h4 className="mb-3">Mess — Instant Booking</h4>
      <p className="text-muted mb-4">
        Book a meal instantly for an employee/student.
      </p>

      {msg && (
        <div className={`alert ${msg.toLowerCase().includes("success") ? "alert-success" : "alert-info"} mb-3`}>
          {msg}
        </div>
      )}

      <form onSubmit={submit} className="row gy-3">
        <div className="col-md-4">
          <label className="form-label">Employee/Student ID</label>
          <input
            className="form-control"
            value={employeeId}
            onChange={(e) => setEmployeeId(e.target.value)}
            placeholder="e.g., EMP003 or STU001"
            required
          />
        </div>

        <div className="col-md-4">
          <label className="form-label">Meal Type</label>
          <select
            className="form-select"
            value={mealType}
            onChange={(e) => setMealType(e.target.value)}
          >
            <option value="breakfast">Breakfast</option>
            <option value="lunch">Lunch</option>
            <option value="dinner">Dinner</option>
          </select>
        </div>

        <div className="col-md-4">
          <label className="form-label">Date</label>
          <input
            type="date"
            className="form-control"
            value={date}
            onChange={(e) => setDate(e.target.value)}
          />
        </div>

        <div className="col-12 d-flex gap-2">
          <button className="btn btn-primary" type="submit" disabled={loading}>
            {loading ? "Booking…" : "Book Now"}
          </button>
          <button
            className="btn btn-outline-secondary"
            type="button"
            onClick={() => {
              setEmployeeId(""); setMealType("lunch"); setDate(new Date().toISOString().slice(0,10));
              setMsg("");
            }}
            disabled={loading}
          >
            Reset
          </button>
        </div>
      </form>

      {/* Example: you can add a small recent bookings table here later */}
    </div>
  );
};
