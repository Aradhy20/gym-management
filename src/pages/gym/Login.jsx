/* eslint-disable react/prop-types */
import { useState } from "react";
import { Icon } from "@iconify/react";
import "./Login.css";
import { Link, useLocation, useNavigate } from "react-router-dom";
import axios from "axios";
import { useAuth } from "@/context/AuthContext";
import { getAssetPath } from "@/utils/assetPath";

const BASE_URL = import.meta.env.VITE_API_BASE_URL;

// API calls (keep them here so styles/JSX remain unchanged)
async function loginApi(user_id, password, device_platform) {
  const res = await axios.post(`${BASE_URL}/auth/login`, {
    user_id,
    password,
    device_platform,
  });
  return res.data; // { token, ... }
}
async function requestOtp(payload) {
  const res = await axios.post(`${BASE_URL}/auth/request-otp`, payload);
  return res.data; // { message, contact }
}
async function verifyOtp(payload) {
  const res = await axios.post(`${BASE_URL}/auth/verify-otp`, payload);
  return res.data; // { token, ... }
}

function formatMobile(mobile) {
  let num = (mobile || "").replace(/\D/g, "");
  if (!num.startsWith("91")) num = "91" + num;
  return num;
}
function isValidMobile(mobile) {
  const num = (mobile || "").replace(/\D/g, "");
  return /^([6-9]\d{9})$/.test(num);
}

