import React, { useState, useEffect } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import { PDFViewer } from "@react-pdf/renderer";
import apiClient from "../../api/apiClient";
import GymInvoicePDF from "./GymInvoicePDF";
import "./GymInvoice.css"; // Keeping for container styles if any

const GymInvoice = () => {
  const { invoiceId } = useParams();
  const navigate = useNavigate();

  const [invoice, setInvoice] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");

  useEffect(() => {
    fetchInvoice();
  }, [invoiceId]);

  const fetchInvoice = async () => {
    try {
      setLoading(true);
      const response = await apiClient.get(`/invoices/${invoiceId}`);

      if (response.data.success) {
        setInvoice(response.data.data);
      } else {
        setError(response.data.message || "Failed to load invoice");
      }
    } catch (err) {
      console.error("Error fetching invoice:", err);
      const msg =
        err.response?.data?.message ||
        err.message ||
        "Failed to load invoice. Please try again.";
      setError(msg);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="dashboard-main-body">
        <div
          className="d-flex align-items-center justify-content-center"
          style={{ minHeight: "400px" }}
        >
          <div className="spinner-border text-primary" role="status">
            <span className="visually-hidden">Loading...</span>
          </div>
        </div>
      </div>
    );
  }

  if (error) {
    return (
      <div className="dashboard-main-body">
        <div className="alert alert-danger" role="alert">
          {error}
        </div>
        <button
          className="btn btn-primary"
          onClick={() => navigate("/subscriptions")}
        >
          <Icon icon="solar:arrow-left-outline" className="me-2" />
          Back to Subscriptions
        </button>
      </div>
    );
  }

  if (!invoice) {
    return (
      <div className="dashboard-main-body">
        <div className="alert alert-warning" role="alert">
          Invoice not found
        </div>
        <button
          className="btn btn-primary d-flex align-items-center gap-2"
          onClick={() => navigate("/subscriptions")}
        >
          <Icon icon="solar:arrow-left-outline" />
          Back to Subscriptions
        </button>
      </div>
    );
  }

  return (
    <div className="dashboard-main-body">
      {/* Action Buttons */}
      <div className="invoice-actions mb-3">
        <button
          className="btn btn-secondary d-flex align-items-center gap-2"
          onClick={() => navigate("/subscriptions")}
        >
          <Icon icon="solar:arrow-left-outline" />
          Back
        </button>
      </div>

      <div style={{ height: "100vh", width: "100%" }}>
        <PDFViewer
          width="100%"
          height="100%"
          className="app"
          showToolbar={true}
        >
          <GymInvoicePDF invoice={invoice} />
        </PDFViewer>
      </div>
    </div>
  );
};

export default GymInvoice;
