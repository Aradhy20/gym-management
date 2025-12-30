import React from "react";
import { Navigate } from "react-router-dom";
import { useAuth } from "../context/AuthContext";

const ProtectedRoute = ({
  children,
  allowedRoles = [],
  allowedPermissions = [],
}) => {
  const { user, isAuthenticated, loading } = useAuth();

  if (loading) {
    return (
      <div
        className="d-flex justify-content-center align-items-center"
        style={{ minHeight: "100vh" }}
      >
        <div className="spinner-border text-primary" role="status">
          <span className="visually-hidden">Loading...</span>
        </div>
      </div>
    );
  }

  if (!isAuthenticated) {
    return <Navigate to="/login" replace />;
  }

  // Check if user has required role
  if (allowedRoles.length > 0 && !allowedRoles.includes(user?.role)) {
    return <Navigate to="/unauthorized" replace />;
  }

  // Check if user has required permissions
  if (allowedPermissions.length > 0) {
    const userPermissions = user?.permissions || [];
    // Check if user has ALL required permissions (strict) or ANY (loose)?
    // Usually for routes, "has permission X" is enough. If array, maybe ANY.
    // Let's assume strict "has at least one of the allowed permissions" OR "has all"?
    // "allowedPermissions" usually means "if you have one of these, you can enter".
    // Or it means "you need strictly this permission".
    // Let's implement: User must have AT LEAST ONE of the allowedPermissions.

    // Also allow 'data.access_all' to bypass everything
    const hasSuperAccess = userPermissions.includes("data.access_all");
    const hasPermission = allowedPermissions.some((perm) =>
      userPermissions.includes(perm)
    );

    if (!hasSuperAccess && !hasPermission) {
      console.warn("Access denied. Missing permissions:", allowedPermissions);
      return <Navigate to="/unauthorized" replace />;
    }
  }

  return children;
};

export default ProtectedRoute;