export default function SignInLayer() {
  const { login } = useAuth(); // 👈 source of truth
  const navigate = useNavigate();
  const location = useLocation();
  const redirectTo = location.state?.from?.pathname || "/dashboard";

  const [tab, setTab] = useState("student"); // 'student' | 'email' | 'mobile'
  const [userId, setUserId] = useState("");
  const [password, setPassword] = useState("");
  const [otp, setOtp] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);
  const [otpSent, setOtpSent] = useState(false);
  const [mobileValid, setMobileValid] = useState(true);
  const [showPassword, setShowPassword] = useState(false);

  const resetInputs = (nextTab) => {
    setTab(nextTab);
    setOtpSent(false);
    setUserId("");
    setPassword("");
    setOtp("");
    setError("");
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (loading) return;
    setError("");
    setLoading(true);

    try {
      let token;
      if (tab === "student") {
        const data = await loginApi(userId, password, "web");
        token = data?.data?.token || data?.token;
      } else {
        let contact = userId;
        let device_platform = "web";
        if (tab === "mobile") contact = formatMobile(userId);
        const data = await verifyOtp({ contact, otp, device_platform });
        token = data?.data?.token || data?.token;
      }

      if (!token) throw new Error("No token received from server");

      // ✅ Let AuthProvider own auth state (sets header + fetches profile)
      // wait for hydration so we don't navigate away before profile is available
      await login(token);

      // 🧹 Kill any stale profile stash from older builds (defensive)
      // (no-op) keep profile persisted by AuthProvider

      // ➜ Go where the guard wanted us to go, or default
      navigate(redirectTo, { replace: true });
    } catch (err) {
      const msg =
        err?.response?.data?.message ||
        err?.message ||
        "Login failed. Please try again.";
      setError(msg);
    } finally {
      setLoading(false);
    }
  };

  const sendOtp = async () => {
    if (loading) return;
    setError("");
    setLoading(true);
    try {
      let contact = userId;
      if (tab === "mobile") {
        contact = formatMobile(userId);
        if (!isValidMobile(userId))
          throw new Error("Enter a valid 10-digit mobile number.");
      }
      await requestOtp({ contact });
      setOtpSent(true);
    } catch (err) {
      const msg =
        err?.response?.data?.message || err?.message || "Failed to send OTP.";
      setError(msg);
    } finally {
      setLoading(false);
    }
  };

  const tabIndex = tab === "student" ? 0 : tab === "email" ? 1 : 2;

  return (
    <section className="auth bg-base d-flex flex-wrap">
      <div className="auth-left d-lg-block d-none">
        <div className="d-flex flex-column h-100 justify-content-center">
          <img
            src="assets/images/auth/auth-image.jpg"
            alt="WowDash React Vite"
          />
        </div>
      </div>

      <div className="auth-right py-32 px-24 d-flex flex-column justify-content-center">
        <div className="auth-right-sub  max-w-464-px mx-auto ">
          <div className="d-flex align-items-center flex-column justify-content-center">
            <Link to="/" className="mb-10 max-w-100-px">
              <img
                src={getAssetPath("assets/images/logo-small.png")}
                alt="WowDash React Vite"
              />
            </Link>
            <h4 className="mb-12">Sign In.</h4>
            <p className="mb-20 text-secondary-light text-lg">
              Welcome to TMU ONE app!
            </p>
          </div>
          {/* Error */}
          {error && (
            <div
              className="alert alert-danger mb-24 text-center fw-bold"
              style={{
                background: "#ffe5e5",
                color: "#b71c1c",
                border: "1px solid #f44336",
                borderRadius: "8px",
                padding: "12px",
                fontSize: "1rem",
              }}
            >
              {error}
            </div>
          )}
          {/* Tabs */}

          <div
            className="seg-toggle mb-24"
            role="tablist"
            aria-label="Sign-in method"
          >
            <div
              className="seg-track"
              style={{
                "--index": tab === "student" ? 0 : tab === "email" ? 1 : 2,
              }}
            >
              <div className="seg-thumb" />

              <button
                type="button"
                className={`seg-btn ${tab === "student" ? "is-active" : ""}`}
                onClick={() => resetInputs("student")}
                aria-pressed={tab === "student"}
              >
                <Icon icon="mdi:account-badge" className="seg-ico" />
                TMU Code
              </button>

              <button
                type="button"
                className={`seg-btn ${tab === "email" ? "is-active" : ""}`}
                onClick={() => resetInputs("email")}
                aria-pressed={tab === "email"}
              >
                <Icon icon="mdi:email-outline" className="seg-ico" />
                Email
              </button>

              <button
                type="button"
                className={`seg-btn ${tab === "mobile" ? "is-active" : ""}`}
                onClick={() => resetInputs("mobile")}
                aria-pressed={tab === "mobile"}
              >
                <Icon icon="mdi:phone" className="seg-ico" />
                Mobile No
              </button>
            </div>
          </div>

          <form
            className="justify-content-center text-center px-4 "
            onSubmit={handleSubmit}
          >
            {tab === "student" && (
              <>
                <div className="icon-field mb-10">
                  <span className="icon top-50 translate-middle-y">
                    <Icon icon="mage:email" />
                  </span>
                  <input
                    type="text"
                    className="form-control  bg-neutral-50 radius-12"
                    placeholder="Tmu Code"
                    value={userId}
                    onChange={(e) => setUserId(e.target.value.toUpperCase())}
                    required
                    autoComplete="username"
                  />
                </div>

                <div className="position-relative mb-20">
                  <div className="icon-field">
                    <span className="icon top-50 translate-middle-y">
                      <Icon icon="solar:lock-password-outline" />
                    </span>
                    <input
                      type={showPassword ? "text" : "password"}
                      className="form-control bg-neutral-50 radius-12"
                      id="your-password"
                      placeholder="Password"
                      value={password}
                      onChange={(e) => setPassword(e.target.value)}
                      required
                      autoComplete="current-password"
                    />
                  </div>
                  <span
                    className="toggle-password cursor-pointer position-absolute end-0 top-50 translate-middle-y me-16 text-secondary-light"
                    onClick={() => setShowPassword(!showPassword)}
                  >
                    <Icon
                      icon={showPassword ? "ri-eye-off-line" : "ri-eye-line"}
                    />
                  </span>
                </div>
              </>
            )}

            {tab === "email" && (
              <>
                <div className="icon-field mb-16">
                  <span className="icon top-50 translate-middle-y">
                    <Icon icon="mage:email" />
                  </span>
                  <input
                    type="email"
                    className="form-control  bg-neutral-50 radius-12"
                    placeholder="Email"
                    value={userId}
                    onChange={(e) => setUserId(e.target.value)}
                    required
                    autoComplete="email"
                  />
                </div>

                {!otpSent ? (
                  <button
                    type="button"
                    className="btn btn-outline-primary w-100 mb-16"
                    onClick={sendOtp}
                    disabled={loading || !userId}
                  >
                    {loading ? "Sending OTP..." : "Send OTP"}
                  </button>
                ) : (
                  <input
                    type="text"
                    className="form-control  bg-neutral-50 radius-12 mb-16"
                    placeholder="Enter OTP"
                    value={otp}
                    onChange={(e) => setOtp(e.target.value)}
                    required
                    autoComplete="one-time-code"
                  />
                )}
              </>
            )}

            {tab === "mobile" && (
              <>
                <div className="icon-field mb-16">
                  <span className="icon top-50 translate-middle-y">
                    <Icon icon="mage:email" />
                  </span>
                  <input
                    type="tel"
                    className="form-control  bg-neutral-50 radius-12"
                    placeholder="Mobile Number"
                    value={userId}
                    onChange={(e) => {
                      setUserId(e.target.value);
                      setMobileValid(isValidMobile(e.target.value));
                    }}
                    required
                    maxLength={10}
                    pattern="[6-9]{1}[0-9]{9}"
                    style={{ borderColor: mobileValid ? undefined : "red" }}
                    autoComplete="tel"
                  />
                </div>
                {!mobileValid && (
                  <div className="text-danger mb-2">
                    Enter valid 10-digit Indian mobile number
                  </div>
                )}

                {!otpSent ? (
                  <button
                    type="button"
                    className="btn btn-outline-primary w-100 mb-16"
                    onClick={sendOtp}
                    disabled={loading || !userId || !isValidMobile(userId)}
                  >
                    {loading ? "Sending OTP..." : "Send OTP"}
                  </button>
                ) : (
                  <input
                    type="text"
                    className="form-control  bg-neutral-50 radius-12 mb-16"
                    placeholder="Enter OTP"
                    value={otp}
                    onChange={(e) => setOtp(e.target.value)}
                    required
                    autoComplete="one-time-code"
                  />
                )}
              </>
            )}

            <div className="">
              <div className="d-flex justify-content-between gap-2">
                <div className="form-check style-check d-flex align-items-center">
                  <input
                    className="form-check-input border border-neutral-300"
                    type="checkbox"
                    id="remember"
                  />
                  <label className="form-check-label" htmlFor="remember">
                    Remember me
                  </label>
                </div>
              </div>
            </div>

            <button
              type="submit"
              className="btn btn-primary btn-login text-sm btn-sm px-20 py-8  radius-12 mt-12"
              disabled={
                loading ||
                (tab !== "student" && !otpSent) ||
                (tab === "mobile" && !isValidMobile(userId))
              }
            >
              {loading ? "Signing in..." : "Sign In"}
            </button>

            <div className="mt-20 center-border-horizontal text-center">
              <span className="bg-base z-1 px-4">Or use our mobile app</span>
            </div>

            <div className="mt-20 d-flex align-items-center gap-3 justify-content-center">
              <a
                href="#"
                className="btn btn-outline-dark py-16 px-16 w-50 border radius-12 text-md d-flex align-items-center justify-content-center gap-12"
                style={{ minWidth: 160 }}
                target="_blank"
                rel="noopener noreferrer"
              >
                <Icon icon="logos:google-play-icon" className="text-xl" />
                Play Store
              </a>
              <a
                href="#"
                className="btn btn-outline-dark py-16 px-16 w-50 border radius-12 text-md d-flex align-items-center justify-content-center gap-12"
                style={{ minWidth: 160 }}
                target="_blank"
                rel="noopener noreferrer"
              >
                <Icon icon="logos:apple-app-store" className="text-xl" />
                App Store
              </a>
            </div>
          </form>
        </div>
      </div>
    </section>
  );
}
