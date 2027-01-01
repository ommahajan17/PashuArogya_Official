import {
  useCallback,
  useMemo,
  useState,
  type KeyboardEvent,
  type ReactNode,
} from 'react'
import { useSearchParams } from 'react-router-dom'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import {
  getGoshalaMedia,
  getVeterinarianMedia,
  type EntityMediaAsset,
} from '../../data/moduleMediaData'
import {
  isPendingVerificationStatus,
  useVerificationQueue,
  type VerificationStatusUpdatePayload,
} from './verificationStore'
import { VerificationDetailsView } from './VerificationDetailsView'
import {
  getVerificationStatusVariant,
  VERIFICATION_STATUS_OPTIONS,
  type VerificationRequestRecord,
  type VerificationStatus,
  type VerificationTabId,
} from './verificationData'

const PAGE_SIZE = 6

interface TabConfig {
  id: VerificationTabId
  label: string
  tableTitle: string
  searchPlaceholder: string
  emptyTitle: string
  icon: ReactNode
}

const VERIFICATION_TABS: readonly TabConfig[] = [
  {
    id: 'veterinarians',
    label: 'Veterinarians',
    tableTitle: 'Veterinarian Applications',
    searchPlaceholder:
      'Search veterinarians by applicant name, email, council reg. no., or city...',
    emptyTitle: 'No matching veterinarian applications found',
    icon: (
      <svg
        width="17"
        height="17"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3" />
        <path d="M8 15v1a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6v-4" />
        <circle cx="20" cy="10" r="2" />
      </svg>
    ),
  },
  {
    id: 'goshalas',
    label: 'Goshalas',
    tableTitle: 'Goshala Applications',
    searchPlaceholder:
      'Search goshalas by applicant name, email, AWBI reg. no., or city...',
    emptyTitle: 'No matching goshala applications found',
    icon: (
      <svg
        width="17"
        height="17"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth="2"
        strokeLinecap="round"
        strokeLinejoin="round"
        aria-hidden="true"
      >
        <path d="M3 21h18" />
        <path d="M5 21V10l7-6 7 6v11" />
        <path d="M9 21v-6a3 3 0 0 1 6 0v6" />
      </svg>
    ),
  },
]

function getRowThumbnail(row: VerificationRequestRecord): EntityMediaAsset {
  const hint = Number.parseInt(row.id.replace(/\D/g, ''), 10) || 0
  switch (row.category) {
    case 'veterinarians':
      return getVeterinarianMedia(hint)
    case 'goshalas':
      return getGoshalaMedia(hint)
  }
}

function parseVerificationTab(value: string | null): VerificationTabId {
  if (value === 'veterinarians' || value === 'goshalas') {
    return value
  }
  return 'veterinarians'
}

