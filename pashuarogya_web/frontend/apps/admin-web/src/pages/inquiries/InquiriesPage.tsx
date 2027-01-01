import { useCallback, useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getInquiryRoleVariant,
  getInquiryStatusVariant,
  INQUIRY_ROLE_OPTIONS,
  INQUIRY_STATUS_OPTIONS,
  type InquiryRecord,
  type InquirySenderRole,
  type InquiryStatus,
  SAMPLE_INQUIRIES_DATA,
} from './inquiriesData'
import { InquiryDetailsView } from './InquiryDetailsView'

const PAGE_SIZE = 6

export function InquiriesPage() {
  const [inquiries, setInquiries] = useState<readonly InquiryRecord[]>(
    SAMPLE_INQUIRIES_DATA
  )
  const [selectedId, setSelectedId] = useState<string | null>(null)
  const [searchQuery, setSearchQuery] = useState('')
  const [roleFilter, setRoleFilter] = useState<InquirySenderRole | 'All'>('All')
  const [statusFilter, setStatusFilter] = useState<InquiryStatus | 'All'>('All')
  const [currentPage, setCurrentPage] = useState(1)

  const metrics = useMemo(() => {
    const total = inquiries.length
    const newCount = inquiries.filter((item) => item.status === 'New').length
    const inProgressCount = inquiries.filter(
      (item) => item.status === 'In Progress'
    ).length
    const repliedCount = inquiries.filter(
      (item) => item.status === 'Replied'
    ).length
    return { total, newCount, inProgressCount, repliedCount }
  }, [inquiries])

  const filteredInquiries = useMemo(() => {
    const query = searchQuery.trim().toLowerCase()
    return inquiries.filter((item) => {
      if (roleFilter !== 'All' && item.role !== roleFilter) {
        return false
      }
      if (statusFilter !== 'All' && item.status !== statusFilter) {
        return false
      }
      if (!query) {
        return true
      }
      return (
        item.fullName.toLowerCase().includes(query) ||
        item.email.toLowerCase().includes(query) ||
        item.subject.toLowerCase().includes(query) ||
        item.message.toLowerCase().includes(query) ||
        item.id.toLowerCase().includes(query)
      )
    })
  }, [inquiries, searchQuery, roleFilter, statusFilter])

  const totalPages = Math.max(
    1,
    Math.ceil(filteredInquiries.length / PAGE_SIZE)
  )
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedInquiries = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredInquiries.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredInquiries, safeCurrentPage])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    roleFilter !== 'All' ||
    statusFilter !== 'All'

  function handleClearFilters() {
    setSearchQuery('')
    setRoleFilter('All')
    setStatusFilter('All')
    setCurrentPage(1)
  }

  const handleUpdateInquiry = useCallback(
    (
      id: string,
      updates: {
        status: InquiryStatus
        adminReply?: string
        repliedDate?: string
      }
    ) => {
      setInquiries((prev) =>
        prev.map((item) =>
          item.id === id
            ? {
                ...item,
                status: updates.status,
                adminReply: updates.adminReply ?? item.adminReply,
                repliedDate: updates.repliedDate ?? item.repliedDate,
              }
            : item
        )
      )
    },
    []
  )

  const columns: readonly DataTableColumn<InquiryRecord>[] = useMemo(
    () => [
      {
        key: 'sender',
        header: 'Sender',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.fullName}</span>
            <span className="users-table-cell-user__id">{row.email}</span>
          </div>
        ),
      },
      {
        key: 'role',
        header: 'Role',
        render: (row) => (
          <StatusBadge
            label={row.role}
            variant={getInquiryRoleVariant(row.role)}
          />
        ),
      },
      {
        key: 'subject',
        header: 'Question / Subject',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.subject}</span>
            <span className="users-table-cell-user__id">{row.id}</span>
          </div>
        ),
      },
      {
        key: 'submittedDate',
        header: 'Received',
        render: (row) => row.submittedDate,
      },
      {
        key: 'status',
        header: 'Status',
        render: (row) => (
          <StatusBadge
            label={row.status}
            variant={getInquiryStatusVariant(row.status)}
          />
        ),
      },
      {
        key: 'actions',
        header: 'Actions',
        align: 'right',
        render: (row) => (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={(event) => {
              event.stopPropagation()
              setSelectedId(row.id)
            }}
            aria-label={`View inquiry from ${row.fullName}`}
          >
            View
          </button>
        ),
      },
    ],
    []
  )

  const selectedInquiry = useMemo(
    () => inquiries.find((item) => item.id === selectedId) ?? null,
    [inquiries, selectedId]
  )

  if (selectedInquiry) {
    return (
      <InquiryDetailsView
        key={selectedInquiry.id}
        record={selectedInquiry}
        onBack={() => setSelectedId(null)}
        onUpdateInquiry={handleUpdateInquiry}
      />
    )
  }

  const showingFrom =
    filteredInquiries.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(
    safeCurrentPage * PAGE_SIZE,
    filteredInquiries.length
  )

  return (
    <div className="dashboard-page">
      <PageHeader title="Inquiries" />

      <section className="metric-card-grid" aria-label="Inquiries Summary">
        <MetricCard
          title="Total Inquiries"
          value={metrics.total}
          isActive={statusFilter === 'All'}
          onClick={() => {
            setStatusFilter('All')
            setCurrentPage(1)
          }}
          icon={
            <svg
              width="24"
              height="24"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" />
            </svg>
          }
        />
        <MetricCard
          title="New"
          value={metrics.newCount}
          isActive={statusFilter === 'New'}
          onClick={() => {
            setStatusFilter('New')
            setCurrentPage(1)
          }}
          icon={
            <svg
              width="24"
              height="24"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <circle cx="12" cy="12" r="10" />
              <line x1="12" y1="8" x2="12" y2="12" />
              <line x1="12" y1="16" x2="12.01" y2="16" />
            </svg>
          }
        />
        <MetricCard
          title="In Progress"
          value={metrics.inProgressCount}
          isActive={statusFilter === 'In Progress'}
          onClick={() => {
            setStatusFilter('In Progress')
            setCurrentPage(1)
          }}
          icon={
            <svg
              width="24"
              height="24"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <circle cx="12" cy="12" r="10" />
              <polyline points="12 6 12 12 16 14" />
            </svg>
          }
        />
        <MetricCard
          title="Replied"
          value={metrics.repliedCount}
          isActive={statusFilter === 'Replied'}
          onClick={() => {
            setStatusFilter('Replied')
            setCurrentPage(1)
          }}
          icon={
            <svg
              width="24"
              height="24"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
            >
              <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
              <polyline points="22 4 12 14.01 9 11.01" />
            </svg>
          }
        />
      </section>

      {/* Search & Filter Toolbar */}
      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter public web inquiries"
      >
        <div className="users-filters-bar__search form-field">
          <label htmlFor="inquiries-search-input" className="form-label">
            Search Inquiries
          </label>
          <div className="users-search-input-wrap">
            <svg
              className="users-search-input-icon"
              width="16"
              height="16"
              viewBox="0 0 24 24"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeLinecap="round"
              strokeLinejoin="round"
              aria-hidden="true"
            >
              <circle cx="11" cy="11" r="8" />
              <line x1="21" y1="21" x2="16.65" y2="16.65" />
            </svg>
            <input
              id="inquiries-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by sender, email, subject, or ID..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="users-filters-bar__select form-field">
          <label htmlFor="inquiries-role-filter" className="form-label">
            Sender Role
          </label>
          <select
            id="inquiries-role-filter"
            className="form-select"
            value={roleFilter}
            onChange={(event) => {
              setRoleFilter(event.target.value as InquirySenderRole | 'All')
              setCurrentPage(1)
            }}
          >
            <option value="All">All Roles</option>
            {INQUIRY_ROLE_OPTIONS.map((role) => (
              <option key={role} value={role}>
                {role}
              </option>
            ))}
          </select>
        </div>

        <div className="users-filters-bar__select form-field">
          <label htmlFor="inquiries-status-filter" className="form-label">
            Status
          </label>
          <select
            id="inquiries-status-filter"
            className="form-select"
            value={statusFilter}
            onChange={(event) => {
              setStatusFilter(event.target.value as InquiryStatus | 'All')
              setCurrentPage(1)
            }}
          >
            <option value="All">All Statuses</option>
            {INQUIRY_STATUS_OPTIONS.map((status) => (
              <option key={status} value={status}>
                {status}
              </option>
            ))}
          </select>
        </div>

        <div className="users-filters-bar__actions">
          <button
            type="button"
            className="btn btn-secondary"
            onClick={handleClearFilters}
            disabled={!hasActiveFilters}
          >
            Clear Filters
          </button>
        </div>
      </div>

      {/* Inquiries Table */}
      <section className="dash-card" aria-labelledby="inquiries-table-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg
                width="17"
                height="17"
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                strokeWidth="2"
                strokeLinecap="round"
                strokeLinejoin="round"
              >
                <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z" />
              </svg>
            </span>
            <h2 id="inquiries-table-heading" className="dash-card-title">
              Public Web Inquiries
            </h2>
          </div>
          <StatusBadge
            label={`${filteredInquiries.length} of ${inquiries.length} inquiries`}
            variant="info"
          />
        </div>

        {filteredInquiries.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedInquiries}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedId(row.id)}
              ariaLabel="Public web inquiries table"
            />

            <div
              className="users-pagination"
              role="navigation"
              aria-label="Inquiries pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{showingFrom}</strong>–
                <strong>{showingTo}</strong> of{' '}
                <strong>{filteredInquiries.length}</strong> inquiries
              </p>

              <div className="users-pagination__controls">
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  onClick={() =>
                    setCurrentPage((page) => Math.max(1, page - 1))
                  }
                  disabled={safeCurrentPage <= 1}
                >
                  Previous
                </button>
                <span
                  className="users-pagination__indicator"
                  aria-current="page"
                >
                  Page {safeCurrentPage} of {totalPages}
                </span>
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  onClick={() =>
                    setCurrentPage((page) => Math.min(totalPages, page + 1))
                  }
                  disabled={safeCurrentPage >= totalPages}
                >
                  Next
                </button>
              </div>
            </div>
          </>
        ) : (
          <EmptyState
            title="No matching inquiries found"
            description="No inquiries match your current search or filter criteria."
            actionLabel="Clear Filters"
            onAction={handleClearFilters}
          />
        )}
      </section>
    </div>
  )
}
