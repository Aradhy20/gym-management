import React, { useState } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import memberService from "../api/memberService";

const BulkImportModal = ({ show, onClose, onSuccess }) => {
  const [file, setFile] = useState(null);
  const [uploading, setUploading] = useState(false);
  const [results, setResults] = useState(null); // { success: number, failed: number, errors: [] }

  if (!show) return null;

  const handleFileChange = (e) => {
    const selectedFile = e.target.files[0];
    if (selectedFile) {
      if (
        selectedFile.type ===
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" ||
        selectedFile.name.endsWith(".xlsx") ||
        selectedFile.name.endsWith(".csv")
      ) {
        setFile(selectedFile);
        setResults(null);
      } else {
        toast.error("Please select a valid Excel (.xlsx) file");
        e.target.value = null; // Reset
      }
    }
  };

  const handleDownloadTemplate = async () => {
    try {
      const blob = await memberService.downloadTemplate();
      const url = window.URL.createObjectURL(new Blob([blob]));
      const link = document.createElement("a");
      link.href = url;
      link.setAttribute("download", "Members_Import_Template.xlsx");
      document.body.appendChild(link);
      link.click();
      link.remove();
    } catch (error) {
      console.error("Template download failed:", error);
      toast.error("Failed to download template");
    }
  };

  const handleUpload = async () => {
    if (!file) return;

    try {
      setUploading(true);
      const formData = new FormData();
      formData.append("file", file);

      const response = await memberService.bulkUpload(formData);

      if (response && response.results) {
        setResults(response.results);
        if (response.results.success > 0) {
          toast.success(
            `Successfully imported ${response.results.success} members.`,
          );
          if (onSuccess) onSuccess();
        }
        if (response.results.failed > 0) {
          toast.warning(
            `${response.results.failed} rows failed. Check the error list.`,
          );
        }
      }
    } catch (error) {
      console.error("Upload failed:", error);
      toast.error(error.response?.data?.message || "Upload failed");
    } finally {
      setUploading(false);
    }
  };

  const handleClose = () => {
    setFile(null);
    setResults(null);
    onClose();
  };

  return (
    <div
      className="modal fade show d-block"
      tabIndex="-1"
      style={{ backgroundColor: "rgba(0,0,0,0.5)" }}
    >
      <div className="modal-dialog modal-dialog-centered modal-lg">
        <div className="modal-content radius-16">
          <div className="modal-header">
            <h5 className="modal-title">Bulk Import Members</h5>
            <button
              type="button"
              className="btn-close"
              onClick={handleClose}
              disabled={uploading}
            ></button>
          </div>
          <div className="modal-body">
            {!results ? (
              <div className="text-center py-4">
                <div className="mb-4">
                  <Icon
                    icon="vscode-icons:file-type-excel"
                    width="64"
                    height="64"
                  />
                  <p className="mt-3 text-secondary-light">
                    Upload an Excel file to import members in bulk.
                  </p>
                </div>

                <div className="d-flex justify-content-center gap-3 mb-4">
                  <button
                    type="button"
                    className="btn btn-outline-primary d-flex align-items-center gap-2"
                    onClick={handleDownloadTemplate}
                    disabled={uploading}
                  >
                    <Icon icon="solar:download-minimalistic-bold" />
                    Download Template
                  </button>
                  <div className="position-relative">
                    <input
                      type="file"
                      className="d-none"
                      id="bulk-file-input"
                      accept=".xlsx, .csv"
                      onChange={handleFileChange}
                      disabled={uploading}
                    />
                    <label
                      htmlFor="bulk-file-input"
                      className="btn btn-primary d-flex align-items-center gap-2"
                      style={{ cursor: "pointer" }}
                    >
                      <Icon icon="solar:upload-minimalistic-bold" />
                      {file ? "Change File" : "Select File"}
                    </label>
                  </div>
                </div>

                {file && (
                  <div className="alert alert-info d-flex align-items-center justify-content-between">
                    <span>
                      Selected: <strong>{file.name}</strong>
                    </span>
                    <button
                      className="btn btn-sm btn-success"
                      onClick={handleUpload}
                      disabled={uploading}
                    >
                      {uploading ? "Importing..." : "Start Import"}
                    </button>
                  </div>
                )}
              </div>
            ) : (
              <div>
                <div className="row text-center mb-4">
                  <div className="col-3">
                    <div className="p-3 bg-neutral-100 radius-8">
                      <h4 className="mb-1">{results.total}</h4>
                      <p className="mb-0 text-sm text-secondary-light">Total</p>
                    </div>
                  </div>
                  <div className="col-3">
                    <div className="p-3 bg-success-100 text-success-600 radius-8">
                      <h4 className="mb-1">{results.success}</h4>
                      <p className="mb-0 text-sm">Success</p>
                    </div>
                  </div>
                  <div className="col-3">
                    <div className="p-3 bg-warning-100 text-warning-600 radius-8">
                      <h4 className="mb-1">{results.skipped}</h4>
                      <p className="mb-0 text-sm">Skipped</p>
                    </div>
                  </div>
                  <div className="col-3">
                    <div className="p-3 bg-danger-100 text-danger-600 radius-8">
                      <h4 className="mb-1">{results.failed}</h4>
                      <p className="mb-0 text-sm">Failed</p>
                    </div>
                  </div>
                </div>

                {results.errors.length > 0 && (
                  <>
                    <h6 className="mb-3 text-danger-600">Error Report</h6>
                    <div
                      className="table-responsive bg-base radius-8 border"
                      style={{ maxHeight: "300px", overflowY: "auto" }}
                    >
                      <table className="table table-sm mb-0">
                        <thead className="sticky-top bg-base">
                          <tr>
                            <th>Row</th>
                            <th>Email</th>
                            <th>Error</th>
                          </tr>
                        </thead>
                        <tbody>
                          {results.errors.map((err, idx) => (
                            <tr key={idx}>
                              <td>{err.row}</td>
                              <td>{err.email || "N/A"}</td>
                              <td className="text-danger-600 font-monospace text-sm">
                                {err.message}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </>
                )}
              </div>
            )}
          </div>
          <div className="modal-footer">
            <button
              type="button"
              className="btn btn-secondary"
              onClick={handleClose}
              disabled={uploading}
            >
              Close
            </button>
          </div>
        </div>
      </div>
    </div>
  );
};

export default BulkImportModal;
