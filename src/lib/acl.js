// src/lib/acl.js
export function isAllowed(node, ctx) {
  const { perms = [], anyPerms = [] } = node;
  if (!perms.length && !anyPerms.length) return true;
  if (perms.length && !perms.every((p) => ctx.hasPerm(p))) return false;
  if (anyPerms.length && !anyPerms.some((p) => ctx.hasPerm(p))) return false;
  return true;
}
