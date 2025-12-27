import React from "react";
import { Icon } from "@iconify/react";
import { Link } from "react-router-dom";

const Unauthorized = () => {
  return (
    <section
      className="error bg-base d-flex align-items-center justify-content-center"
      style={{ minHeight: "100vh" }}
    >
      <div className="container">
        <div className="row justify-content-center">
          <div className="col-lg-6 text-center">
            <div className="mb-40">
              <Icon
                icon="solar:shield-warning-bold"
                className="text-danger-main"
                style={{ fontSize: "120px" }}
              />
            </div>
            <h1 className="mb-16 text-danger-main">403</h1>
            <h4 className="mb-16">Access Denied</h4>
            <p className="text-secondary-light mb-32">
              You don't have permission to access this page. Please contact your
              administrator if you believe this is a mistake.
            </p>
            <Link to="/dashboard" className="btn btn-primary px-24 py-12">
              <Icon icon="solar:home-2-bold" className="me-2" />
              Go to Dashboard
            </Link>
          </div>
        </div>
      </div>
    </section>
  );
};

export default Unauthorized;
