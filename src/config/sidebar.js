// src/config/sidebar.js
// Keep the same labels, icon names, and routes you already use in MasterLayout.
// Optional props: perms (all must pass), anyPerms (at least one), children (for dropdowns)
// You can also add custom classes if you need to match your current circle-icon colors.

export const SIDEBAR_MENU = [
  // Simple item example
  {
    id: "dashboard",
    label: "Dashboard",
    to: "/",
    icon: "solar:widget-3-line-duotone",
    // perms: ["dashboard.view"], // optional
  },

  // Users dropdown (no perms in your current code; add if needed)
  {
    id: "users",
    label: "Users",
    icon: "flowbite:users-group-outline",
    children: [
      { id: "users-list", label: "Users List", to: "/users-list", dotClass: "text-primary-600" },
      { id: "users-grid", label: "Users Grid", to: "/users-grid", dotClass: "text-warning-main" },
      { id: "add-user",   label: "Add User",   to: "/add-user",   dotClass: "text-info-main" },
    ],
  },

  // Mess (you already guard these in MasterLayout with perms)
  {
    id: "mess",
    label: "Mess",
    icon: "mingcute:restaurant-2-line",
    children: [
      {
        id: "mess-scan",
        label: "Scan Meal",
        to: "/mess/scan-meal",
        perms: ["mess:Scan Meal"],
        dotClass: "text-primary-600",
      },
      {
        id: "mess-reports",
        label: "Reports",
        // parent label (no route); children carry routes and perms
        children: [
          {
            id: "mess-reports-daily",
            label: "Daily",
            to: "/mess/reports/daily",
            perms: ["mess:Reports:Daily"],
          },
          {
            id: "mess-reports-monthly",
            label: "Monthly",
            to: "/mess/reports/monthly",
            perms: ["mess:Reports:Monthly"],
          },
        ],
      },
    ],
  },

  // …add more sections from your current sidebar here (Widgets, Apps, etc.)
];
