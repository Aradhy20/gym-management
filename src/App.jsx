import { BrowserRouter, Route, Routes, Navigate } from "react-router-dom";
import { AuthProvider } from "./context/AuthContext";
import ProtectedRoute from "./components/ProtectedRoute";
import RouteScrollToTop from "./helper/RouteScrollToTop";

// Gym ERP Pages
import Login from "./pages/gym/Login";
import Dashboard from "./pages/gym/Dashboard";
import DashboardAnalytics from "./pages/gym/DashboardAnalytics";
import Unauthorized from "./pages/gym/Unauthorized";
import MemberRegistration from "./pages/gym/MemberRegistration";
import MemberList from "./pages/gym/MemberList";
import EmployeeList from "./pages/gym/EmployeeList";
import EmployeeProfile from "./pages/gym/EmployeeProfile";
import MemberProfile from "./pages/gym/MemberProfile";
import MyProfile from "./pages/gym/MyProfile";
import PackageList from "./pages/gym/PackageList";
import SubscriptionList from "./pages/gym/SubscriptionList";
import InvoiceList from "./pages/gym/InvoiceList";
import CancellationRequests from "./pages/gym/CancellationRequests";
import GymInvoice from "./pages/gym/GymInvoice";
import Biometrics from "./pages/Biometrics";
import Attendance from "./pages/Attendance";
import MemberAttendance from "./pages/gym/MemberAttendance";
import Shifts from "./pages/Shifts";
import Reports from "./pages/Reports";

// RBAC Pages
import RolesPage from "./pages/rbac/RolesPage";
import PermissionsPage from "./pages/rbac/PermissionsPage";
import RolePermissionsPage from "./pages/rbac/RolePermissionsPage";
import BranchList from "./pages/gym/BranchList";

// Gym Layout
import GymLayout from "./components/GymLayout";

import { ToastContainer } from "react-toastify";
import "react-toastify/dist/ReactToastify.css";

function App() {
  return (
    <BrowserRouter>
      <AuthProvider>
        <ToastContainer position="top-right" autoClose={5000} theme="colored" />
        <RouteScrollToTop />
        <Routes>
          {/* Public Route */}
          <Route path="/login" element={<Login />} />
          <Route path="/unauthorized" element={<Unauthorized />} />

          {/* Protected Routes - Gym ERP */}
          <Route
            path="/dashboard"
            element={
              <ProtectedRoute>
                <GymLayout>
                  <Dashboard />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/dashboard/analytics/:type"
            element={
              <ProtectedRoute>
                <GymLayout>
                  <DashboardAnalytics />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/reports"
            element={
              <ProtectedRoute>
                <GymLayout>
                  <Reports />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/branches"
            element={
              <ProtectedRoute>
                <GymLayout>
                  <BranchList />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/members/register"
            element={
              <ProtectedRoute allowedPermissions={["member.create"]}>
                <GymLayout>
                  <MemberRegistration />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/members"
            element={
              <ProtectedRoute allowedPermissions={["member.read"]}>
                <GymLayout>
                  <MemberList />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/employees"
            element={
              <ProtectedRoute allowedPermissions={["employee.read"]}>
                <GymLayout>
                  <EmployeeList />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/employees/:id"
            element={
              <ProtectedRoute allowedPermissions={["employee.read"]}>
                <GymLayout>
                  <EmployeeProfile />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/members/:id"
            element={
              <ProtectedRoute allowedPermissions={["member.read"]}>
                <GymLayout>
                  <MemberProfile />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/my-profile"
            element={
              <ProtectedRoute allowedPermissions={["profile.read"]}>
                <GymLayout>
                  <MyProfile />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/packages"
            element={
              <ProtectedRoute allowedPermissions={["package.read"]}>
                <GymLayout>
                  <PackageList />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/subscriptions"
            element={
              <ProtectedRoute allowedPermissions={["subscription.read"]}>
                <GymLayout>
                  <SubscriptionList />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/invoices"
            element={
              <ProtectedRoute allowedPermissions={["invoice.read"]}>
                <GymLayout>
                  <InvoiceList />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/cancellation-requests"
            element={
              <ProtectedRoute allowedPermissions={["subscription.delete"]}>
                <GymLayout>
                  <CancellationRequests />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/invoices/:invoiceId"
            element={
              <ProtectedRoute allowedPermissions={["invoice.read"]}>
                <GymLayout>
                  <GymInvoice />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          {/* Gym Operations */}
          <Route
            path="/shifts"
            element={
              <ProtectedRoute allowedPermissions={["shift.manage"]}>
                <GymLayout>
                  <Shifts />
                </GymLayout>
              </ProtectedRoute>
            }
          />
          <Route
            path="/biometrics"
            element={
              <ProtectedRoute allowedPermissions={["biometric.manage"]}>
                <GymLayout>
                  <Biometrics />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/attendance"
            element={
              <ProtectedRoute allowedPermissions={["biometric.manage"]}>
                <GymLayout>
                  <Attendance />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          <Route
            path="/my-attendance"
            element={
              <ProtectedRoute>
                <GymLayout>
                  <MemberAttendance />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          {/* RBAC Management */}
          <Route
            path="/rbac/roles"
            element={
              <ProtectedRoute allowedPermissions={["data.access_all"]}>
                <GymLayout>
                  <RolesPage />
                </GymLayout>
              </ProtectedRoute>
            }
          />
          <Route
            path="/rbac/permissions"
            element={
              <ProtectedRoute allowedPermissions={["data.access_all"]}>
                <GymLayout>
                  <PermissionsPage />
                </GymLayout>
              </ProtectedRoute>
            }
          />
          <Route
            path="/rbac/assign"
            element={
              <ProtectedRoute allowedPermissions={["data.access_all"]}>
                <GymLayout>
                  <RolePermissionsPage />
                </GymLayout>
              </ProtectedRoute>
            }
          />

          {/* Root redirect */}
          <Route path="/" element={<Navigate to="/dashboard" replace />} />

          {/* Catch all - redirect to dashboard */}
          <Route path="*" element={<Navigate to="/dashboard" replace />} />
        </Routes>
      </AuthProvider>
    </BrowserRouter>
  );
}

export default App;
