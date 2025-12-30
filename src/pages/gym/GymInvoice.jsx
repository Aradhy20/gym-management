import React, { useState, useEffect, useRef } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { Icon } from "@iconify/react";
import html2pdf from "html2pdf.js";
import apiClient from "../../api/apiClient";

const GymInvoice = () => {
  const { invoiceId } = useParams();
  const navigate = useNavigate();
  const invoiceRef = useRef(null);

  const [invoice, setInvoice] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [downloading, setDownloading] = useState(false);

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

  const handlePrint = () => {
    window.print();
  };

  const handleDownloadPDF = async () => {
    if (!invoiceRef.current) return;
    setDownloading(true);

    const element = invoiceRef.current;
    const opt = {
      margin: 0,
      filename: `Invoice_${invoice.invoiceNumber}.pdf`,
      image: { type: "jpeg", quality: 0.98 },
      html2canvas: { scale: 2, useCORS: true },
      jsPDF: { unit: "mm", format: "a4", orientation: "portrait" },
    };

    try {
      await html2pdf().set(opt).from(element).save();
    } catch (err) {
      console.error("PDF generation error:", err);
      // Fallback or error notification could go here
    } finally {
      setDownloading(false);
    }
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat("en-IN", {
      style: "currency",
      currency: "INR",
    }).format(amount);
  };

  const formatDate = (date) => {
    return new Date(date).toLocaleDateString("en-IN", {
      day: "2-digit",
      month: "2-digit",
      year: "numeric",
    });
  };

  const formatPaymentMethod = (method) => {
    const methods = {
      cash: "Cash",
      card: "Card",
      upi: "UPI",
      bank_transfer: "Bank Transfer",
    };
    return methods[method] || method;
  };

  const getStatusBadge = (status) => {
    const statusMap = {
      Paid: "status-paid",
      Unpaid: "status-unpaid",
      Partial: "status-partial",
    };
    return statusMap[status] || "status-unpaid";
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
          className="btn btn-primary"
          onClick={() => navigate("/subscriptions")}
        >
          <Icon icon="solar:arrow-left-outline" className="me-2" />
          Back to Subscriptions
        </button>
      </div>
    );
  }

  return (
    <div className="dashboard-main-body">
      {/* Action Buttons - Hidden on print */}
      <div className="invoice-actions">
        <button
          className="btn btn-secondary"
          onClick={() => navigate("/subscriptions")}
        >
          <Icon icon="solar:arrow-left-outline" className="me-2" />
          Back
        </button>
        <button
          className="btn btn-primary"
          onClick={handleDownloadPDF}
          disabled={downloading}
        >
          <Icon icon="heroicons-outline:download" className="me-2" />
          {downloading ? "Generating..." : "Download PDF"}
        </button>
        <button className="btn btn-success" onClick={handlePrint}>
          <Icon icon="basil:printer-outline" className="me-2" />
          Print
        </button>
      </div>

      {/* Invoice Layout */}
      <div className="invoice-wrapper" ref={invoiceRef}>
        <div className="invoice-header-bg">
          <div className="invoice-header-content">
            <div className="company-details">
              <h2>{invoice.branch.name}</h2>
              <p>Tagline Goes Here</p>
            </div>
            <div className="invoice-title">
              <h1>INVOICE</h1>
            </div>
          </div>
          <div className="invoice-meta">
            <div className="meta-row">
              <span className="meta-label">Invoice :</span>
              <span className="meta-value">#{invoice.invoiceNumber}</span>
            </div>
            <div className="meta-row">
              <span className="meta-label">Date :</span>
              <span className="meta-value">
                {formatDate(invoice.generatedAt)}
              </span>
            </div>
            <div className="meta-row">
              <span className="meta-label">Total Due :</span>
              <span className="meta-value">
                {formatCurrency(invoice.amounts.totalAmount)}
              </span>
            </div>
          </div>
        </div>

        <div className="invoice-body">
          <div className="client-section">
            <div className="payment-info">
              <div className="section-title">Payment Info:</div>
              <div className="info-group">
                <p>
                  <strong>Account No:</strong> 000 000 000 000
                </p>
                <p>
                  <strong>A/C Name:</strong> {invoice.branch.name}
                </p>
                <p>
                  <strong>Branch Details:</strong> {invoice.branch.address}
                </p>
              </div>
            </div>
            <div className="invoice-to">
              <div className="section-title">Invoice To:</div>
              <div className="info-group">
                <p style={{ fontSize: "16px", marginBottom: "8px" }}>
                  <strong>{invoice.member.name}</strong>
                </p>
                {invoice.member.address && <p>{invoice.member.address}</p>}
                <p>{invoice.member.phone}</p>
                <p>{invoice.member.email}</p>
              </div>
            </div>
          </div>

          <div className="invoice-table-container">
            <table className="invoice-table">
              <thead>
                <tr>
                  <th style={{ width: "60px" }}>SL.</th>
                  <th>Product Description</th>
                  <th style={{ width: "100px" }}>Price</th>
                  <th style={{ width: "100px", textAlign: "center" }}>
                    Qty/Days
                  </th>
                  <th style={{ width: "120px", textAlign: "right" }}>Total</th>
                </tr>
              </thead>
              <tbody>
                <tr>
                  <td>01.</td>
                  <td>
                    <strong>{invoice.package.name}</strong>
                    <div
                      style={{
                        fontSize: "12px",
                        color: "#666",
                        marginTop: "4px",
                      }}
                    >
                      {formatDate(invoice.subscription.startDate)} -{" "}
                      {formatDate(invoice.subscription.endDate)}
                    </div>
                  </td>
                  <td>{formatCurrency(invoice.package.basePrice)}</td>
                  <td style={{ textAlign: "center" }}>
                    {invoice.package.durationDays}
                  </td>
                  <td style={{ textAlign: "right" }}>
                    {formatCurrency(invoice.amounts.subtotal)}
                  </td>
                </tr>
              </tbody>
            </table>
          </div>

          <div className="invoice-summary-container">
            <div className="invoice-summary">
              <div className="summary-row">
                <span>Sub Total :</span>
                <span>{formatCurrency(invoice.amounts.subtotal)}</span>
              </div>
              <div className="summary-row">
                <span>Tax :</span>
                <span>{formatCurrency(invoice.amounts.taxAmount)}</span>
              </div>
              <div className="summary-row">
                <span>Discount :</span>
                <span>{formatCurrency(invoice.amounts.discountAmount)}</span>
              </div>
              <div className="summary-row">
                <span>Total :</span>
                <span>{formatCurrency(invoice.amounts.totalAmount)}</span>
              </div>
            </div>
          </div>

          <div className="invoice-footer-content">
            <div className="terms-section">
              <div className="section-title" style={{ color: "#333" }}>
                Terms & Conditions
              </div>
              <p>
                Lorem ipsum is simply dummy text of the printing and typesetting
                industry. Lorem Ipsum has been the industry's.
              </p>
            </div>
            <div className="signature-section">
              <div className="signature-line">Signature</div>
            </div>
          </div>
        </div>

        <div className="invoice-footer-bg">
          <p>Thank you for your business!</p>
        </div>
      </div>
    </div>
  );
};

export default GymInvoice;
