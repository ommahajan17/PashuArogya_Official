import { useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { getPharmacyMedia } from '../../data/moduleMediaData'
import { PharmacyDetailsModal } from './PharmacyDetailsModal'
import {
  type AdminPharmacyRecord,
  getPharmacyAccountBadgeVariant,
  getPharmacyVerificationBadgeVariant,
  PHARMACY_ACCOUNT_STATUS_OPTIONS,
  PHARMACY_VERIFICATION_STATUS_OPTIONS,
  type PharmacyAccountStatus,
  type PharmacyVerificationStatus,
  SAMPLE_PHARMACIES_DATA,
} from './pharmaciesData'

const PAGE_SIZE = 6

export function PharmacyPage() {
  const [pharmacies, setPharmacies] = useState<readonly AdminPharmacyRecord[]>(
    SAMPLE_PHARMACIES_DATA
  )
  const [searchQuery, setSearchQuery] = useState('')
  const [verificationFilter, setVerificationFilter] = useState<
    PharmacyVerificationStatus | 'All'
  >('All')
  const [accountStatusFilter, setAccountStatusFilter] = useState<
    PharmacyAccountStatus | 'All'
  >('All')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedPharmacyId, setSelectedPharmacyId] = useState<string | null>(
    null
  )

  const summaryCounts = useMemo(() => {
    const total = pharmacies.length
    const verified = pharmacies.filter(
      (pharmacy) => pharmacy.verificationStatus === 'Verified'
    ).length
    const pending = pharmacies.filter(
      (pharmacy) => pharmacy.verificationStatus === 'Pending'
    ).length
    const active = pharmacies.filter(
      (pharmacy) => pharmacy.accountStatus === 'Active'
    ).length

    return { total, verified, pending, active }
  }, [pharmacies])

  const filteredPharmacies = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return pharmacies.filter((pharmacy) => {
      const matchesVerification =
        verificationFilter === 'All' ||
        pharmacy.verificationStatus === verificationFilter
      const matchesAccountStatus =
        accountStatusFilter === 'All' ||
        pharmacy.accountStatus === accountStatusFilter

      if (!matchesVerification || !matchesAccountStatus) {
        return false
      }

      if (!normalizedQuery) {
        return true
      }

      return (
        pharmacy.name.toLowerCase().includes(normalizedQuery) ||
        pharmacy.id.toLowerCase().includes(normalizedQuery) ||
        pharmacy.registrationNumber.toLowerCase().includes(normalizedQuery) ||
        pharmacy.licenseNumber.toLowerCase().includes(normalizedQuery) ||
        pharmacy.ownerName.toLowerCase().includes(normalizedQuery) ||
        pharmacy.email.toLowerCase().includes(normalizedQuery) ||
        pharmacy.phone.toLowerCase().includes(normalizedQuery) ||
        pharmacy.city.toLowerCase().includes(normalizedQuery) ||
        pharmacy.state.toLowerCase().includes(normalizedQuery) ||
        pharmacy.location.toLowerCase().includes(normalizedQuery)
      )
    })
  }, [pharmacies, searchQuery, verificationFilter, accountStatusFilter])

  const totalPages = Math.max(
    1,
    Math.ceil(filteredPharmacies.length / PAGE_SIZE)
  )
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedPharmacies = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredPharmacies.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredPharmacies, safeCurrentPage])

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

  const columns: readonly DataTableColumn<AdminPharmacyRecord>[] = useMemo(
    () => [
      {
        key: 'pharmacyName',
        header: 'Pharmacy Store',
        render: (row) => {
          const hint = Number.parseInt(row.id.replace(/\D/g, ''), 10) || 0
          const media = getPharmacyMedia(hint)
          return (
            <div className="users-table-cell-user">
              <div className="entity-thumb-box">
                <img src={media.src} alt="" className="entity-thumb-img" />
              </div>
              <div className="users-table-cell-user__meta">
                <span className="data-table__primary-text">{row.name}</span>
                <span className="users-table-cell-user__id">
                  {row.licenseNumber}
                </span>
              </div>
            </div>
          )
        },
      },
      {
        key: 'ownerName',
        header: 'Owner & Phone',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.ownerName}</span>
            <span className="users-table-cell-user__id">{row.phone}</span>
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
            variant={getPharmacyVerificationBadgeVariant(row.verificationStatus)}
          />
        ),
      },
      {
        key: 'accountStatus',
        header: 'Account',
        render: (row) => (
          <StatusBadge
            label={row.accountStatus}
            variant={getPharmacyAccountBadgeVariant(row.accountStatus)}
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
              setSelectedPharmacyId(row.id)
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

  const selectedPharmacy = useMemo(
    () => pharmacies.find((item) => item.id === selectedPharmacyId) ?? null,
    [pharmacies, selectedPharmacyId]
  )

  function handleUpdatePharmacy(
    id: string,
    updates: Partial<
      Pick<AdminPharmacyRecord, 'verificationStatus' | 'accountStatus'>
    >
  ) {
    setPharmacies((prev) =>
      prev.map((item) => (item.id === id ? { ...item, ...updates } : item))
    )
  }

  if (selectedPharmacy) {
    return (
      <PharmacyDetailsModal
        pharmacy={selectedPharmacy}
        onClose={() => setSelectedPharmacyId(null)}
        onUpdatePharmacy={handleUpdatePharmacy}
      />
    )
  }

  const showingFrom =
    filteredPharmacies.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(
    safeCurrentPage * PAGE_SIZE,
    filteredPharmacies.length
  )

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Pharmacy Directory"
        description="Manage veterinary pharmacy profiles, drug licenses, verification status, and stock readiness."
      />

      {/* Overview Metric Cards */}
      <section className="metric-card-grid" aria-label="Pharmacy Directory Summary">
        <MetricCard
          title="Total Pharmacies"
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
              <rect x="4" y="5" width="16" height="16" rx="2" />
              <path d="M9 2h6v3H9z" />
              <path d="M12 10v6" />
              <path d="M9 13h6" />
            </svg>
          }
        />
        <MetricCard
          title="Verified Stores"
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
          title="Pending Licenses"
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
          title="Active Stores"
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
        aria-label="Filter pharmacy records"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="pharmacies-search-input" className="form-label">
            Search Pharmacies
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="pharmacies-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by pharmacy name, owner, license, city, or state..."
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
            htmlFor="pharmacies-verification-filter"
            className="form-label"
          >
            Verification Status
          </label>
          <select
            id="pharmacies-verification-filter"
            className="form-select"
            value={verificationFilter}
            onChange={(event) => {
              setVerificationFilter(
                event.target.value as PharmacyVerificationStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Verification Statuses</option>
            {PHARMACY_VERIFICATION_STATUS_OPTIONS.map((status) => (
              <option key={status} value={status}>
                {status}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="pharmacies-account-filter" className="form-label">
            Account Status
          </label>
          <select
            id="pharmacies-account-filter"
            className="form-select"
            value={accountStatusFilter}
            onChange={(event) => {
              setAccountStatusFilter(
                event.target.value as PharmacyAccountStatus | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Account Statuses</option>
            {PHARMACY_ACCOUNT_STATUS_OPTIONS.map((status) => (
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

      {/* Pharmacies Table Card */}
      <section
        className="dash-card"
        aria-labelledby="pharmacies-directory-heading"
      >
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <rect x="4" y="5" width="16" height="16" rx="2" />
                <path d="M9 2h6v3H9z" />
                <path d="M12 10v6" />
                <path d="M9 13h6" />
              </svg>
            </span>
            <h2
              id="pharmacies-directory-heading"
              className="dash-card-title"
            >
              Registered Pharmacies
            </h2>
          </div>
          <StatusBadge
            label={`${filteredPharmacies.length} of ${SAMPLE_PHARMACIES_DATA.length} pharmacies`}
            variant="info"
          />
        </div>

        {filteredPharmacies.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedPharmacies}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedPharmacyId(row.id)}
              ariaLabel="Registered pharmacy profiles table"
            />

            <nav
              className="users-pagination"
              aria-label="Pharmacy records pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{showingFrom}</strong>–<strong>{showingTo}</strong> of{' '}
                <strong>{filteredPharmacies.length}</strong> pharmacy records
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
            title="No matching pharmacies found"
            description="No pharmacy stores match your search or verification filters."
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
