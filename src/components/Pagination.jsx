import React from "react";
import { Icon } from "@iconify/react";

const Pagination = ({ currentPage, totalPages, onPageChange }) => {
  if (totalPages <= 1) return null;

  const handlePageChange = (page) => {
    if (page >= 1 && page <= totalPages && page !== currentPage) {
      onPageChange(page);
    }
  };

  const renderPageNumbers = () => {
    const pages = [];
    const maxVisiblePages = 5; // Adjust as needed

    if (totalPages <= maxVisiblePages) {
      for (let i = 1; i <= totalPages; i++) {
        pages.push(i);
      }
    } else {
      // Always show first page
      pages.push(1);

      if (currentPage > 3) {
        pages.push("...");
      }

      // Show current page and neighbors
      const start = Math.max(2, currentPage - 1);
      const end = Math.min(totalPages - 1, currentPage + 1);

      for (let i = start; i <= end; i++) {
        pages.push(i);
      }

      if (currentPage < totalPages - 2) {
        pages.push("...");
      }

      // Always show last page
      pages.push(totalPages);
    }

    return pages.map((page, index) => {
      if (page === "...") {
        return (
          <li key={`ellipsis-${index}`} className="page-item disabled">
            <span className="page-link bg-base text-secondary-light fw-medium radius-8 border-0 py-10 d-flex align-items-center justify-content-center h-48-px w-48-px">
              ...
            </span>
          </li>
        );
      }

      return (
        <li key={page} className="page-item">
          <button
            className={`page-link fw-medium radius-8 border-0 py-10 d-flex align-items-center justify-content-center h-48-px w-48-px ${
              currentPage === page
                ? "bg-primary-600 text-white"
                : "bg-primary-50 text-secondary-light"
            }`}
            onClick={() => handlePageChange(page)}
          >
            {page}
          </button>
        </li>
      );
    });
  };

  return (
    <ul className="pagination d-flex flex-wrap align-items-center gap-2 justify-content-center mt-3">
      <li className="page-item">
        <button
          className="page-link bg-primary-50 text-secondary-light fw-medium radius-8 border-0 py-10 d-flex align-items-center justify-content-center h-48-px w-48-px"
          onClick={() => handlePageChange(currentPage - 1)}
          disabled={currentPage === 1}
        >
          <Icon icon="ep:d-arrow-left" className="text-xl" />
        </button>
      </li>

      {renderPageNumbers()}

      <li className="page-item">
        <button
          className="page-link bg-primary-50 text-secondary-light fw-medium radius-8 border-0 py-10 d-flex align-items-center justify-content-center h-48-px w-48-px"
          onClick={() => handlePageChange(currentPage + 1)}
          disabled={currentPage === totalPages}
        >
          <Icon icon="ep:d-arrow-right" className="text-xl" />
        </button>
      </li>
    </ul>
  );
};

export default Pagination;
