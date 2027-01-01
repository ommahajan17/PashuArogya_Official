import { useMemo, useState } from 'react'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import { getAnimalSpeciesMedia } from '../../data/moduleMediaData'
import { AnimalDetailsModal } from './AnimalDetailsModal'
import {
  type AdminAnimalRecord,
  ANIMAL_HEALTH_STATUS_OPTIONS,
  ANIMAL_SPECIES_OPTIONS,
  type AnimalHealthStatus,
  type AnimalSpecies,
  getAnimalHealthBadgeVariant,
  SAMPLE_ANIMALS_DATA,
} from './animalsData'

const PAGE_SIZE = 6

export function AnimalPage() {
  const [animals, setAnimals] = useState<readonly AdminAnimalRecord[]>(
    SAMPLE_ANIMALS_DATA
  )
  const [searchQuery, setSearchQuery] = useState('')
  const [selectedSpecies, setSelectedSpecies] = useState<
    AnimalSpecies | 'ALL'
  >('ALL')
  const [selectedHealthStatus, setSelectedHealthStatus] = useState<
    AnimalHealthStatus | 'ALL'
  >('ALL')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedAnimalId, setSelectedAnimalId] = useState<string | null>(null)

  const summaryCounts = useMemo(() => {
    const total = animals.length
    const healthy = animals.filter((a) => a.healthStatus === 'Healthy').length
    const treating = animals.filter(
      (a) => a.healthStatus === 'Under Treatment'
    ).length
    const critical = animals.filter((a) => a.healthStatus === 'Critical').length
    return { total, healthy, treating, critical }
  }, [animals])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    selectedSpecies !== 'ALL' ||
    selectedHealthStatus !== 'ALL'

  const filteredAnimals = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return animals.filter((animal) => {
      const matchesQuery =
        normalizedQuery.length === 0 ||
        animal.id.toLowerCase().includes(normalizedQuery) ||
        animal.name.toLowerCase().includes(normalizedQuery) ||
        animal.ownerName.toLowerCase().includes(normalizedQuery) ||
        animal.breed.toLowerCase().includes(normalizedQuery) ||
        animal.location.toLowerCase().includes(normalizedQuery)

      const matchesSpecies =
        selectedSpecies === 'ALL' || animal.species === selectedSpecies
      const matchesHealthStatus =
        selectedHealthStatus === 'ALL' ||
        animal.healthStatus === selectedHealthStatus

      return matchesQuery && matchesSpecies && matchesHealthStatus
    })
  }, [animals, searchQuery, selectedSpecies, selectedHealthStatus])

  const totalPages = Math.max(1, Math.ceil(filteredAnimals.length / PAGE_SIZE))
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedAnimals = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredAnimals.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredAnimals, safeCurrentPage])

  function handleClearFilters() {
    setSearchQuery('')
    setSelectedSpecies('ALL')
    setSelectedHealthStatus('ALL')
    setCurrentPage(1)
  }

  const columns: readonly DataTableColumn<AdminAnimalRecord>[] = useMemo(
    () => [
      {
        key: 'animal',
        header: 'Animal & Passport ID',
        render: (row) => {
          const media = getAnimalSpeciesMedia(row.species)
          return (
            <div className="users-table-cell-user">
              <div className="entity-thumb-box">
                <img src={media.src} alt="" className="entity-thumb-img" />
              </div>
              <div className="users-table-cell-user__meta">
                <span className="data-table__primary-text">{row.name}</span>
                <span className="users-table-cell-user__id">
                  {row.id} • {row.gender}
                </span>
              </div>
            </div>
          )
        },
      },
      {
        key: 'speciesBreed',
        header: 'Species & Breed',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.species}</span>
            <span className="users-table-cell-user__id">{row.breed}</span>
          </div>
        ),
      },
      {
        key: 'owner',
        header: 'Owner & Location',
        render: (row) => (
          <div className="users-table-cell-user__meta">
            <span className="data-table__primary-text">{row.ownerName}</span>
            <span className="users-table-cell-user__id">{row.location}</span>
          </div>
        ),
      },
      {
        key: 'age',
        header: 'Age',
        render: (row) => row.age,
      },
      {
        key: 'healthStatus',
        header: 'Health Status',
        render: (row) => (
          <StatusBadge
            label={row.healthStatus}
            variant={getAnimalHealthBadgeVariant(row.healthStatus)}
          />
        ),
      },
      {
        key: 'actions',
        header: 'Passport',
        align: 'right',
        render: (row) => (
          <button
            type="button"
            className="btn btn-secondary btn-sm"
            aria-label={`View passport for ${row.name} (${row.id})`}
            onClick={(event) => {
              event.stopPropagation()
              setSelectedAnimalId(row.id)
            }}
          >
            View Passport
          </button>
        ),
      },
    ],
    []
  )

  const selectedAnimal = useMemo(
    () => animals.find((item) => item.id === selectedAnimalId) ?? null,
    [animals, selectedAnimalId]
  )

  function handleUpdateHealthStatus(
    id: string,
    nextStatus: AnimalHealthStatus
  ) {
    setAnimals((prev) =>
      prev.map((item) =>
        item.id === id ? { ...item, healthStatus: nextStatus } : item
      )
    )
  }

  if (selectedAnimal) {
    return (
      <AnimalDetailsModal
        animal={selectedAnimal}
        onClose={() => setSelectedAnimalId(null)}
        onUpdateHealthStatus={handleUpdateHealthStatus}
      />
    )
  }

  const rangeStart =
    filteredAnimals.length === 0 ? 0 : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const rangeEnd = Math.min(safeCurrentPage * PAGE_SIZE, filteredAnimals.length)

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Animal Registry"
        description="Monitor registered livestock profiles, breed health passports, and veterinary status."
      />

      {/* Animal Overview Metric Cards */}
      <section className="metric-card-grid" aria-label="Animal Registry Overview">
        <MetricCard
          title="Total Animals"
          value={summaryCounts.total}
          isActive={selectedHealthStatus === 'ALL'}
          onClick={() => {
            setSelectedHealthStatus('ALL')
            setCurrentPage(1)
          }}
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
          title="Healthy Animals"
          value={summaryCounts.healthy}
          isActive={selectedHealthStatus === 'Healthy'}
          onClick={() => {
            setSelectedHealthStatus('Healthy')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z" />
              <path d="m9 12 2 2 4-4" />
            </svg>
          }
        />
        <MetricCard
          title="Under Treatment"
          value={summaryCounts.treating}
          isActive={selectedHealthStatus === 'Under Treatment'}
          onClick={() => {
            setSelectedHealthStatus('Under Treatment')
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
          title="Critical Cases"
          value={summaryCounts.critical}
          isActive={selectedHealthStatus === 'Critical'}
          onClick={() => {
            setSelectedHealthStatus('Critical')
            setCurrentPage(1)
          }}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
            </svg>
          }
        />
      </section>

      {/* Search & Filter Controls */}
      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter registered animals"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="animals-search-input" className="form-label">
            Search Animals
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="animals-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by animal ID, name, breed, or owner..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="animals-species-filter" className="form-label">
            Species
          </label>
          <select
            id="animals-species-filter"
            className="form-select"
            value={selectedSpecies}
            onChange={(event) => {
              setSelectedSpecies(event.target.value as AnimalSpecies | 'ALL')
              setCurrentPage(1)
            }}
          >
            <option value="ALL">All Species</option>
            {ANIMAL_SPECIES_OPTIONS.map((species) => (
              <option key={species} value={species}>
                {species}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="animals-health-filter" className="form-label">
            Health Status
          </label>
          <select
            id="animals-health-filter"
            className="form-select"
            value={selectedHealthStatus}
            onChange={(event) => {
              setSelectedHealthStatus(
                event.target.value as AnimalHealthStatus | 'ALL'
              )
              setCurrentPage(1)
            }}
          >
            <option value="ALL">All Statuses</option>
            {ANIMAL_HEALTH_STATUS_OPTIONS.map((status) => (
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

      {/* Animal Records Table Card */}
      <section className="dash-card" aria-labelledby="animals-directory-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M12 5c-3.5 0-6 2.5-6 6v4a4 4 0 0 0 4 4h4a4 4 0 0 0 4-4v-4c0-3.5-2.5-6-6-6Z" />
                <path d="M6 8 3 5" />
                <path d="m18 8 3-3" />
              </svg>
            </span>
            <h2 id="animals-directory-heading" className="dash-card-title">
              Registered Animal Records
            </h2>
          </div>
          <StatusBadge
            label={`${filteredAnimals.length} of ${SAMPLE_ANIMALS_DATA.length} animals`}
            variant="info"
          />
        </div>

        {filteredAnimals.length > 0 ? (
          <>
            <DataTable
              columns={columns}
              data={paginatedAnimals}
              getRowKey={(row) => row.id}
              onRowClick={(row) => setSelectedAnimalId(row.id)}
              ariaLabel="Registered animal records table"
            />

            <nav
              className="users-pagination"
              aria-label="Animal records table pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{rangeStart}</strong>–<strong>{rangeEnd}</strong> of{' '}
                <strong>{filteredAnimals.length}</strong> animal records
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
            title="No animals found"
            description="Try adjusting your search or health filters to view matching animal passports."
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
