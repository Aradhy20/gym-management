// src/components/Can.jsx
import { useAuth } from "@/context/AuthContext";

/** Show children only if the user has ALL required permissions */
export default function Can({ perms = [], children }) {
  const { hasPerm, isAdmin } = useAuth();
  const ok = isAdmin || perms.every(p => hasPerm(p));
  return ok ? children : null;
}
