import React, { useEffect, useState } from "react";
import { Link, NavLink, useNavigate, useLocation } from "react-router-dom";
import { useAuth } from "../context/AuthContext";
import { useTheme } from "../context/ThemeContext";
import { Icon } from "@iconify/react";

const GymLayout = ({ children }) => {
  const { user, logout } = useAuth();
  const { isDark, toggleTheme } = useTheme();
  const navigate = useNavigate();
  const location = useLocation();

  const [sidebarActive, setSidebarActive] = useState(false);
  const [isMobileMenuOpen, setIsMobileMenuOpen] = useState(false);

  useEffect(() => {
    // Optional: Keep mount log or remove it. Better to remove for production.
  }, []);

  const handleLogout = () => {
    logout();
    navigate("/login");
  };

  const sidebarControl = () => {
    setSidebarActive((prev) => !prev);
  };

  const mobileMenuControl = () => {
    setIsMobileMenuOpen((prev) => !prev);
  };

  // Sidebar dropdown functionality
  useEffect(() => {
    const handleDropdownClick = (event) => {
      event.preventDefault();
      const clickedLink = event.currentTarget;
      const clickedDropdown = clickedLink.closest(".dropdown");

      if (!clickedDropdown) return;

      const isActive = clickedDropdown.classList.contains("open");

      // Close all dropdowns
      const allDropdowns = document.querySelectorAll(".sidebar-menu .dropdown");
      allDropdowns.forEach((dropdown) => {
        dropdown.classList.remove("open");
        const submenu = dropdown.querySelector(".sidebar-submenu");
        if (submenu) {
          submenu.style.maxHeight = "0px";
        }
      });

      // Toggle the clicked dropdown
      if (!isActive) {
        clickedDropdown.classList.add("open");
        const submenu = clickedDropdown.querySelector(".sidebar-submenu");
        if (submenu) {
          submenu.style.maxHeight = `${submenu.scrollHeight}px`;
        }
      }
    };

    // Open active dropdown on page load
    const openActiveDropdown = () => {
      const allDropdowns = document.querySelectorAll(".sidebar-menu .dropdown");

      // First, close all dropdowns
      allDropdowns.forEach((dropdown) => {
        dropdown.classList.remove("open");
        const submenu = dropdown.querySelector(".sidebar-submenu");
        if (submenu) {
          submenu.style.maxHeight = "0px";
        }
      });

      // Then, open only the dropdown containing the active page
      allDropdowns.forEach((dropdown) => {
        const submenuLinks = dropdown.querySelectorAll(".sidebar-submenu li a");
        let hasActivePage = false;

        submenuLinks.forEach((link) => {
          const href = link.getAttribute("href");
          if (href === location.pathname) {
            hasActivePage = true;
          }
        });

        if (hasActivePage) {
          dropdown.classList.add("open");
          const submenu = dropdown.querySelector(".sidebar-submenu");
          if (submenu) {
            submenu.style.maxHeight = `${submenu.scrollHeight}px`;
          }
        }
      });
    };

    // Attach click handlers
    const dropdownLinks = document.querySelectorAll(
      ".sidebar-menu .dropdown > a"
    );
    dropdownLinks.forEach((link) => {
      link.addEventListener("click", handleDropdownClick);
    });

    // Open active dropdown
    openActiveDropdown();

    // Cleanup
    return () => {
      dropdownLinks.forEach((link) => {
        link.removeEventListener("click", handleDropdownClick);
      });
    };
  }, [location.pathname]);

  return (
    <section
      className={isMobileMenuOpen ? "overlay active" : "overlay"}
      onClick={() => setIsMobileMenuOpen(false)}
    >
      {/* Sidebar */}
      <aside
        className={
          sidebarActive
            ? "sidebar active"
            : isMobileMenuOpen
            ? "sidebar sidebar-open"
            : "sidebar"
        }
      >
        <button
          onClick={mobileMenuControl}
          type="button"
          className="sidebar-close-btn"
        >
          <Icon icon="radix-icons:cross-2" />
        </button>
        <div>
          <Link to="/dashboard" className="sidebar-logo">
            <img
              src="/assets/images/logo.png"
              alt="Logo"
              className="light-logo"
            />
            <img
              src="/assets/images/logo-light.png"
              alt="Logo"
              className="dark-logo"
            />
            <img
              src="/assets/images/logo-icon.png"
              alt="Logo"
              className="logo-icon"
            />
          </Link>
        </div>
        <div className="sidebar-menu-area">
          <ul className="sidebar-menu" id="sidebar-menu">
            <li className="sidebar-menu-group-title">Main Menu</li>
            <li>
              <NavLink
                to="/dashboard"
                className={({ isActive }) => (isActive ? "active-page" : "")}
              >
                <Icon
                  icon="solar:home-smile-angle-bold"
                  className="menu-icon"
                />
                <span>Dashboard</span>
              </NavLink>
            </li>

            {/* Members Dropdown */}
            <li className="dropdown">
              <a href="javascript:void(0)">
                <Icon
                  icon="solar:users-group-rounded-bold"
                  className="menu-icon"
                />
                <span>Members</span>
              </a>
              <ul className="sidebar-submenu">
                <li>
                  <NavLink
                    to="/members/register"
                    className={({ isActive }) =>
                      isActive ? "active-page" : ""
                    }
                  >
                    <i className="ri-circle-fill circle-icon text-primary-600 w-auto"></i>
                    Register Member
                  </NavLink>
                </li>
                <li>
                  <NavLink
                    to="/members"
                    end
                    className={({ isActive }) =>
                      isActive ? "active-page" : ""
                    }
                  >
                    <i className="ri-circle-fill circle-icon text-primary-600 w-auto"></i>
                    View All Members
                  </NavLink>
                </li>
              </ul>
            </li>

            {/* Packages Link */}
            <li>
              <NavLink
                to="/packages"
                className={({ isActive }) => (isActive ? "active-page" : "")}
              >
                <Icon icon="solar:box-bold" className="menu-icon" />
                <span>Packages</span>
              </NavLink>
            </li>

            {/* Subscriptions Link */}
            <li>
              <NavLink
                to="/subscriptions"
                className={({ isActive }) => (isActive ? "active-page" : "")}
              >
                <Icon icon="solar:card-recive-bold" className="menu-icon" />
                <span>Subscriptions</span>
              </NavLink>
            </li>

            {/* Invoices Link */}
            <li>
              <NavLink
                to="/invoices"
                className={({ isActive }) => (isActive ? "active-page" : "")}
              >
                <Icon icon="solar:bill-list-bold" className="menu-icon" />
                <span>Invoices</span>
              </NavLink>
            </li>
          </ul>
        </div>
      </aside>

      {/* Main Content */}
      <main
        className={sidebarActive ? "dashboard-main active" : "dashboard-main"}
      >
        <div className="navbar-header">
          <div className="row align-items-center justify-content-between">
            <div className="col-auto">
              <div className="d-flex flex-wrap align-items-center gap-4">
                <button
                  type="button"
                  className="sidebar-toggle"
                  onClick={sidebarControl}
                >
                  {sidebarActive ? (
                    <Icon
                      icon="iconoir:arrow-right"
                      className="icon text-2xl non-active"
                    />
                  ) : (
                    <Icon
                      icon="heroicons:bars-3-solid"
                      className="icon text-2xl non-active"
                    />
                  )}
                </button>
                <button
                  onClick={mobileMenuControl}
                  type="button"
                  className="sidebar-mobile-toggle"
                >
                  <Icon icon="heroicons:bars-3-solid" className="icon" />
                </button>
              </div>
            </div>
            <div className="col-auto">
              <div className="d-flex flex-wrap align-items-center gap-3">
                {/* Theme Toggle */}
                <button
                  type="button"
                  className="w-40-px h-40-px bg-neutral-200 rounded-circle d-flex justify-content-center align-items-center"
                  onClick={toggleTheme}
                  title={
                    isDark ? "Switch to Light Mode" : "Switch to Dark Mode"
                  }
                >
                  <Icon
                    icon={isDark ? "solar:sun-bold" : "solar:moon-bold"}
                    className="icon text-2xl"
                  />
                </button>

                {/* User Profile Dropdown */}
                <div className="dropdown">
                  <button
                    className="d-flex justify-content-center align-items-center rounded-circle"
                    type="button"
                    data-bs-toggle="dropdown"
                  >
                    <img
                      src="/assets/images/user.png"
                      alt="User"
                      className="w-40-px h-40-px object-fit-cover rounded-circle"
                    />
                  </button>
                  <div className="dropdown-menu to-top dropdown-menu-sm">
                    <div className="py-12 px-16 radius-8 bg-primary-50 mb-16 d-flex align-items-center justify-content-between gap-2">
                      <div>
                        <h6 className="text-lg text-primary-light fw-semibold mb-2">
                          {user?.firstName} {user?.lastName}
                        </h6>
                        <span className="text-secondary-light fw-medium text-sm">
                          {user?.role?.replace("_", " ").toUpperCase()}
                        </span>
                      </div>
                    </div>
                    <ul className="to-top-list">
                      <li>
                        <Link
                          className="dropdown-item text-black px-0 py-8 hover-bg-transparent hover-text-primary d-flex align-items-center gap-3"
                          to="/my-profile"
                        >
                          <Icon
                            icon="solar:user-linear"
                            className="icon text-xl"
                          />
                          My Profile
                        </Link>
                      </li>
                      <li>
                        <button
                          className="dropdown-item text-black px-0 py-8 hover-bg-transparent hover-text-danger d-flex align-items-center gap-3 w-100 border-0 bg-transparent"
                          onClick={handleLogout}
                          style={{ cursor: "pointer" }}
                        >
                          <Icon icon="lucide:power" className="icon text-xl" />
                          Log Out
                        </button>
                      </li>
                    </ul>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </div>

        {/* Dashboard Body */}
        <div className="dashboard-main-body">{children}</div>

        {/* Footer */}
        <footer className="d-footer">
          <div className="row align-items-center justify-content-between">
            <div className="col-auto">
              <p className="mb-0">
                © 2025 University Gym ERP. All Rights Reserved.
              </p>
            </div>
            <div className="col-auto">
              <p className="mb-0">
                Powered by{" "}
                <span className="text-primary-600">Gym Management System</span>
              </p>
            </div>
          </div>
        </footer>
      </main>
    </section>
  );
};

export default GymLayout;
