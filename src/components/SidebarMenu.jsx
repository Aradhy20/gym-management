import React from "react";
import { Link, NavLink, useLocation } from "react-router-dom";
import { Icon } from "@iconify/react";
import { useAuth } from "../context/AuthContext";

/**
 * Check if user has permission to view a node
 */
function isAllowed(node, user) {
  // If no permissions required, everyone can see
  if (!node.permissions || node.permissions.length === 0) return true;

  // If user has data.access_all, can see everything
  if (user?.permissions?.includes("data.access_all")) return true;

  // Check if user has ANY of the required permissions
  // (Usually sidebar items might need just one permission to be visible)
  return node.permissions.some((perm) => user?.permissions?.includes(perm));
}

/** Recursively render nodes */
function SidebarNode({ node }) {
  const { user } = useAuth();

  // Check permission
  if (!isAllowed(node, user)) return null;

  // If leaf node (link)
  if (node.to) {
    return (
      <li>
        <NavLink
          to={node.to}
          end
          className={({ isActive }) => (isActive ? "active-page" : "")}
        >
          {node.icon ? (
            <Icon icon={node.icon} className="menu-icon" />
          ) : (
            <i className="ri-circle-fill circle-icon text-primary-600 w-auto"></i>
          )}
          <span>{node.label}</span>
        </NavLink>
      </li>
    );
  }

  // If dropdown node
  // Filter children first to see if there are any reachable children
  const visibleChildren = node.children?.filter((child) =>
    isAllowed(child, user),
  );

  // If no children are visible, hide the parent dropdown too
  if (!visibleChildren || visibleChildren.length === 0) return null;

  return (
    <li className="dropdown">
      <a href="javascript:void(0)">
        {node.icon && <Icon icon={node.icon} className="menu-icon" />}
        <span>{node.label}</span>
      </a>
      <ul className="sidebar-submenu">
        {visibleChildren.map((child, index) => (
          <SidebarNode key={index} node={child} />
        ))}
      </ul>
    </li>
  );
}

const menuData = [
  {
    label: "Main Menu",
    isHeader: true,
  },
  {
    label: "Dashboard",
    to: "/dashboard",
    icon: "solar:home-smile-angle-bold",
    permissions: [], // Public to authenticated users
  },
  {
    label: "Reports",
    to: "/reports",
    icon: "solar:chart-square-bold",
    permissions: ["data.access_all", "report.view"],
  },
  {
    label: "Members",
    icon: "solar:users-group-rounded-bold",
    children: [
      {
        label: "Register Member",
        to: "/members/register",
        permissions: ["member.create"],
      },
      {
        label: "View All Members",
        to: "/members",
        permissions: ["member.read"],
      },
    ],
  },
  {
    label: "Employees",
    to: "/employees",
    icon: "solar:user-id-bold",
    permissions: ["employee.read"],
  },
  {
    label: "Branches",
    to: "/branches",
    icon: "solar:buildings-bold",
    permissions: ["branch.read"],
  },
  {
    label: "Packages",
    to: "/packages",
    icon: "solar:box-bold",
    permissions: ["package.read"],
  },
  {
    label: "Subscriptions",
    to: "/subscriptions",
    icon: "solar:card-recive-bold",
    permissions: ["subscription.read"],
  },
  {
    label: "My Attendance",
    to: "/my-attendance",
    icon: "solar:calendar-mark-bold",
    permissions: [], // Available to all authenticated users
  },
  {
    label: "Cancellation Requests",
    to: "/cancellation-requests",
    icon: "solar:bell-bing-bold",
    permissions: ["subscription.cancel"],
  },
  {
    label: "Invoices",
    to: "/invoices",
    icon: "solar:bill-list-bold",
    permissions: ["invoice.read"],
  },
  {
    label: "RBAC Management",
    icon: "solar:shield-user-bold",
    permissions: ["data.access_all"], // Using super admin perm for now, or could use role.* permissions
    children: [
      {
        label: "Roles",
        to: "/rbac/roles",
        permissions: ["data.access_all"],
      },
      {
        label: "Permissions",
        to: "/rbac/permissions",
        permissions: ["data.access_all"],
      },
      {
        label: "Roles & Permissions",
        to: "/rbac/assign",
        permissions: ["data.access_all"],
      },
    ],
  },
  {
    label: "Shifts",
    to: "/shifts",
    icon: "solar:clock-circle-bold",
    permissions: ["shift.manage"],
  },
  {
    label: "Gym Operations",
    icon: "solar:settings-bold",
    permissions: ["biometric.manage"],
    children: [
      {
        label: "Biometrics",
        to: "/biometrics",
        permissions: ["biometric.manage"],
      },
      {
        label: "Attendance",
        to: "/attendance",
        permissions: ["biometric.manage"], // Or create new attendance.* perm
      },
    ],
  },
];

export default function SidebarMenu() {
  const { user } = useAuth();

  // Debug: Log user permissions
  console.log("SidebarMenu - User:", user);
  console.log("SidebarMenu - Permissions:", user?.permissions);
  console.log("SidebarMenu - Roles:", user?.roles);

  return (
    <ul className="sidebar-menu" id="sidebar-menu">
      {menuData.map((node, index) => {
        if (node.isHeader) {
          return (
            <li key={index} className="sidebar-menu-group-title">
              {node.label}
            </li>
          );
        }
        return <SidebarNode key={index} node={node} />;
      })}
    </ul>
  );
}
