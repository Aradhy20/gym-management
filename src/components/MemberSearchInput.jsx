import React, { useState, useEffect, useRef } from "react";
import { Icon } from "@iconify/react";
import memberService from "../api/memberService";

const MemberSearchInput = ({
  branchId,
  value,
  onChange,
  disabled = false,
  required = false,
}) => {
  const [searchQuery, setSearchQuery] = useState("");
  const [results, setResults] = useState([]);
  const [loading, setLoading] = useState(false);
  const [showDropdown, setShowDropdown] = useState(false);
  const [selectedMember, setSelectedMember] = useState(null);
  const [highlightedIndex, setHighlightedIndex] = useState(-1);
  const dropdownRef = useRef(null);
  const inputRef = useRef(null);
  const searchTimeoutRef = useRef(null);

  // Close dropdown when clicking outside
  useEffect(() => {
    const handleClickOutside = (event) => {
      if (dropdownRef.current && !dropdownRef.current.contains(event.target)) {
        setShowDropdown(false);
      }
    };

    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  // Search members with debouncing
  useEffect(() => {
    if (!branchId) {
      setResults([]);
      return;
    }

    if (selectedMember) {
      return;
    }

    if (searchQuery.trim().length < 2) {
      setResults([]);
      setShowDropdown(false);
      return;
    }

    // Clear previous timeout
    if (searchTimeoutRef.current) {
      clearTimeout(searchTimeoutRef.current);
    }

    // Set new timeout for debouncing
    searchTimeoutRef.current = setTimeout(async () => {
      setLoading(true);
      try {
        const response = await memberService.getAll({
          search: searchQuery,
          branchId: branchId,
          isActive: "true",
          limit: 10,
        });

        if (response.success) {
          setResults(response.data || []);
          setShowDropdown(true);
        }
      } catch (error) {
        console.error("Failed to search members:", error);
        setResults([]);
      } finally {
        setLoading(false);
      }
    }, 300); // 300ms debounce

    return () => {
      if (searchTimeoutRef.current) {
        clearTimeout(searchTimeoutRef.current);
      }
    };
  }, [searchQuery, branchId, selectedMember]);

  // Handle member selection
  const handleSelectMember = (member) => {
    setSelectedMember(member);
    setSearchQuery(
      `${member.firstName} ${member.lastName} - ${member.phone || "N/A"}`,
    );
    setShowDropdown(false);
    setHighlightedIndex(-1);
    onChange(member.id, member);
  };

  // Handle clear selection
  const handleClear = () => {
    setSelectedMember(null);
    setSearchQuery("");
    setResults([]);
    setShowDropdown(false);
    setHighlightedIndex(-1);
    onChange("", null);
    inputRef.current?.focus();
  };

  // Handle keyboard navigation
  const handleKeyDown = (e) => {
    if (!showDropdown || results.length === 0) return;

    switch (e.key) {
      case "ArrowDown":
        e.preventDefault();
        setHighlightedIndex((prev) =>
          prev < results.length - 1 ? prev + 1 : prev,
        );
        break;
      case "ArrowUp":
        e.preventDefault();
        setHighlightedIndex((prev) => (prev > 0 ? prev - 1 : 0));
        break;
      case "Enter":
        e.preventDefault();
        if (highlightedIndex >= 0 && highlightedIndex < results.length) {
          handleSelectMember(results[highlightedIndex]);
        }
        break;
      case "Escape":
        setShowDropdown(false);
        setHighlightedIndex(-1);
        break;
      default:
        break;
    }
  };

  return (
    <div className="position-relative" ref={dropdownRef}>
      <div className="input-group">
        <span className="input-group-text bg-white">
          <Icon icon="solar:user-bold" width="20" />
        </span>
        <input
          ref={inputRef}
          type="text"
          className="form-control"
          placeholder="Search member by name or phone..."
          value={searchQuery}
          onChange={(e) => {
            setSearchQuery(e.target.value);
            if (selectedMember) {
              setSelectedMember(null);
              onChange("", null); // Clear parent selection
            }
          }}
          onKeyDown={handleKeyDown}
          disabled={disabled || !branchId}
          required={required && !selectedMember}
          autoComplete="off"
        />
        {selectedMember && (
          <button
            type="button"
            className="btn btn-outline-secondary"
            onClick={handleClear}
            disabled={disabled}
          >
            <Icon icon="solar:close-circle-bold" width="20" />
          </button>
        )}
        {loading && (
          <span className="input-group-text bg-white">
            <div
              className="spinner-border spinner-border-sm text-primary"
              role="status"
            >
              <span className="visually-hidden">Loading...</span>
            </div>
          </span>
        )}
      </div>

      {/* Dropdown Results */}
      {showDropdown && results.length > 0 && (
        <div
          className="position-absolute w-100 mt-2 bg-white border-0 rounded-3 shadow-lg"
          style={{
            maxHeight: "400px",
            overflowY: "auto",
            zIndex: 1050,
            boxShadow: "0 8px 24px rgba(0,0,0,0.12)",
          }}
        >
          <div className="p-2">
            {results.map((member, index) => (
              <div
                key={member.id}
                className={`rounded-3 p-3 mb-1 transition-all ${
                  highlightedIndex === index
                    ? "bg-primary text-white"
                    : "hover-bg-neutral-50"
                }`}
                onClick={() => handleSelectMember(member)}
                onMouseEnter={() => setHighlightedIndex(index)}
                style={{
                  cursor: "pointer",
                  transition: "all 0.2s ease",
                }}
              >
                <div className="d-flex align-items-center gap-3">
                  {/* Avatar */}
                  <div
                    className={`d-flex align-items-center justify-content-center rounded-circle ${
                      highlightedIndex === index
                        ? "bg-white bg-opacity-25"
                        : "bg-primary-100"
                    }`}
                    style={{
                      width: "44px",
                      height: "44px",
                      flexShrink: 0,
                    }}
                  >
                    <Icon
                      icon="solar:user-bold"
                      width="22"
                      className={
                        highlightedIndex === index
                          ? "text-white"
                          : "text-primary-600"
                      }
                    />
                  </div>

                  {/* Member Info */}
                  <div className="flex-grow-1 min-w-0">
                    <div
                      className={`fw-semibold mb-1 ${
                        highlightedIndex === index
                          ? "text-white"
                          : "text-neutral-900"
                      }`}
                    >
                      {member.firstName} {member.lastName}
                    </div>
                    <div className="d-flex flex-column gap-1">
                      <div
                        className={`small d-flex align-items-center gap-2 ${
                          highlightedIndex === index
                            ? "text-white text-opacity-90"
                            : "text-neutral-600"
                        }`}
                      >
                        <Icon icon="solar:phone-bold" width="14" />
                        <span>{member.phone || "N/A"}</span>
                        {member.memberType !== "Relative" &&
                          member.universityCode && (
                            <>
                              <span className="opacity-50">•</span>
                              <Icon icon="solar:card-bold" width="14" />
                              <span>{member.universityCode}</span>
                            </>
                          )}
                      </div>
                    </div>
                  </div>

                  {/* Member Type Badge */}
                  {member.memberType && (
                    <span
                      className={`badge px-3 py-2 rounded-pill fw-medium ${
                        highlightedIndex === index
                          ? "bg-white bg-opacity-25 text-white"
                          : "bg-warning-100 text-warning-600"
                      }`}
                      style={{ fontSize: "11px" }}
                    >
                      {member.memberType}
                    </span>
                  )}
                </div>
              </div>
            ))}
          </div>
        </div>
      )}

      {/* No Results Message */}
      {showDropdown &&
        !loading &&
        results.length === 0 &&
        searchQuery.length >= 2 && (
          <div
            className="position-absolute w-100 mt-1 bg-white border rounded shadow-sm p-3 text-center text-muted"
            style={{ zIndex: 1050 }}
          >
            <Icon icon="solar:user-cross-bold" width="32" className="mb-2" />
            <div>No members found</div>
          </div>
        )}

      {/* Helper Text */}
      {!branchId && (
        <small className="text-muted">Please select a branch first</small>
      )}
    </div>
  );
};

export default MemberSearchInput;
