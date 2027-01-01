import { useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { getVeterinarianMedia } from '../../data/moduleMediaData'
import { VeterinarianDetailsModal } from './VeterinarianDetailsModal'
import {
  type AdminVeterinarianRecord,
  getVetAccountBadgeVariant,
  getVetVerificationBadgeVariant,
  SAMPLE_VETERINARIANS_DATA,
  VET_ACCOUNT_STATUS_OPTIONS,
  VET_VERIFICATION_STATUS_OPTIONS,
  type VetAccountStatus,
  type VetVerificationStatus,
} from './veterinariansData'

const PAGE_SIZE = 6

export function VeterinariansPage() {
  const [veterinarians, setVeterinarians] = useState<
    readonly AdminVeterinarianRecord[]
  >(SAMPLE_VETERINARIANS_DATA)
  const [searchQuery, setSearchQuery] = useState('')
  const [verificationFilter, setVerificationFilter] = useState<
    VetVerificationStatus | 'All'
  >('All')
  const [accountStatusFilter, setAccountStatusFilter] = useState<
    VetAccountStatus | 'All'
  >('All')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedVetId, setSelectedVetId] = useState<string | null>(null)

  const summaryCounts = useMemo(() => {
    const total = veterinarians.length
    const verified = veterinarians.filter(
      (vet) => vet.verificationStatus === 'Verified'
    ).length
    const pending = veterinarians.filter(
      (vet) => vet.verificationStatus === 'Pending'
    ).length
    const active = veterinarians.filter(
      (vet) => vet.accountStatus === 'Active'
    ).length

    return { total, verified, pending, active }
  }, [veterinarians])

  const filteredVeterinarians = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return veterinarians.filter((vet) => {
      const matchesVerification =
        verificationFilter === 'All' ||
        vet.verificationStatus === verificationFilter
      const matchesAccountStatus =
        accountStatusFilter === 'All' ||
        vet.accountStatus === accountStatusFilter

      if (!matchesVerification || !matchesAccountStatus) {
        return false
      }

      if (!normalizedQuery) {
        return true
      }

      return (
        vet.name.toLowerCase().includes(normalizedQuery) ||
        vet.email.toLowerCase().includes(normalizedQuery) ||
        vet.registrationNumber.toLowerCase().includes(normalizedQuery) ||
        vet.specialization.toLowerCase().includes(normalizedQuery) ||
        vet.location.toLowerCase().includes(normalizedQuery) ||
        vet.id.toLowerCase().includes(normalizedQuery)
      )
    })
  }, [veterinarians, searchQuery, verificationFilter, accountStatusFilter])

  const totalPages = Math.max(
    1,
    Math.ceil(filteredVeterinarians.length / PAGE_SIZE)
  )
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedVeterinarians = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredVeterinarians.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredVeterinarians, safeCurrentPage])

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

  const columns: readonly DataTableColumn<AdminVeterinarianRecord>[] = useMemo(
    () => [
      {
        key: 'veterinarian',
        header: 'Doctor',
        render: (row) => {
          const hint = Number.parseInt(row.id.replace(/\D/g, ''), 10) || 0
          const media = getVeterinarianMedia(hint)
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
        key: 'specialization',
        header: 'Specialization & Clinic',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.specialization}</span>
            <span className="users-table-cell-user__id">{row.clinicName}</span>
          </div>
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
            variant={getVetVerificationBadgeVariant(row.verificationStatus)}
          />
        ),
      },
      {
        key: 'accountStatus',
        header: 'Account',
        render: (row) => (
          <StatusBadge
            label={row.accountStatus}
            variant={getVetAccountBadgeVariant(row.accountStatus)}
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
              setSelectedVetId(row.id)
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

  const selectedVeterinarian = useMemo(
    () => veterinarians.find((item) => item.id === selectedVetId) ?? null,
    [veterinarians, selectedVetId]
  )

  function handleUpdateVeterinarian(
    id: string,
    updates: Partial<
      Pick<AdminVeterinarianRecord, 'verificationStatus' | 'accountStatus'>
    >
  ) {
    setVeterinarians((prev) =>
      prev.map((item) => (item.id === id ? { ...item, ...updates } : item))
    )
  }

  if (selectedVeterinarian) {
    return (
      <VeterinarianDetailsModal
        veterinarian={selectedVeterinarian}
        onClose={() => setSelectedVetId(null)}
        onUpdateVeterinarian={handleUpdateVeterinarian}
      />
    )
  }

  const showingFrom =
    filteredVeterinarians.length === 0
      ? 0
      : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(
    safeCurrentPage * PAGE_SIZE,
    filteredVeterinarians.length
  )

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Veterinary Doctors"
        description="Manage veterinarian credentials, specialization profiles, and clinical verification."
      />

      {/* Overview Metric Cards */}
      <section className="metric-card-grid" aria-label="Veterinary Directory Summary">
        <MetricCard
          title="Total Veterinarians"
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
              <path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3" />
              <path d="M8 15v1a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6v-4" />
              <circle cx="20" cy="10" r="2" />
            </svg>
          }
        />
        <MetricCard
          title="Verified Doctors"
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
          title="Active Practices"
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
        aria-label="Filter veterinarian records"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="veterinarians-search-input" className="form-label">
            Search Veterinarians
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="veterinarians-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by doctor name, council reg. number, specialty, or city..."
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
            htmlFor="veterinarians-verification-filter"
            className="form-label"
          >
            Verification Status
          </label>
          <select
            id="veterinarians-verification-filter"
            className="form-select"
            value={verificationFilter}
            onChange={(event) => {
              setVerificationFilter(
                event.target.value as VetVerificationStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Verification Statuses</option>
            {VET_VERIFICATION_STATUS_OPTIONS.map((status) => (
              <option key={status} value={status}>
                {status}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label
            htmlFor="veterinarians-account-filter"
            className="form-label"
          >
            Account Status
          </label>
          <select
            id="veterinarians-account-filter"
            className="form-select"
            value={accountStatusFilter}
            onChange={(event) => {
              setAccountStatusFilter(
                event.target.value as VetAccountStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Account Statuses</option>
            {VET_ACCOUNT_STATUS_OPTIONS.map((status) => (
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

      {/* Veterinarians Table Card */}
      <section
        className="dash-card"
        aria-labelledby="veterinarians-directory-heading"
      >
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3" />
                <path d="M8 15v1a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6v-4" />
                <circle cx="20" cy="10" r="2" />
              </svg>
            </span>
            <h2
              id="veterinarians-directory-heading"
              className="dash-card-title"
            >
              Registered Veterinarians
            </h2>
          </div>
          <StatusBadge
            label={`${filteredVeterinarians.length} of ${SAMPLE_VETERINARIANS_DATA.length} doctors`}
            variant="info"
          />
        </div>

        {filteredVeterinarians.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedVeterinarians}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedVetId(row.id)}
              ariaLabel="Registered veterinarian profiles table"
            />

            <nav
              className="users-pagination"
              aria-label="Veterinarian records pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{showingFrom}</strong>–<strong>{showingTo}</strong> of{' '}
                <strong>{filteredVeterinarians.length}</strong> veterinarian records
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
            title="No matching veterinarians found"
            description="No doctor profiles match your search or verification filters."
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
