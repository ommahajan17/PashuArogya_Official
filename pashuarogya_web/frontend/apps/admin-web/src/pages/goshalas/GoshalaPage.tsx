import { useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { getGoshalaMedia } from '../../data/moduleMediaData'
import { GoshalaDetailsModal } from './GoshalaDetailsModal'
import {
  type AdminGoshalaRecord,
  getGoshalaVerificationBadgeVariant,
  GOSHALA_ACCOUNT_STATUS_OPTIONS,
  GOSHALA_VERIFICATION_STATUS_OPTIONS,
  type GoshalaAccountStatus,
  type GoshalaVerificationStatus,
  SAMPLE_GOSHALAS_DATA,
} from './goshalasData'

const PAGE_SIZE = 6

export function GoshalaPage() {
  const [goshalas, setGoshalas] = useState<readonly AdminGoshalaRecord[]>(
    SAMPLE_GOSHALAS_DATA
  )
  const [searchQuery, setSearchQuery] = useState('')
  const [verificationFilter, setVerificationFilter] = useState<
    GoshalaVerificationStatus | 'All'
  >('All')
  const [accountStatusFilter, setAccountStatusFilter] = useState<
    GoshalaAccountStatus | 'All'
  >('All')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedGoshalaId, setSelectedGoshalaId] = useState<string | null>(
    null
  )

  const summaryCounts = useMemo(() => {
    const total = goshalas.length
    const verified = goshalas.filter(
      (goshala) => goshala.verificationStatus === 'Verified'
    ).length
    const pending = goshalas.filter(
      (goshala) => goshala.verificationStatus === 'Pending'
    ).length
    const active = goshalas.filter(
      (goshala) => goshala.accountStatus === 'Active'
    ).length

    return { total, verified, pending, active }
  }, [goshalas])

  const filteredGoshalas = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return goshalas.filter((goshala) => {
      const matchesVerification =
        verificationFilter === 'All' ||
        goshala.verificationStatus === verificationFilter
      const matchesAccountStatus =
        accountStatusFilter === 'All' ||
        goshala.accountStatus === accountStatusFilter

      if (!matchesVerification || !matchesAccountStatus) {
        return false
      }

      if (!normalizedQuery) {
        return true
      }

      return (
        goshala.name.toLowerCase().includes(normalizedQuery) ||
        goshala.registrationNumber.toLowerCase().includes(normalizedQuery) ||
        goshala.id.toLowerCase().includes(normalizedQuery) ||
        goshala.email.toLowerCase().includes(normalizedQuery) ||
        goshala.phone.toLowerCase().includes(normalizedQuery) ||
        goshala.city.toLowerCase().includes(normalizedQuery) ||
        goshala.state.toLowerCase().includes(normalizedQuery) ||
        goshala.location.toLowerCase().includes(normalizedQuery) ||
        goshala.contactPerson.toLowerCase().includes(normalizedQuery)
      )
    })
  }, [goshalas, searchQuery, verificationFilter, accountStatusFilter])

  const totalPages = Math.max(
    1,
    Math.ceil(filteredGoshalas.length / PAGE_SIZE)
  )
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedGoshalas = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredGoshalas.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredGoshalas, safeCurrentPage])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    verificationFilter !== 'All' ||
    accountStatusFilter !== 'All'

  function handleClearFilters() {
    setSearchQuery('')
    setVerificationFilter('All')
    setAccountStatusFilter('All')
    setCurrentPage(1)
  }

  const columns: readonly DataTableColumn<AdminGoshalaRecord>[] = useMemo(
    () => [
      {
        key: 'goshalaName',
        header: 'Goshala Sanctuary',
        render: (row) => {
          const hint = Number.parseInt(row.id.replace(/\D/g, ''), 10) || 0
          const media = getGoshalaMedia(hint)
          return (
            <div className="users-table-cell-user">
              <div className="entity-thumb-box">
                <img src={media.src} alt="" className="entity-thumb-img" />
              </div>
              <div className="users-table-cell-user__meta">
                <span className="data-table__primary-text">{row.name}</span>
                <span className="users-table-cell-user__id">
                  {row.registrationNumber}
                </span>
              </div>
            </div>
          )
        },
      },
      {
        key: 'contactPerson',
        header: 'Caretaker & Phone',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.contactPerson}</span>
            <span className="users-table-cell-user__id">{row.phone}</span>
          </div>
        ),
      },
      {
        key: 'occupancy',
        header: 'Cattle / Capacity',
        render: (row) => (
          <span className="data-table__mono-text">
            {row.totalAnimals} / {row.capacity}
          </span>
        ),
      },
      {
        key: 'location',
        header: 'Location',
        render: (row) => row.location,
      },
      {
        key: 'verificationStatus',
        header: 'Verification',
        render: (row) => (
          <StatusBadge
            label={row.verificationStatus}
            variant={getGoshalaVerificationBadgeVariant(row.verificationStatus)}
          />
        ),
      },
      {
        key: 'actions',
        header: 'Profile',
        align: 'right',
        render: (row) => (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            onClick={(event) => {
              event.stopPropagation()
              setSelectedGoshalaId(row.id)
            }}
            aria-label={`View profile for ${row.name}`}
          >
            View Profile
          </button>
        ),
      },
    ],
    []
  )

  const selectedGoshala = useMemo(
    () => goshalas.find((item) => item.id === selectedGoshalaId) ?? null,
    [goshalas, selectedGoshalaId]
  )

  function handleUpdateGoshala(
    id: string,
    updates: Partial<
      Pick<AdminGoshalaRecord, 'verificationStatus' | 'accountStatus'>
    >
  ) {
    setGoshalas((prev) =>
      prev.map((item) => (item.id === id ? { ...item, ...updates } : item))
    )
  }

  if (selectedGoshala) {
    return (
      <GoshalaDetailsModal
        goshala={selectedGoshala}
        onClose={() => setSelectedGoshalaId(null)}
        onUpdateGoshala={handleUpdateGoshala}
      />
    )
  }

  const showingFrom =
    filteredGoshalas.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(
    safeCurrentPage * PAGE_SIZE,
    filteredGoshalas.length
  )

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Goshala Directory"
        description="Manage cattle sanctuaries, registration verification, and shelter capacity limits."
      />

      {/* Overview Metric Cards */}
      <section className="metric-card-grid" aria-label="Goshala Directory Summary">
        <MetricCard
          title="Total Goshalas"
          value={summaryCounts.total.toLocaleString()}
          isActive={
            verificationFilter === 'All' && accountStatusFilter === 'All'
          }
          onClick={() => {
            setVerificationFilter('All')
            setAccountStatusFilter('All')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M3 21h18" />
              <path d="M5 21V10l7-6 7 6v11" />
              <path d="M9 21v-6a3 3 0 0 1 6 0v6" />
            </svg>
          }
        />
        <MetricCard
          title="Verified Sanctuaries"
          value={summaryCounts.verified.toLocaleString()}
          isActive={verificationFilter === 'Verified'}
          onClick={() => {
            setVerificationFilter('Verified')
            setAccountStatusFilter('All')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 11.08V12a10 10 0 1 1-5.93-9.14" />
              <polyline points="22 4 12 14.01 9 11.01" />
            </svg>
          }
        />
        <MetricCard
          title="Pending Review"
          value={summaryCounts.pending.toLocaleString()}
          isActive={verificationFilter === 'Pending'}
          onClick={() => {
            setVerificationFilter('Pending')
            setAccountStatusFilter('All')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="12" cy="12" r="10" />
              <polyline points="12 6 12 12 16 14" />
            </svg>
          }
        />
        <MetricCard
          title="Active Shelters"
          value={summaryCounts.active.toLocaleString()}
          isActive={accountStatusFilter === 'Active'}
          onClick={() => {
            setVerificationFilter('All')
            setAccountStatusFilter('Active')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
              <circle cx="9" cy="7" r="4" />
              <polyline points="16 11 18 13 22 9" />
            </svg>
          }
        />
      </section>

      {/* Search & Filter Toolbar */}
      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter goshala records"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="goshalas-search-input" className="form-label">
            Search Goshalas
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="goshalas-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by sanctuary name, trustee, reg. number, city, or state..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="form-field users-filters-bar__select">
          <label
            htmlFor="goshalas-verification-filter"
            className="form-label"
          >
            Verification Status
          </label>
          <select
            id="goshalas-verification-filter"
            className="form-select"
            value={verificationFilter}
            onChange={(event) => {
              setVerificationFilter(
                event.target.value as GoshalaVerificationStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Verification Statuses</option>
            {GOSHALA_VERIFICATION_STATUS_OPTIONS.map((status) => (
              <option key={status} value={status}>
                {status}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="goshalas-account-filter" className="form-label">
            Account Status
          </label>
          <select
            id="goshalas-account-filter"
            className="form-select"
            value={accountStatusFilter}
            onChange={(event) => {
              setAccountStatusFilter(
                event.target.value as GoshalaAccountStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Account Statuses</option>
            {GOSHALA_ACCOUNT_STATUS_OPTIONS.map((status) => (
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

      {/* Goshalas Table Card */}
      <section
        className="dash-card"
        aria-labelledby="goshalas-directory-heading"
      >
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M3 21h18" />
                <path d="M5 21V10l7-6 7 6v11" />
                <path d="M9 21v-6a3 3 0 0 1 6 0v6" />
              </svg>
            </span>
            <h2
              id="goshalas-directory-heading"
              className="dash-card-title"
            >
              Registered Goshalas
            </h2>
          </div>
          <StatusBadge
            label={`${filteredGoshalas.length} of ${SAMPLE_GOSHALAS_DATA.length} goshalas`}
            variant="info"
          />
        </div>

        {filteredGoshalas.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedGoshalas}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedGoshalaId(row.id)}
              ariaLabel="Registered goshala profiles table"
            />

            <nav
              className="users-pagination"
              aria-label="Goshala records pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{showingFrom}</strong>–<strong>{showingTo}</strong> of{' '}
                <strong>{filteredGoshalas.length}</strong> goshala records
              </p>

              <div className="users-pagination__controls">
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  onClick={() => setCurrentPage((prev) => Math.max(1, prev - 1))}
                  disabled={safeCurrentPage <= 1}
                >
                  Previous
                </button>
                <span className="users-pagination__page-indicator" aria-live="polite">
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
            title="No matching goshalas found"
            description="No sanctuary records match your search or verification filters."
            actionLabel="Clear Filters"
            onAction={handleClearFilters}
            icon={
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            }
          />
        )}
      </section>
    </div>
  )
}