export function VerificationCenterPage() {
  const [searchParams, setSearchParams] = useSearchParams()
  const { requests, updateRequestStatus } = useVerificationQueue()
  const activeTab = parseVerificationTab(searchParams.get('tab'))
  const selectedRequestId = searchParams.get('request')
  const [searchQuery, setSearchQuery] = useState('')
  const [statusFilter, setStatusFilter] = useState<VerificationStatus | 'All'>(
    'All'
  )
  const [currentPage, setCurrentPage] = useState(1)

  const currentTabConfig =
    VERIFICATION_TABS.find((tab) => tab.id === activeTab) ??
    VERIFICATION_TABS[0]

  const tabRecords = useMemo(
    () => requests.filter((item) => item.category === activeTab),
    [requests, activeTab]
  )

  const summaryCards = useMemo(() => {
    const countByCategory = (
      predicate: (item: VerificationRequestRecord) => boolean
    ): Record<VerificationTabId, number> => ({
      veterinarians: requests.filter(
        (item) => item.category === 'veterinarians' && predicate(item)
      ).length,
      goshalas: requests.filter(
        (item) => item.category === 'goshalas' && predicate(item)
      ).length,
    })

    const totalByCategory = countByCategory(() => true)
    const pendingByCategory = countByCategory((item) =>
      isPendingVerificationStatus(item.status)
    )
    const approvedByCategory = countByCategory(
      (item) => item.status === 'Verified'
    )
    const rejectedByCategory = countByCategory(
      (item) => item.status === 'Rejected'
    )

    return [
      {
        id: 'total',
        title: 'Total Applications',
        tone: 'total' as const,
        total: totalByCategory.veterinarians + totalByCategory.goshalas,
        byCategory: totalByCategory,
        icon: (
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
            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
            <path d="M9 12h6" />
            <path d="M12 9v6" />
          </svg>
        ),
      },
      {
        id: 'pending',
        title: 'Pending',
        tone: 'pending' as const,
        total: pendingByCategory.veterinarians + pendingByCategory.goshalas,
        byCategory: pendingByCategory,
        icon: (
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
        ),
      },
      {
        id: 'approved',
        title: 'Approved',
        tone: 'approved' as const,
        total: approvedByCategory.veterinarians + approvedByCategory.goshalas,
        byCategory: approvedByCategory,
        icon: (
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
        ),
      },
      {
        id: 'rejected',
        title: 'Rejected',
        tone: 'rejected' as const,
        total: rejectedByCategory.veterinarians + rejectedByCategory.goshalas,
        byCategory: rejectedByCategory,
        icon: (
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
            <line x1="15" y1="9" x2="9" y2="15" />
            <line x1="9" y1="9" x2="15" y2="15" />
          </svg>
        ),
      },
    ]
  }, [requests])

  const filteredRecords = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return tabRecords.filter((item) => {
      const matchesStatus =
        statusFilter === 'All' || item.status === statusFilter
      if (!matchesStatus) {
        return false
      }
      if (!normalizedQuery) {
        return true
      }
      return (
        item.applicantName.toLowerCase().includes(normalizedQuery) ||
        item.id.toLowerCase().includes(normalizedQuery) ||
        item.referenceNumber.toLowerCase().includes(normalizedQuery) ||
        item.primarySummary.toLowerCase().includes(normalizedQuery) ||
        item.secondarySummary.toLowerCase().includes(normalizedQuery) ||
        item.location.toLowerCase().includes(normalizedQuery) ||
        item.phone.toLowerCase().includes(normalizedQuery) ||
        item.email.toLowerCase().includes(normalizedQuery)
      )
    })
  }, [tabRecords, searchQuery, statusFilter])

  const totalPages = Math.max(1, Math.ceil(filteredRecords.length / PAGE_SIZE))
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedRecords = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredRecords.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredRecords, safeCurrentPage])

  const hasActiveFilters =
    searchQuery.trim().length > 0 || statusFilter !== 'All'

  const handleOpenRequest = useCallback(
    (id: string) => {
      setSearchParams({ tab: activeTab, request: id })
    },
    [activeTab, setSearchParams]
  )

  function handleCloseRequest() {
    setSearchParams({ tab: activeTab }, { replace: true })
  }

  function handleTabChange(nextTab: VerificationTabId) {
    setSearchParams({ tab: nextTab }, { replace: true })
    setSearchQuery('')
    setStatusFilter('All')
    setCurrentPage(1)
  }

  function handleTabKeyDown(
    event: KeyboardEvent<HTMLButtonElement>,
    index: number
  ) {
    let targetTab: TabConfig | null = null
    if (event.key === 'ArrowRight') {
      targetTab = VERIFICATION_TABS[(index + 1) % VERIFICATION_TABS.length]
    } else if (event.key === 'ArrowLeft') {
      targetTab =
        VERIFICATION_TABS[
          (index - 1 + VERIFICATION_TABS.length) % VERIFICATION_TABS.length
        ]
    } else if (event.key === 'Home') {
      targetTab = VERIFICATION_TABS[0]
    } else if (event.key === 'End') {
      targetTab = VERIFICATION_TABS[VERIFICATION_TABS.length - 1]
    }

    if (targetTab) {
      event.preventDefault()
      handleTabChange(targetTab.id)
      document.getElementById(`verification-tab-${targetTab.id}`)?.focus()
    }
  }

  function handleClearFilters() {
    setSearchQuery('')
    setStatusFilter('All')
    setCurrentPage(1)
  }

  function handleUpdateRequestStatus(payload: VerificationStatusUpdatePayload) {
    updateRequestStatus(payload)
  }

  const columns: readonly DataTableColumn<VerificationRequestRecord>[] = useMemo(
    () => [
      {
        key: 'applicantName',
        header: 'Applicant Name',
        render: (row) => {
          const media = getRowThumbnail(row)
          return (
            <div className="users-table-cell-user">
              <div className="entity-thumb-box">
                <img src={media.src} alt="" className="entity-thumb-img" />
              </div>
              <div className="users-table-cell-user__meta">
                <span className="data-table__primary-text">
                  {row.applicantName}
                </span>
                <span className="users-table-cell-user__id">
                  {row.referenceNumber}
                </span>
              </div>
            </div>
          )
        },
      },
      {
        key: 'email',
        header: 'Email',
        render: (row) => (
          <span className="data-table__mono-text">{row.email}</span>
        ),
      },
      {
        key: 'registrationDate',
        header: 'Registration Date',
        render: (row) => row.submittedDate,
      },
      {
        key: 'verificationStatus',
        header: 'Verification Status',
        render: (row) => (
          <StatusBadge
            label={row.status}
            variant={getVerificationStatusVariant(row.status)}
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
              handleOpenRequest(row.id)
            }}
            aria-label={`View details for ${row.applicantName}`}
          >
            View Details
          </button>
        ),
      },
    ],
    [handleOpenRequest]
  )

  const selectedRequest = useMemo(
    () => requests.find((item) => item.id === selectedRequestId) ?? null,
    [requests, selectedRequestId]
  )

  if (selectedRequest) {
    return (
      <VerificationDetailsView
        key={selectedRequest.id}
        record={selectedRequest}
        onBack={handleCloseRequest}
        onUpdateStatus={handleUpdateRequestStatus}
      />
    )
  }

  const showingFrom =
    filteredRecords.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(safeCurrentPage * PAGE_SIZE, filteredRecords.length)

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Verification Center"
        description="Review professional credentials and sanctuary registrations across Veterinarians and Goshalas."
      />

      {/* Overall Summary Cards with Per-Category Breakdown */}
      <section
        className="metric-card-grid verification-summary-grid"
        aria-label="Verification Center Summary"
      >
        {summaryCards.map((card) => {
          const targetStatus: VerificationStatus | 'All' =
            card.id === 'pending'
              ? 'Pending'
              : card.id === 'approved'
                ? 'Verified'
                : card.id === 'rejected'
                  ? 'Rejected'
                  : 'All'
          const isCardActive = statusFilter === targetStatus
          return (
            <button
              key={card.id}
              type="button"
              className={`metric-card metric-card--interactive verification-summary-card verification-summary-card--${card.tone}${isCardActive ? ' is-active' : ''}`}
              aria-pressed={isCardActive}
              onClick={() => {
                setStatusFilter(targetStatus)
                setCurrentPage(1)
              }}
            >
              <div className="metric-card__main">
                <span className="metric-card__icon" aria-hidden="true">
                  {card.icon}
                </span>
                <div className="metric-card__text">
                  <h2 className="metric-card__title">{card.title}</h2>
                  <p className="metric-card__value">
                    {card.total.toLocaleString()}
                  </p>
                </div>
              </div>

              <dl
                className="verification-summary-breakdown"
                aria-label={`${card.title} breakdown by category`}
              >
                <div className="verification-summary-breakdown__item">
                  <dt className="verification-summary-breakdown__label">
                    Veterinarians
                  </dt>
                  <dd className="verification-summary-breakdown__value">
                    {card.byCategory.veterinarians}
                  </dd>
                </div>
                <div className="verification-summary-breakdown__item">
                  <dt className="verification-summary-breakdown__label">
                    Goshalas
                  </dt>
                  <dd className="verification-summary-breakdown__value">
                    {card.byCategory.goshalas}
                  </dd>
                </div>
              </dl>
            </button>
          )
        })}
      </section>

      {/* Category Tabs */}
      <div
        className="verification-tabs-bar"
        role="tablist"
        aria-label="Verification categories"
      >
        {VERIFICATION_TABS.map((tab, index) => {
          const isActive = activeTab === tab.id
          return (
            <button
              key={tab.id}
              id={`verification-tab-${tab.id}`}
              type="button"
              role="tab"
              aria-selected={isActive}
              aria-controls={`verification-panel-${tab.id}`}
              tabIndex={isActive ? 0 : -1}
              className={`verification-tab-btn${isActive ? ' is-active' : ''}`}
              onClick={() => handleTabChange(tab.id)}
              onKeyDown={(event) => handleTabKeyDown(event, index)}
            >
              <span className="verification-tab-btn__icon">{tab.icon}</span>
              <span>{tab.label}</span>
            </button>
          )
        })}
      </div>

      <div
        id={`verification-panel-${activeTab}`}
        role="tabpanel"
        aria-labelledby={`verification-tab-${activeTab}`}
        className="verification-tabpanel"
      >
        {/* Search & Filter Toolbar */}
        <div
          className="users-filters-bar"
          role="search"
          aria-label={`Filter ${currentTabConfig.label.toLowerCase()} verification requests`}
        >
          <div className="form-field users-filters-bar__search">
            <label htmlFor="verification-search-input" className="form-label">
              Search {currentTabConfig.label}
            </label>
            <div className="users-search-input-wrapper">
              <span className="users-search-input-icon" aria-hidden="true">
                <svg
                  width="16"
                  height="16"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <circle cx="11" cy="11" r="8" />
                  <line x1="21" y1="21" x2="16.65" y2="16.65" />
                </svg>
              </span>
              <input
                id="verification-search-input"
                type="search"
                className="form-input users-search-input"
                placeholder={currentTabConfig.searchPlaceholder}
                value={searchQuery}
                onChange={(event) => {
                  setSearchQuery(event.target.value)
                  setCurrentPage(1)
                }}
              />
            </div>
          </div>

          <div className="form-field users-filters-bar__select">
            <label htmlFor="verification-status-filter" className="form-label">
              Verification Status
            </label>
            <select
              id="verification-status-filter"
              className="form-select"
              value={statusFilter}
              onChange={(event) => {
                setStatusFilter(
                  event.target.value as VerificationStatus | 'All'
                )
                setCurrentPage(1)
              }}
            >
              <option value="All">All Statuses</option>
              {VERIFICATION_STATUS_OPTIONS.map((status) => (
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

        {/* Verification Queue Table Card */}
        <section
          className="dash-card"
          aria-labelledby="verification-queue-heading"
        >
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                {currentTabConfig.icon}
              </span>
              <h2
                id="verification-queue-heading"
                className="dash-card-title"
              >
                {currentTabConfig.tableTitle}
              </h2>
            </div>
            <StatusBadge
              label={`${filteredRecords.length} of ${tabRecords.length} applications`}
              variant="info"
            />
          </div>

          {filteredRecords.length > 0 ? (
            <>
              <DataTable
                columns={columns}
                data={paginatedRecords}
                getRowKey={(row) => row.id}
                onRowClick={(row) => handleOpenRequest(row.id)}
                ariaLabel={`${currentTabConfig.tableTitle} table`}
              />

              <nav
                className="users-pagination"
                aria-label="Verification records pagination"
              >
                <p className="users-pagination__summary">
                  Showing <strong>{showingFrom}</strong>–
                  <strong>{showingTo}</strong> of{' '}
                  <strong>{filteredRecords.length}</strong> applications
                </p>

                <div className="users-pagination__controls">
                  <button
                    type="button"
                    className="btn btn-secondary btn-sm"
                    onClick={() =>
                      setCurrentPage((prev) => Math.max(1, prev - 1))
                    }
                    disabled={safeCurrentPage <= 1}
                  >
                    Previous
                  </button>
                  <span
                    className="users-pagination__page-indicator"
                    aria-live="polite"
                  >
                    Page {safeCurrentPage} of {totalPages}
                  </span>
                  <button
                    type="button"
                    className="btn btn-secondary btn-sm"
                    onClick={() =>
                      setCurrentPage((prev) => Math.min(totalPages, prev + 1))
                    }
                    disabled={safeCurrentPage >= totalPages}
                  >
                    Next
                  </button>
                </div>
              </nav>
            </>
          ) : (
            <EmptyState
              title={currentTabConfig.emptyTitle}
              description="No verification requests match your current search or status filter."
              actionLabel="Clear Filters"
              onAction={handleClearFilters}
              icon={
                <svg
                  width="24"
                  height="24"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <circle cx="11" cy="11" r="8" />
                  <line x1="21" y1="21" x2="16.65" y2="16.65" />
                </svg>
              }
            />
          )}
        </section>
      </div>
    </div>
  )
}
