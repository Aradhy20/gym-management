import { Navigate, useLocation } from "react-router-dom";
import { useAuth } from "@/context/AuthContext";

export default function RequireAuth({ children, roles = [], perms = [], keys = [] }) {
  const { token, loadedProfile, hasAnyRole, hasPerm, can, isAdmin } = useAuth();
  const location = useLocation();

  if (!token) return <Navigate to="/sign-in" replace state={{ from: location }} />;
  if (!loadedProfile) return null; // or a loader

  if (isAdmin) return children; // superuser bypass

  // Role gate (if provided)
  if (roles.length && !hasAnyRole(roles)) {
    return <Navigate to="/access-denied" replace />;
  }

  // Permission gate (exact strings from API)
  if (perms.length && !perms.some(p => hasPerm(p))) {
    return <Navigate to="/access-denied" replace />;
  }

  // Key gate (short "scope.action" keys like users.read)
  if (keys.length && !keys.some(k => can(k))) {
    return <Navigate to="/access-denied" replace />;
  }

  return children;
}
