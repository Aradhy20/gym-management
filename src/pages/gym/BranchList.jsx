import React, { useState, useEffect } from "react";
import { Icon } from "@iconify/react";
import { toast } from "react-toastify";
import branchService from "../../api/branchService";
import BranchFormModal from "../../components/BranchFormModal";
import { useAuth } from "../../context/AuthContext";

const BranchList = () => {
  const { user, can } = useAuth();
  const [branches, setBranches] = useState([]);
  const [loading, setLoading] = useState(true);
  const [search, setSearch] = useState("");
  const [pagination, setPagination] = useState({
    page: 1,
    limit: 10,
    total: 0,
  });

  const [showModal, setShowModal] = useState(false);
  const [selectedBranch, setSelectedBranch] = useState(null);

  // Check permissions
  const canManageBranches = can("data.access_all"); // Or specific branch.manage permission if available

  const fetchBranches = async () => {
    try {
      setLoading(true);
      const response = await branchService.getAll({
        page: pagination.page,
        limit: pagination.limit,
        search,
      });

      if (response.success) {
        setBranches(response.data);
        setPagination((prev) => ({
          ...prev,
          total: response.pagination.total,
        }));
      }
    } catch (err) {
      console.error("Failed to fetch branches:", err);
      toast.error("Failed to load branches");
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchBranches();
  }, [pagination.page, pagination.limit, search]);

  const handleSearch = (e) => {
    setSearch(e.target.value);
    setPagination((prev) => ({ ...prev, page: 1 }));
  };

  const handleCreate = () => {
    setSelectedBranch(null);
    setShowModal(true);
  };

  const handleEdit = (branch) => {
    setSelectedBranch(branch);
    setShowModal(true);
  };

  const handleDelete = async (id) => {
    if (!window.confirm("Are you sure you want to deactivate this branch?"))
      return;
    try {
      await branchService.delete(id);
      toast.success("Branch deactivated successfully");
      fetchBranches();
    } catch (err) {
      toast.error(err.response?.data?.message || "Failed to delete branch");
    }
  };

  const totalPages = Math.ceil(pagination.total / pagination.limit);

  return (
    <>
      <div className="d-flex flex-wrap align-items-center justify-content-between gap-3 mb-24">
        <h6 className="fw-semibold mb-0">Branch Management</h6>
        <ul className="d-flex align-items-center gap-2">
          <li className="fw-medium">
            <span className="text-secondary-light">Dashboard /</span>
          </li>
          <li className="fw-medium">Branches</li>
        </ul>
      </div>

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
          </div>
          <div className="d-flex align-items-center flex-wrap gap-3">
            <div className="navbar-search">
              <input
                type="text"
                className="bg-base h-40-px w-auto"
                placeholder="Search branches..."
                value={search}
                onChange={handleSearch}
              />
              <Icon icon="ion:search-outline" className="icon" />
            </div>
            {canManageBranches && (
              <button
                type="button"
                className="btn btn-primary text-sm btn-sm px-12 py-12 radius-8 d-flex align-items-center gap-2"
                onClick={handleCreate}
              >
                <Icon
                  icon="ic:baseline-plus"
                  className="icon text-xl line-height-1"
                />
                Add New Branch
              </button>
            )}
          </div>
        </div>

        <div className="card-body p-24">
          {loading ? (
            <div className="text-center py-5">
              <div className="spinner-border text-primary" role="status">
                <span className="visually-hidden">Loading...</span>
              </div>
            </div>
          ) : (
            <div className="table-responsive scroll-sm">
              <table className="table bordered-table sm-table mb-0">
                <thead>
                  <tr>
                    <th scope="col">Code</th>
                    <th scope="col">Name</th>
                    <th scope="col">Manager</th>
                    <th scope="col">Contact</th>
                    <th scope="col">Status</th>
                    {canManageBranches && (
                      <th scope="col" className="text-center">
                        Action
                      </th>
                    )}
                  </tr>
                </thead>
                <tbody>
                  {branches.length > 0 ? (
                    branches.map((branch) => (
                      <tr key={branch.id}>
                        <td>
                          <span className="fw-medium text-secondary-light">
                            {branch.code}
                          </span>
                        </td>
                        <td>
                          <div className="d-flex flex-column">
                            <span className="text-md fw-medium text-primary-light">
                              {branch.name}
                            </span>
                            <span className="text-xs text-secondary-light">
                              {branch.address}
                            </span>
                          </div>
                        </td>
                        <td>
                          <span className="text-secondary-light">
                            {branch.managerName || "N/A"}
                          </span>
                        </td>
                        <td>
                          <div className="d-flex flex-column">
                            <span className="text-secondary-light">
                              {branch.phone || "N/A"}
                            </span>
                            {branch.email && (
                              <span className="text-xs text-secondary-light">
                                {branch.email}
                              </span>
                            )}
                          </div>
                        </td>
                        <td>
                          {branch.status ? (
                            <span className="badge text-sm fw-semibold text-success-600 bg-success-100 px-20 py-9 radius-4 text-white">
                              Active
                            </span>
                          ) : (
                            <span className="badge text-sm fw-semibold text-danger-600 bg-danger-100 px-20 py-9 radius-4 text-white">
                              Inactive
                            </span>
                          )}
                        </td>
                        {canManageBranches && (
                          <td className="text-center">
                            <div className="d-flex align-items-center justify-content-center gap-2">
                              <button
                                type="button"
                                onClick={() => handleEdit(branch)}
                                className="w-32-px h-32-px bg-success-focus text-success-main rounded-circle d-inline-flex align-items-center justify-content-center"
                              >
                                <Icon icon="lucide:edit" />
                              </button>
                              <button
                                type="button"
                                onClick={() => handleDelete(branch.id)}
                                className="w-32-px h-32-px bg-danger-focus text-danger-main rounded-circle d-inline-flex align-items-center justify-content-center"
                              >
                                <Icon icon="mingcute:delete-2-line" />
                              </button>
                            </div>
                          </td>
                        )}
                      </tr>
                    ))
                  ) : (
                    <tr>
                      <td
                        colSpan={canManageBranches ? 6 : 5}
                        className="text-center py-4"
                      >
                        No branches found
                      </td>
                    </tr>
                  )}
                </tbody>
              </table>
            </div>
          )}

          {/* Pagination */}
          {!loading && branches.length > 0 && (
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
          )}
        </div>
      </div>

      <BranchFormModal
        show={showModal}
        onClose={() => setShowModal(false)}
        onSuccess={fetchBranches}
        branch={selectedBranch}
      />
    </>
  );
};

export default BranchList;
