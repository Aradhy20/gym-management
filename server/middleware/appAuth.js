// middleware/appAuth.js
const jwt = require("jsonwebtoken");
const prisma = require("../config/prismaClient");

const JWT_SECRET = process.env.JWT_SECRET;
const EXPECTED_ISS = process.env.APP_JWT_ISS || null;
const EXPECTED_AUD = process.env.APP_JWT_AUD || null;

function extractBearer(req) {
  const h = req.headers.authorization || "";
  if (!h.startsWith("Bearer ")) return null;
  return h.slice(7).trim();
}

function buildPermissions(gymUser) {
  if (!gymUser.user_roles || !Array.isArray(gymUser.user_roles)) return [];

  // Flatten permissions from all roles
  const perms = gymUser.user_roles.flatMap(ur => {
    const role = ur.roles; // The relation name in user_roles model is 'roles'
    if (!role || !role.role_permissions) return [];
    return role.role_permissions
      .map(rp => rp?.permissions?.slug)
      .filter(Boolean);
  });

  return Array.from(new Set(perms));
}

async function protectWithAppToken(req, res, next) {
  const token = extractBearer(req);

  if (!token) return res.status(401).json({ message: "Missing Bearer token" });
  if (!JWT_SECRET) return res.status(500).json({ message: "JWT_SECRET missing in gym env" });

  let decoded;
  try {
    decoded = jwt.verify(token, JWT_SECRET);
  } catch (err) {
    console.error("Token verification failed:", err.message);
    const unverified = jwt.decode(token);
    console.log("Unverified token payload:", unverified);
    return res.status(401).json({ message: "Invalid or expired token", reason: err.message, payload: unverified });
  }

  if (EXPECTED_ISS && decoded.iss !== EXPECTED_ISS) {
    return res.status(401).json({ message: "Invalid token issuer" });
  }
  if (EXPECTED_AUD && decoded.aud !== EXPECTED_AUD) {
    return res.status(401).json({ message: "Invalid token audience" });
  }

  const authUserId = decoded.userId; // app token payload
  if (!authUserId) return res.status(401).json({ message: "Invalid token payload (missing userId)" });

  const gymUser = await prisma.users.findFirst({
    where: { auth_user_id: authUserId },
    include: {
      user_roles: {
        include: {
          roles: { // Correct relation name is 'roles'
            include: {
              role_permissions: { include: { permissions: true } }
            }
          }
        }
      }
    }
  });

  if (!gymUser) {
    return res.status(403).json({
      message: "Not registered in gym yet. Please contact branch manager.",
      code: "GYM_NOT_REGISTERED",
      authUserId
    });
  }

  if (!gymUser.is_active) {
    return res.status(403).json({ message: "Gym account deactivated", code: "GYM_DEACTIVATED" });
  }

  // Extract roles array
  // The relation from user_roles to roles table is named 'roles' in schema.prisma
  const roles = gymUser.user_roles.map(ur => ur.roles.name);

  // Fetch user's branch access
  const branchAccess = await prisma.user_branch_access.findMany({
    where: { user_id: gymUser.id },
    select: { branch_id: true }
  });
  const branchIds = branchAccess.map(b => b.branch_id);

  // Get primary branch
  const primaryBranch = await prisma.user_branches.findFirst({
    where: { user_id: gymUser.id },
    select: { branch_id: true },
    orderBy: { assigned_at: 'asc' }
  });

  req.user = {
    id: gymUser.id, // For backward compatibility
    gymUserId: gymUser.id,
    authUserId,
    email: decoded.email || gymUser.email,
    phone: decoded.phone || gymUser.phone,
    roles: roles,
    role: roles[0] || null, // Backward compatibility
    role_id: gymUser.user_roles[0]?.role_id || null, // For RBAC middleware
    permissions: buildPermissions(gymUser),
    first_name: gymUser.first_name,
    last_name: gymUser.last_name,
    // Branch access
    home_branch_id: primaryBranch?.branch_id || (branchIds.length > 0 ? branchIds[0] : null),
    branch_ids: branchIds
  };

  return next();
}

module.exports = { protectWithAppToken };
