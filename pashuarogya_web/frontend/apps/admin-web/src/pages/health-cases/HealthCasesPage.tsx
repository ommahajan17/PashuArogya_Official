import { useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { getAnimalSpeciesMedia } from '../../data/moduleMediaData'
import { HealthCaseDetailsModal } from './HealthCaseDetailsModal'
import {
  type AdminHealthCaseRecord,
  getHealthCasePriorityBadgeVariant,
  getHealthCaseStatusBadgeVariant,
  HEALTH_CASE_PRIORITY_OPTIONS,
  HEALTH_CASE_STATUS_OPTIONS,
  type HealthCasePriority,
  type HealthCaseStatus,
  SAMPLE_HEALTH_CASES_DATA,
} from './healthCasesData'

const PAGE_SIZE = 6

export function HealthCasesPage() {
  const [cases, setCases] = useState<readonly AdminHealthCaseRecord[]>(
    SAMPLE_HEALTH_CASES_DATA
  )
  const [searchQuery, setSearchQuery] = useState('')
  const [selectedStatus, setSelectedStatus] = useState<
    HealthCaseStatus | 'ALL'
  >('ALL')
  const [selectedPriority, setSelectedPriority] = useState<
    HealthCasePriority | 'ALL'
  >('ALL')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedCaseId, setSelectedCaseId] = useState<string | null>(null)

  const summaryCounts = useMemo(() => {
    const total = cases.length
    const open = cases.filter((record) => record.status === 'Open').length
    const treating = cases.filter(
      (record) => record.status === 'Under Treatment'
    ).length
    const resolved = cases.filter((record) => record.status === 'Resolved').length
    return { total, open, treating, resolved }
  }, [cases])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    selectedStatus !== 'ALL' ||
    selectedPriority !== 'ALL'

  const filteredCases = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return cases.filter((record) => {
      const matchesQuery =
        normalizedQuery.length === 0 ||
        record.id.toLowerCase().includes(normalizedQuery) ||
        record.animalName.toLowerCase().includes(normalizedQuery) ||
        record.ownerName.toLowerCase().includes(normalizedQuery) ||
        record.assignedVeterinarian.toLowerCase().includes(normalizedQuery)

      const matchesStatus =
        selectedStatus === 'ALL' || record.status === selectedStatus
      const matchesPriority =
        selectedPriority === 'ALL' || record.priority === selectedPriority

      return matchesQuery && matchesStatus && matchesPriority
    })
  }, [cases, searchQuery, selectedStatus, selectedPriority])

  const totalPages = Math.max(1, Math.ceil(filteredCases.length / PAGE_SIZE))
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedCases = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredCases.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredCases, safeCurrentPage])

  function handleClearFilters() {
    setSearchQuery('')
    setSelectedStatus('ALL')
    setSelectedPriority('ALL')
    setCurrentPage(1)
  }

  const columns: readonly DataTableColumn<AdminHealthCaseRecord>[] = useMemo(
    () => [
      {
        key: 'animal',
        header: 'Case & Animal',
        render: (row) => {
          const media = getAnimalSpeciesMedia(row.species)
          return (
            <div className="users-table-cell-user">
              <div className="entity-thumb-box">
                <img src={media.src} alt="" className="entity-thumb-img" />
              </div>
              <div className="users-table-cell-user__meta">
                <span className="data-table__primary-text">
                  {row.id} • {row.animalName}
                </span>
                <span className="users-table-cell-user__id">
                  {row.species} ({row.breed}) • {row.ownerName}
                </span>
              </div>
            </div>
          )
        },
      },
      {
        key: 'healthConcern',
        header: 'Health Concern',
        render: (row) => (
          <span className="health-cases-concern-text">{row.healthConcern}</span>
        ),
      },
      {
        key: 'assignedVet',
        header: 'Assigned Vet',
        render: (row) => row.assignedVeterinarian,
      },
      {
        key: 'priority',
        header: 'Priority',
        render: (row) => (
          <StatusBadge
            label={row.priority}
            variant={getHealthCasePriorityBadgeVariant(row.priority)}
          />
        ),
      },
      {
        key: 'status',
        header: 'Status',
        render: (row) => (
          <StatusBadge
            label={row.status}
            variant={getHealthCaseStatusBadgeVariant(row.status)}
          />
        ),
      },
      {
        key: 'actions',
        header: 'Case File',
        align: 'right',
        render: (row) => (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            aria-label={`View case file ${row.id} (${row.animalName})`}
            onClick={(event) => {
              event.stopPropagation()
              setSelectedCaseId(row.id)
            }}
          >
            View Case
          </button>
        ),
      },
    ],
    []
  )

  const selectedCase = useMemo(
    () => cases.find((item) => item.id === selectedCaseId) ?? null,
    [cases, selectedCaseId]
  )

  function handleUpdateCaseStatus(id: string, nextStatus: HealthCaseStatus) {
    const todayLabel = new Date().toLocaleDateString('en-GB', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
    })
    setCases((prev) =>
      prev.map((item) =>
        item.id === id
          ? { ...item, status: nextStatus, lastUpdatedDate: todayLabel }
          : item
      )
    )
  }

  if (selectedCase) {
    return (
      <HealthCaseDetailsModal
        healthCase={selectedCase}
        onClose={() => setSelectedCaseId(null)}
        onUpdateStatus={handleUpdateCaseStatus}
      />
    )
  }

  const rangeStart =
    filteredCases.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const rangeEnd = Math.min(safeCurrentPage * PAGE_SIZE, filteredCases.length)

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Health Cases"
        description="Review animal triage cases, veterinary assignments, and treatment progress."
      />

      {/* Health Case Overview Metric Cards */}
      <section className="metric-card-grid" aria-label="Health Cases Overview">
        <MetricCard
          title="Total Cases"
          value={summaryCounts.total}
          isActive={selectedStatus === 'ALL'}
          onClick={() => {
            setSelectedStatus('ALL')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
            </svg>
          }
        />
        <MetricCard
          title="Open Cases"
          value={summaryCounts.open}
          isActive={selectedStatus === 'Open'}
          onClick={() => {
            setSelectedStatus('Open')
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
          title="Under Treatment"
          value={summaryCounts.treating}
          isActive={selectedStatus === 'Under Treatment'}
          onClick={() => {
            setSelectedStatus('Under Treatment')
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
          title="Resolved Cases"
          value={summaryCounts.resolved}
          isActive={selectedStatus === 'Resolved'}
          onClick={() => {
            setSelectedStatus('Resolved')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z" />
              <path d="m9 12 2 2 4-4" />
            </svg>
          }
        />
      </section>

      {/* Search & Filter Controls */}
      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter health cases"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="health-cases-search-input" className="form-label">
            Search Health Cases
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="health-cases-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by case ID, animal name, owner, or veterinarian..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="health-cases-status-filter" className="form-label">
            Case Status
          </label>
          <select
            id="health-cases-status-filter"
            className="form-select"
            value={selectedStatus}
            onChange={(event) => {
              setSelectedStatus(event.target.value as HealthCaseStatus | 'ALL')
              setCurrentPage(1)
            }}
          >
            <option value="ALL">All Statuses</option>
            {HEALTH_CASE_STATUS_OPTIONS.map((status) => (
              <option key={status} value={status}>
                {status}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="health-cases-priority-filter" className="form-label">
            Priority
          </label>
          <select
            id="health-cases-priority-filter"
            className="form-select"
            value={selectedPriority}
            onChange={(event) => {
              setSelectedPriority(
                event.target.value as HealthCasePriority | 'ALL'
              )
              setCurrentPage(1)
            }}
          >
            <option value="ALL">All Priorities</option>
            {HEALTH_CASE_PRIORITY_OPTIONS.map((priority) => (
              <option key={priority} value={priority}>
                {priority}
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

      {/* Health Cases Table Card */}
      <section
        className="dash-card"
        aria-labelledby="health-cases-directory-heading"
      >
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
              </svg>
            </span>
            <h2 id="health-cases-directory-heading" className="dash-card-title">
              Animal Health Cases
            </h2>
          </div>
          <StatusBadge
            label={`${filteredCases.length} of ${SAMPLE_HEALTH_CASES_DATA.length} cases`}
            variant="info"
          />
        </div>

        {filteredCases.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedCases}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedCaseId(row.id)}
              ariaLabel="Animal health cases table"
            />

            <nav
              className="users-pagination"
              aria-label="Health cases table pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{rangeStart}</strong>–<strong>{rangeEnd}</strong> of{' '}
                <strong>{filteredCases.length}</strong> case records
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
            title="No health cases found"
            description="Try adjusting your search or priority filters to find matching case logs."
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
