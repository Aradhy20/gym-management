// src/components/SidebarMenu.jsx
import { Link, NavLink, useLocation } from "react-router-dom";
import { Icon } from "@iconify/react/dist/iconify.js";
import { isAllowed } from "@/lib/acl";
import { useAuth } from "@/context/AuthContext";

/** Recursively render nodes */
function Node({ node }) {
  if (node.to) {
    return (
      <li>
        <NavLink
          to={node.to}
          className={(navData) => (navData.isActive ? "active-page" : "")}
        >
          {node.icon ? <Icon icon={node.icon} className="menu-icon" /> : null}
          {node.icon ? <span>{node.label}</span> : (
            <>
              <i className={`ri-circle-fill circle-icon ${node.dotClass || "text-info-main"} w-auto`} />
              {node.label}
            </>
          )}
        </NavLink>
      </li>
    );
  }

  // dropdown
  return (
    <li className="dropdown">
      <Link to="#">
        {node.icon ? <Icon icon={node.icon} className="menu-icon" /> : null}
        <span>{node.label}</span>
      </Link>
      {node.children?.length ? (
        <ul className="sidebar-submenu">
          {node.children.map((child) => (
            <Node key={child.id} node={child} />
          ))}
        </ul>
      ) : null}
    </li>
  );
}

export default function SidebarMenu({ menu }) {
  const auth = useAuth();
  const location = useLocation();

  // Filter out nodes the user cannot see (based on perms)
  const filterNodes = (nodes) =>
    nodes
      .filter((n) => isAllowed(n, auth))
      .map((n) =>
        n.children
          ? { ...n, children: filterNodes(n.children).filter(Boolean) }
          : n
      )
      .filter(Boolean);

  const visible = filterNodes(menu);

  // You’re already controlling the <ul className="sidebar-menu"> container in MasterLayout
  return (
    <>
      {visible.map((n) => (
        <Node key={n.id} node={n} />
      ))}
    </>
  );
}
