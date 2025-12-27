import { useState } from "react";
import { Icon } from "@iconify/react/dist/iconify.js";
import { Link, useNavigate } from "react-router-dom";

import { login as loginApi, requestOtp, verifyOtp } from "@/api/auth";
import { useAuth } from "@/context/AuthContext";
// keep your existing CSS/theme that styles these classes:
// .auth, .auth-left, .auth-right, .icon-field, .form-control, .radius-12, etc.

function formatMobile(mobile: string) {
  let num = mobile.replace(/\D/g, "");
  if (num.startsWith("91")) num = num;
  else num = "91" + num;
  return num;
}

function isValidMobile(mobile: string) {
  const num = mobile.replace(/\D/g, "");
  return /^([6-9]\d{9})$/.test(num);
}

type Tab = "student" | "email" | "mobile";

const SignInLayer = () => {
  const nav = useNavigate();
  const { login } = useAuth();

  const [tab, setTab] = useState<Tab>("student");

  // shared fields
  const [userId, setUserId] = useState(""); // student no. / email / mobile
  const [password, setPassword] = useState(""); // student login only
  const [otp, setOtp] = useState(""); // email/mobile OTP

  const [otpSent, setOtpSent] = useState(false);
  const [mobileValid, setMobileValid] = useState(true);

  const [showPw, setShowPw] = useState(false);
  const [loading, setLoading] = useState(false);
  const [err, setErr] = useState("");

  const resetFields = (nextTab: Tab) => {
    setTab(nextTab);
    setErr("");
    setOtpSent(false);
    setUserId("");
    setPassword("");
    setOtp("");
    setMobileValid(true);
  };

  const onSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setErr("");
    setLoading(true);

    try {
      if (tab === "student") {
        if (!userId || !password) {
          setErr("Please enter your User ID and Password.");
          return;
        }
        // Auth via password
        const data = await loginApi(userId, password); // expects { token, ... }
        login(data.token);
        nav("/dashboard", { replace: true });
      } else {
        // Auth via OTP
        if (!otpSent) {
          setErr("Please request and enter the OTP first.");
          return;
        }
        if (!otp) {
          setErr("Please enter the OTP.");
          return;
        }

        let contact = userId.trim();
        if (tab === "mobile") {
          if (!isValidMobile(userId)) {
            setErr("Enter a valid 10-digit Indian mobile number.");
            return;
          }
          contact = formatMobile(userId);
        }

        const data = await verifyOtp({ contact, otp }); // expects { token, ... }
        login(data.token);
        nav("/dashboard", { replace: true });
      }
    } catch (error: any) {
      const msg =
        error?.response?.data?.message ||
        error?.message ||
        "Login failed. Please try again.";
      setErr(msg);
    } finally {
      setLoading(false);
    }
  };

  const sendOtp = async () => {
    setErr("");
    setLoading(true);
    try {
      let contact = userId.trim();
      if (tab === "mobile") {
        if (!isValidMobile(userId)) {
          setErr("Enter a valid 10-digit Indian mobile number.");
          return;
        }
        contact = formatMobile(userId);
      } else if (tab === "email") {
        if (!contact) {
          setErr("Please enter your email.");
          return;
        }
      }
      await requestOtp({ contact }); // triggers OTP send
      setOtpSent(true);
    } catch (error: any) {
      const msg =
        error?.response?.data?.message || "Failed to send OTP. Please retry.";
      setErr(msg);
    } finally {
      setLoading(false);
    }
  };

  return (
    <section className="auth bg-base d-flex flex-wrap">
      {/* Left Illustration */}
      <div className="auth-left d-lg-block d-none">
        <div className="d-flex align-items-center flex-column h-100 justify-content-center">
          <img src="assets/images/auth/auth-img.png" alt="WowDash React Vite" />
        </div>
      </div>

      {/* Right Form */}
      <div className="auth-right py-32 px-24 d-flex flex-column justify-content-center">
        <div className="max-w-464-px mx-auto w-100">
          <div>
            <Link to="/login" className="mb-40 max-w-290-px">
              <img src="assets/images/tmu-logo.png" alt="WowDash React Vite" />
            </Link>
            <h4 className="mb-12">Sign In to your Account</h4>
            <p className="mb-16 text-secondary-light text-lg">
              Use your TMU credentials.
            </p>

            {err && (
              <div className="alert alert-danger py-12 px-16 radius-12 mb-16">
                {err}
              </div>
            )}
          </div>

          {/* Tab Switcher (keeps your look & feel; adjust classes if you have pill styles) */}
          <div className="d-flex gap-8 mb-16">
            <button
              type="button"
              className={`btn btn-outline-primary radius-12 px-12 py-8 ${
                tab === "student" ? "active" : ""
              }`}
              onClick={() => resetFields("student")}
            >
              Student Number
            </button>
            <button
              type="button"
              className={`btn btn-outline-primary radius-12 px-12 py-8 ${
                tab === "email" ? "active" : ""
              }`}
              onClick={() => resetFields("email")}
            >
              Email (OTP)
            </button>
            <button
              type="button"
              className={`btn btn-outline-primary radius-12 px-12 py-8 ${
                tab === "mobile" ? "active" : ""
              }`}
              onClick={() => resetFields("mobile")}
            >
              Mobile (OTP)
            </button>
          </div>

          <form onSubmit={onSubmit}>
            {/* USER ID */}
            <div className="icon-field mb-16">
              <span className="icon top-50 translate-middle-y">
                <Icon icon={tab === "student" ? "mdi:id-card" : "mdi:account"} />
              </span>
              <input
                type={tab === "email" ? "email" : tab === "mobile" ? "tel" : "text"}
                className="form-control h-56-px bg-neutral-50 radius-12"
                placeholder={
                  tab === "student"
                    ? "User ID (e.g., STU001)"
                    : tab === "email"
                    ? "Email"
                    : "Mobile Number"
                }
                value={userId}
                onChange={(e) => {
                  setUserId(e.target.value);
                  if (tab === "mobile") setMobileValid(isValidMobile(e.target.value));
                }}
                autoComplete={tab === "student" ? "username" : "on"}
                maxLength={tab === "mobile" ? 10 : undefined}
                pattern={tab === "mobile" ? "[6-9]{1}[0-9]{9}" : undefined}
                style={
                  tab === "mobile" && !mobileValid
                    ? { borderColor: "red" }
                    : undefined
                }
                required
              />
            </div>

            {/* PASSWORD (student tab only) */}
            {tab === "student" && (
              <div className="position-relative mb-8">
                <div className="icon-field">
                  <span className="icon top-50 translate-middle-y">
                    <Icon icon="solar:lock-password-outline" />
                  </span>
                  <input
                    type={showPw ? "text" : "password"}
                    className="form-control h-56-px bg-neutral-50 radius-12"
                    id="your-password"
                    placeholder="Password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    autoComplete="current-password"
                    required
                  />
                </div>
                <button
                  type="button"
                  className="toggle-password ri-eye-line cursor-pointer position-absolute end-0 top-50 translate-middle-y me-16 text-secondary-light bg-transparent border-0"
                  onClick={() => setShowPw((s) => !s)}
                  aria-label="Toggle password visibility"
                >
                  {showPw ? <Icon icon="mdi:eye-off" /> : <Icon icon="mdi:eye" />}
                </button>
              </div>
            )}

            {/* OTP controls for email/mobile */}
            {(tab === "email" || tab === "mobile") && (
              <>
                {!otpSent ? (
                  <button
                    type="button"
                    onClick={sendOtp}
                    disabled={
                      loading ||
                      !userId ||
                      (tab === "mobile" && !isValidMobile(userId))
                    }
                    className="btn btn-outline-primary w-100 radius-12 py-12 mb-12"
                  >
                    {loading ? "Sending OTP..." : "Send OTP"}
                  </button>
                ) : (
                  <div className="icon-field mb-8">
                    <span className="icon top-50 translate-middle-y">
                      <Icon icon="mdi:shield-key-outline" />
                    </span>
                    <input
                      type="text"
                      className="form-control h-56-px bg-neutral-50 radius-12"
                      placeholder="Enter OTP"
                      value={otp}
                      onChange={(e) => setOtp(e.target.value)}
                      required
                    />
                  </div>
                )}
                {tab === "mobile" && !mobileValid && (
                  <div className="text-danger mb-8">
                    Enter valid 10-digit Indian mobile number
                  </div>
                )}
              </>
            )}

            {/* Remember / Forgot */}
            <div className="d-flex justify-content-between gap-2">
              <div className="form-check style-check d-flex align-items-center">
                <input
                  className="form-check-input border border-neutral-300"
                  type="checkbox"
                  id="remember"
                />
                <label className="form-check-label" htmlFor="remember">
                  {" "}
                  Remember me{" "}
                </label>
              </div>
              <Link to="/forgot-password" className="text-primary-600 fw-medium">
                Forgot Password?
              </Link>
            </div>

            {/* Submit */}
            <button
              type="submit"
              disabled={
                loading ||
                (tab !== "student" && !otpSent) ||
                (tab === "mobile" && !isValidMobile(userId))
              }
              className="btn btn-primary text-sm btn-sm px-12 py-16 w-100 radius-12 mt-24"
            >
              {loading
                ? tab === "student"
                  ? "Signing in..."
                  : "Verifying..."
                : "Sign In"}
            </button>
          </form>
        </div>
      </div>
    </section>
  );
};

export default SignInLayer;
