// src/auth/Protected.jsx
import { Navigate } from "react-router-dom";
import { useAuth } from "@/context/AuthContext";

export default function Protected({ perms = [], children }) {
  const { token, loadedProfile, isAdmin, hasPerm } = useAuth();

  // Until profile is loaded, avoid flashing/open routes
  if (!loadedProfile) return null;

  if (!token) return <Navigate to="/login" replace />;

  const ok = isAdmin || perms.every((p) => hasPerm(p));
  return ok ? children : <Navigate to="/access-denied" replace />;
}
