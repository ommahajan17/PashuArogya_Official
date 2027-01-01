import { useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { getUserRoleMedia } from '../../data/moduleMediaData'
import { UserDetailsModal } from './UserDetailsModal'
import {
  type AdminUserRecord,
  getStatusBadgeVariant,
  SAMPLE_USERS_DATA,
  USER_STATUS_OPTIONS,
  type UserAccountStatus,
} from './usersData'

const PAGE_SIZE = 6

export function UsersPage() {
  const navigate = useNavigate()
  const [farmers, setFarmers] = useState<readonly AdminUserRecord[]>(
    SAMPLE_USERS_DATA
  )
  const [searchQuery, setSearchQuery] = useState('')
  const [selectedStatus, setSelectedStatus] = useState<
    UserAccountStatus | 'ALL'
  >('ALL')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedFarmerId, setSelectedFarmerId] = useState<string | null>(null)

  const summaryCounts = useMemo(() => {
    const total = farmers.length
    const active = farmers.filter((f) => f.status === 'Active').length
    const totalLivestock = farmers.reduce(
      (sum, f) => sum + f.totalAnimals,
      0
    )
    const pending = farmers.filter((f) => f.status === 'Pending').length
    return { total, active, totalLivestock, pending }
  }, [farmers])

  const hasActiveFilters =
    searchQuery.trim().length > 0 || selectedStatus !== 'ALL'

  const filteredFarmers = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return farmers.filter((farmer) => {
      const matchesQuery =
        normalizedQuery.length === 0 ||
        farmer.name.toLowerCase().includes(normalizedQuery) ||
        farmer.email.toLowerCase().includes(normalizedQuery) ||
        farmer.phone.toLowerCase().includes(normalizedQuery) ||
        farmer.location.toLowerCase().includes(normalizedQuery) ||
        farmer.farmType.toLowerCase().includes(normalizedQuery) ||
        farmer.primaryLivestock.toLowerCase().includes(normalizedQuery) ||
        farmer.id.toLowerCase().includes(normalizedQuery)

      const matchesStatus =
        selectedStatus === 'ALL' || farmer.status === selectedStatus

      return matchesQuery && matchesStatus
    })
  }, [farmers, searchQuery, selectedStatus])

  const totalPages = Math.max(1, Math.ceil(filteredFarmers.length / PAGE_SIZE))
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedFarmers = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredFarmers.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredFarmers, safeCurrentPage])

  function handleClearFilters() {
    setSearchQuery('')
    setSelectedStatus('ALL')
    setCurrentPage(1)
  }

  const columns: readonly DataTableColumn<AdminUserRecord>[] = useMemo(
    () => [
      {
        key: 'farmer',
        header: 'Farmer',
        render: (row) => {
          const media = getUserRoleMedia('Farmer')
          return (
            <div className="users-table-cell-user">
              <div className="entity-thumb-box">
                <img src={media.src} alt="" className="entity-thumb-img" />
              </div>
              <div className="users-table-cell-user__meta">
                <span className="data-table__primary-text">{row.name}</span>
                <span className="users-table-cell-user__id">
                  {row.id} • {row.phone}
                </span>
              </div>
            </div>
          )
        },
      },
      {
        key: 'farming',
        header: 'Farm & Livestock',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.farmType}</span>
            <span className="users-table-cell-user__id">
              {row.primaryLivestock}
            </span>
          </div>
        ),
      },
      {
        key: 'animals',
        header: 'Animals',
        render: (row) => (
          <span className="data-table__mono-text">
            {row.totalAnimals} Animals
          </span>
        ),
      },
      {
        key: 'location',
        header: 'Location',
        render: (row) => row.location,
      },
      {
        key: 'registrationDate',
        header: 'Joined',
        render: (row) => row.registrationDate,
      },
      {
        key: 'status',
        header: 'Status',
        render: (row) => (
          <StatusBadge
            label={row.status}
            variant={getStatusBadgeVariant(row.status)}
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
            aria-label={`View profile for ${row.name}`}
            onClick={(event) => {
              event.stopPropagation()
              setSelectedFarmerId(row.id)
            }}
          >
            View Profile
          </button>
        ),
      },
    ],
    []
  )

  const selectedFarmer = useMemo(
    () => farmers.find((item) => item.id === selectedFarmerId) ?? null,
    [farmers, selectedFarmerId]
  )

  function handleUpdateFarmerStatus(id: string, nextStatus: UserAccountStatus) {
    setFarmers((prev) =>
      prev.map((item) => (item.id === id ? { ...item, status: nextStatus } : item))
    )
  }

  if (selectedFarmer) {
    return (
      <UserDetailsModal
        user={selectedFarmer}
        onClose={() => setSelectedFarmerId(null)}
        onUpdateStatus={handleUpdateFarmerStatus}
      />
    )
  }

  const rangeStart =
    filteredFarmers.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const rangeEnd = Math.min(safeCurrentPage * PAGE_SIZE, filteredFarmers.length)

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Farmers"
        description="Manage registered farmer profiles, farming details, and linked livestock records."
      />

      {/* Farmers Overview Metric Cards */}
      <section className="metric-card-grid" aria-label="Farmers Overview">
        <MetricCard
          title="Total Farmers"
          value={summaryCounts.total}
          isActive={selectedStatus === 'ALL'}
          onClick={() => {
            setSelectedStatus('ALL')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
              <circle cx="9" cy="7" r="4" />
              <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
              <path d="M16 3.13a4 4 0 0 1 0 7.75" />
            </svg>
          }
        />
        <MetricCard
          title="Active Farmers"
          value={summaryCounts.active}
          isActive={selectedStatus === 'Active'}
          onClick={() => {
            setSelectedStatus('Active')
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
          title="Tracked Livestock"
          value={summaryCounts.totalLivestock}
          onClick={() => navigate('/animals')}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M12 5c-3.5 0-6 2.5-6 6v4a4 4 0 0 0 4 4h4a4 4 0 0 0 4-4v-4c0-3.5-2.5-6-6-6Z" />
              <path d="M6 8 3 5" />
              <path d="m18 8 3-3" />
              <circle cx="9.5" cy="11.5" r="1" />
              <circle cx="14.5" cy="11.5" r="1" />
            </svg>
          }
        />
        <MetricCard
          title="Pending Accounts"
          value={summaryCounts.pending}
          isActive={selectedStatus === 'Pending'}
          onClick={() => {
            setSelectedStatus('Pending')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <circle cx="12" cy="12" r="10" />
              <polyline points="12 6 12 12 16 14" />
            </svg>
          }
        />
      </section>

      {/* Search & Filter Toolbar */}
      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter registered farmers"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="farmers-search-input" className="form-label">
            Search Farmers
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="farmers-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by farmer name, ID, phone, livestock, or district..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="farmers-status-filter" className="form-label">
            Account Status
          </label>
          <select
            id="farmers-status-filter"
            className="form-select"
            value={selectedStatus}
            onChange={(event) => {
              setSelectedStatus(
                event.target.value as UserAccountStatus | 'ALL'
              )
              setCurrentPage(1)
            }}
          >
            <option value="ALL">All Statuses</option>
            {USER_STATUS_OPTIONS.map((status) => (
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
            disabled={!hasActiveFilters}
            onClick={handleClearFilters}
          >
            Clear Filters
          </button>
        </div>
      </div>

      {/* Farmers Directory Table Card */}
      <section className="dash-card" aria-labelledby="farmers-directory-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2" />
                <circle cx="9" cy="7" r="4" />
                <path d="M22 21v-2a4 4 0 0 0-3-3.87" />
                <path d="M16 3.13a4 4 0 0 1 0 7.75" />
              </svg>
            </span>
            <h2 id="farmers-directory-heading" className="dash-card-title">
              Registered Farmers
            </h2>
          </div>
          <StatusBadge
            label={`${filteredFarmers.length} of ${SAMPLE_USERS_DATA.length} farmers`}
            variant="info"
          />
        </div>

        {filteredFarmers.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedFarmers}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedFarmerId(row.id)}
              ariaLabel="Registered farmers directory table"
            />

            <nav className="users-pagination" aria-label="Farmers table pagination">
              <p className="users-pagination__summary">
                Showing <strong>{rangeStart}</strong>–<strong>{rangeEnd}</strong> of{' '}
                <strong>{filteredFarmers.length}</strong> farmers
              </p>

              <div className="users-pagination__controls">
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  disabled={safeCurrentPage <= 1}
                  onClick={() => setCurrentPage((prev) => Math.max(1, prev - 1))}
                >
                  Previous
                </button>
                <span className="users-pagination__page-indicator" aria-current="page">
                  Page {safeCurrentPage} of {totalPages}
                </span>
                <button
                  type="button"
                  className="btn btn-secondary btn-sm"
                  disabled={safeCurrentPage >= totalPages}
                  onClick={() =>
                    setCurrentPage((prev) => Math.min(totalPages, prev + 1))
                  }
                >
                  Next
                </button>
              </div>
            </nav>
          </>
        ) : (
          <EmptyState
            title="No farmers found"
            description="Try adjusting your search or status filter to find matching farmer profiles."
            actionLabel="Clear Filters"
            onAction={handleClearFilters}
            icon={
              <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8">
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
