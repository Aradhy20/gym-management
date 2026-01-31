import React, { useState, useEffect } from "react";
import { Link, useNavigate, useLocation } from "react-router-dom";
import { Icon } from "@iconify/react";
import memberService from "../../api/memberService";
import branchService from "../../api/branchService";
import { useAuth } from "../../context/AuthContext";
import { toast } from "react-toastify";
import BulkImportModal from "../../components/BulkImportModal";

const MemberList = () => {
  const { can } = useAuth();
  const navigate = useNavigate();
  const location = useLocation();
  const [members, setMembers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [pagination, setPagination] = useState({
    page: 1,
    limit: 10,
    total: 0,
  });
  const [search, setSearch] = useState("");
  const [memberType, setMemberType] = useState("");
  const [gender, setGender] = useState("");
  const [isActive, setIsActive] = useState("");
  const [branchId, setBranchId] = useState("");
  const [branches, setBranches] = useState([]);
  const [error, setError] = useState("");
  const [showBulkImport, setShowBulkImport] = useState(false);

  // Fetch branches on mount
  useEffect(() => {
    const fetchBranches = async () => {
      try {
        const response = await branchService.getAll();
        if (response.success) {
          setBranches(response.data);
        }
      } catch (err) {
        console.error("Failed to fetch branches:", err);
      }
    };
    fetchBranches();
  }, []);

  // Check for success message from redirect
  useEffect(() => {
    if (location.state?.message) {
      toast.success(location.state.message);
      // Clear state to prevent toast on refresh
      window.history.replaceState({}, document.title);
    }
  }, [location.state]);

  useEffect(() => {
    fetchMembers();
  }, [pagination.page, search, memberType, gender, isActive, branchId]);

  const fetchMembers = async () => {
    try {
      setLoading(true);
      const response = await memberService.getAll({
        page: pagination.page,
        limit: pagination.limit,
        search,
        memberType,
        gender,
        isActive,
        branchId,
      });

      if (response.success) {
        setMembers(response.data);
        setPagination((prev) => ({
          ...prev,
          total: response.pagination.total,
        }));
      }
    } catch (err) {
      setError(err.response?.data?.message || "Failed to fetch members");
    } finally {
      setLoading(false);
    }
  };

  const handleSearch = (e) => {
    setSearch(e.target.value);
    setPagination((prev) => ({ ...prev, page: 1 }));
  };

  const handleTypeFilter = (e) => {
    setMemberType(e.target.value);
    setPagination((prev) => ({ ...prev, page: 1 }));
  };

  const handleViewProfile = (id) => {
    navigate(`/members/${id}`);
  };

  const handleSync = async (id) => {
    try {
      toast.info("Syncing...", { autoClose: 1000 });
      const response = await memberService.syncWithMainApp(id);
      if (response.success) {
        toast.success("Synced successfully");
        fetchMembers(); // Refresh list to update status
      }
    } catch (err) {
      console.error("Sync failed:", err);
      toast.error(err.response?.data?.message || "Sync failed");
    }
  };

  const totalPages = Math.ceil(pagination.total / pagination.limit);

  return (
    <div className="card h-100 p-0 radius-12">
      <div className="card-header border-bottom bg-base py-16 px-24 d-flex align-items-center flex-wrap gap-3 justify-content-between">
        <div className="d-flex align-items-center flex-wrap gap-3">
          <span className="text-md fw-medium text-secondary-light mb-0">
            Show
          </span>
          <select
            className="form-select form-select-sm w-auto ps-12 py-6 radius-12 h-40-px"
            value={pagination.limit}
            onChange={(e) =>
              setPagination((prev) => ({
                ...prev,
                limit: parseInt(e.target.value),
                page: 1,
                // fix: reset page to 1 on limit change, logic already correct
              }))
            }
          >
            <option value="10">10</option>
            <option value="20">20</option>
            <option value="50">50</option>
          </select>
          <span className="text-md fw-medium text-secondary-light mb-0">
            entries
          </span>

          <select
            className="form-select form-select-sm w-auto ps-12 py-6 radius-12 h-40-px"
            value={memberType}
            onChange={handleTypeFilter}
          >
            <option value="">All Types</option>
            <option value="Student">Student</option>
            <option value="Employee">Employee</option>
            <option value="Relative">Relative</option>
          </select>

          <select
            className="form-select form-select-sm w-auto ps-12 py-6 radius-12 h-40-px"
            value={gender}
            onChange={(e) => {
              setGender(e.target.value);
              setPagination((prev) => ({ ...prev, page: 1 }));
            }}
          >
            <option value="">All Genders</option>
            <option value="Male">Male</option>
            <option value="Female">Female</option>
            <option value="Other">Other</option>
          </select>

          <select
            className="form-select form-select-sm w-auto ps-12 py-6 radius-12 h-40-px"
            value={isActive}
            onChange={(e) => {
              setIsActive(e.target.value);
              setPagination((prev) => ({ ...prev, page: 1 }));
            }}
          >
            <option value="">All Status</option>
            <option value="true">Active Only</option>
            <option value="false">Inactive Only</option>
          </select>

          <select
            className="form-select form-select-sm w-auto ps-12 py-6 radius-12 h-40-px"
            value={branchId}
            onChange={(e) => {
              setBranchId(e.target.value);
              setPagination((prev) => ({ ...prev, page: 1 }));
            }}
          >
            <option value="">All Branches</option>
            {branches.map((branch) => (
              <option key={branch.id} value={branch.id}>
                {branch.name}
              </option>
            ))}
          </select>
        </div>
        <div className="d-flex align-items-center flex-wrap gap-3">
          <div className="navbar-search">
            <input
              type="text"
              className="bg-base h-40-px w-auto"
              placeholder="Search members..."
              value={search}
              onChange={handleSearch}
            />
            <Icon icon="ion:search-outline" className="icon" />
          </div>
          {/* Bulk Import Button */}
          {can("member.bulk_upload") && (
            <button
              onClick={() => setShowBulkImport(true)}
              className="btn btn-outline-primary text-sm btn-sm px-12 py-12 radius-8 d-flex align-items-center gap-2"
            >
              <Icon
                icon="solar:upload-minimalistic-bold"
                className="icon text-xl line-height-1"
              />
              Bulk Import
            </button>
          )}

          {can("member.create") && (
            <Link
              to="/members/register"
              className="btn btn-primary text-sm btn-sm px-12 py-12 radius-8 d-flex align-items-center gap-2"
            >
              <Icon
                icon="ic:baseline-plus"
                className="icon text-xl line-height-1"
              />
              Add New Member
            </Link>
          )}
        </div>
      </div>

      <div className="card-body p-24">
        {error && (
          <div className="alert alert-danger" role="alert">
            {error}
          </div>
        )}

        {loading ? (
          <div className="text-center py-5">
            <div className="spinner-border text-primary" role="status">
              <span className="visually-hidden">Loading...</span>
            </div>
          </div>
        ) : (
          <>
            <div className="table-responsive scroll-sm">
              <table className="table bordered-table sm-table mb-0">
                <thead>
                  <tr>
                    <th scope="col">
                      <div className="d-flex align-items-center gap-10">
                        <div className="form-check style-check d-flex align-items-center">
                          <input
                            className="form-check-input radius-4 border input-form-dark"
                            type="checkbox"
                          />
                        </div>
                        S.L
                      </div>
                    </th>
                    <th scope="col">Member</th>
                    <th scope="col">
                      Code
                      {/* TODO: Add Sync Status Icon here if needed */}
                    </th>
                    <th scope="col">Type</th>
                    <th scope="col">Contact</th>
                    <th scope="col">Branch</th>
                    <th scope="col">Gender</th>
                    <th scope="col">Status</th>
                    <th scope="col" className="text-center">
                      Action
                    </th>
                  </tr>
                </thead>
                <tbody>
                  {members.map((member, index) => (
                    <tr key={member.id}>
                      <td>
                        <div className="d-flex align-items-center gap-10">
                          <div className="form-check style-check d-flex align-items-center">
                            <input
                              className="form-check-input radius-4 border border-neutral-400"
                              type="checkbox"
                            />
                          </div>
                          {(pagination.page - 1) * pagination.limit + index + 1}
                        </div>
                      </td>
                      <td>
                        <div className="d-flex align-items-center">
                          <div
                            style={{
                              width: "48px",
                              height: "48px",
                              borderRadius: "50%",
                              backgroundColor: member.profilePhotoUrl
                                ? "transparent"
                                : "#6366f1",
                              display: "flex",
                              alignItems: "center",
                              justifyContent: "center",
                              flexShrink: 0,
                              overflow: "hidden",
                              marginRight: "12px",
                            }}
                          >
                            {member.profilePhotoUrl ? (
                              <img
                                src={`${import.meta.env.VITE_API_BASE_URL.replace(
                                  /\/api\/?$/,
                                  "",
                                )}${member.profilePhotoUrl?.replace(
                                  /^\/api/,
                                  "",
                                )}`}
                                alt={member.firstName}
                                style={{
                                  width: "100%",
                                  height: "100%",
                                  objectFit: "cover",
                                }}
                              />
                            ) : (
                              <span
                                style={{
                                  color: "white",
                                  fontSize: "16px",
                                  fontWeight: "600",
                                  textTransform: "uppercase",
                                }}
                              >
                                {member.firstName?.charAt(0)}
                                {member.lastName?.charAt(0)}
                              </span>
                            )}
                          </div>
                          <div className="flex-grow-1">
                            <div className="d-flex align-items-center gap-1">
                              <span className="text-md mb-0 fw-normal text-secondary-light">
                                {member.firstName} {member.lastName}
                              </span>
                              {/* {!member.authUserId &&
                                member.memberType !== "Relative" && (
                                  <span
                                    className="text-warning-main"
                                    title="Not Synced with Main App"
                                  >
                                    <Icon
                                      icon="solar:danger-triangle-bold"
                                      width="16"
                                    />
                                  </span>
                                )} */}
                            </div>
                            <span className="text-xs text-secondary-light fw-normal d-block">
                              {member.email}
                            </span>
                          </div>
                        </div>
                      </td>
                      <td>
                        <span className="text-md mb-0 fw-normal text-secondary-light">
                          {member.universityCode || "N/A"}
                        </span>
                      </td>
                      <td>
                        <span className="badge text-sm fw-semibold text-primary-600 bg-primary-100 px-20 py-9 radius-4">
                          {member.memberType}
                        </span>
                      </td>
                      <td>
                        <span className="text-md mb-0 fw-normal text-secondary-light">
                          {member.phone || "N/A"}
                        </span>
                      </td>
                      <td>
                        <span className="text-md mb-0 fw-normal text-secondary-light">
                          {member.branchName || "N/A"}
                        </span>
                      </td>
                      <td>
                        <span className="text-md mb-0 fw-normal text-secondary-light">
                          {member.gender || "N/A"}
                        </span>
                      </td>
                      <td>
                        {member.isActive ? (
                          <span className="badge text-sm fw-semibold text-success-600 bg-success-100 px-20 py-9 radius-4 text-white">
                            Active
                          </span>
                        ) : (
                          <span className="badge text-sm fw-semibold text-danger-600 bg-danger-100 px-20 py-9 radius-4 text-white">
                            Inactive
                          </span>
                        )}
                      </td>
                      <td className="text-center">
                        <div className="d-flex align-items-center gap-2 justify-content-center">
                          {can("member.sync") &&
                            !member.authUserId &&
                            member.memberType !== "Relative" && (
                              <button
                                type="button"
                                className="btn btn-sm btn-warning-main radius-8 px-12 py-11 d-flex align-items-center gap-2"
                                onClick={() => handleSync(member.id)}
                                title="Sync with Main App"
                              >
                                <Icon icon="lucide:refresh-cw" width="16" />
                                Sync
                              </button>
                            )}
                          <button
                            type="button"
                            className="btn btn-sm btn-primary-600 radius-8 px-20 py-11"
                            onClick={() => handleViewProfile(member.id)}
                          >
                            View Profile
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Pagination */}
            <div className="d-flex align-items-center justify-content-between flex-wrap gap-2 mt-24">
              <span className="text-secondary-light fw-medium">
                Showing {(pagination.page - 1) * pagination.limit + 1} to{" "}
                {Math.min(pagination.page * pagination.limit, pagination.total)}{" "}
                of {pagination.total} entries
              </span>
              <ul className="pagination d-flex flex-wrap align-items-center gap-2 justify-content-center">
                <li className="page-item">
                  <button
                    className="page-link bg-neutral-200 text-secondary-light fw-semibold radius-8 border-0 d-flex align-items-center justify-content-center h-32-px w-32-px text-md"
                    disabled={pagination.page === 1}
                    onClick={() =>
                      setPagination((prev) => ({
                        ...prev,
                        page: prev.page - 1,
                      }))
                    }
                  >
                    <Icon icon="ep:d-arrow-left" />
                  </button>
                </li>
                {[...Array(totalPages)].map((_, i) => (
                  <li className="page-item" key={i + 1}>
                    <button
                      className={`page-link ${
                        pagination.page === i + 1
                          ? "bg-primary-600 text-white"
                          : "bg-neutral-200 text-secondary-light"
                      } fw-semibold radius-8 border-0 d-flex align-items-center justify-content-center h-32-px w-32-px`}
                      onClick={() =>
                        setPagination((prev) => ({ ...prev, page: i + 1 }))
                      }
                    >
                      {i + 1}
                    </button>
                  </li>
                ))}
                <li className="page-item">
                  <button
                    className="page-link bg-neutral-200 text-secondary-light fw-semibold radius-8 border-0 d-flex align-items-center justify-content-center h-32-px w-32-px text-md"
                    disabled={pagination.page === totalPages}
                    onClick={() =>
                      setPagination((prev) => ({
                        ...prev,
                        page: prev.page + 1,
                      }))
                    }
                  >
                    <Icon icon="ep:d-arrow-right" />
                  </button>
                </li>
              </ul>
            </div>
          </>
        )}
      </div>

      <BulkImportModal
        show={showBulkImport}
        onClose={() => setShowBulkImport(false)}
        onSuccess={() => {
          setShowBulkImport(false);
          fetchMembers(); // Refresh list
        }}
      />
    </div>
  );
};

export default MemberList;
