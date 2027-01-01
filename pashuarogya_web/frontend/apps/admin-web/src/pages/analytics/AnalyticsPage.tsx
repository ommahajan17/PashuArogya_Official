import { useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import {
  HorizontalBarChart,
  VerticalColumnChart,
} from '../../components/AdminCharts'
import { AnimatedDonutChart } from '../../components/AnimatedDonutChart'
import { DataTable, type DataTableColumn } from '../../components/DataTable'
import { EmptyState } from '../../components/EmptyState'
import { MetricCard } from '../../components/MetricCard'
import { PageHeader } from '../../components/PageHeader'
import { StatusBadge } from '../../components/StatusBadge'
import {
  ANIMAL_SPECIES_OPTIONS,
  SAMPLE_ANIMALS_DATA,
} from '../animals/animalsData'
import { SAMPLE_GOSHALAS_DATA } from '../goshalas/goshalasData'
import {
  HEALTH_CASE_PRIORITY_OPTIONS,
  HEALTH_CASE_STATUS_OPTIONS,
  SAMPLE_HEALTH_CASES_DATA,
} from '../health-cases/healthCasesData'
import { SAMPLE_PHARMACIES_DATA } from '../pharmacies/pharmaciesData'
import { SAMPLE_VETERINARIANS_DATA } from '../veterinarians/veterinariansData'
import {
  ANALYTICS_PERIOD_OPTIONS,
  ANALYTICS_STATE_OPTIONS,
  type AnalyticsMonthPeriod,
  getActivityLevelBadgeVariant,
  type RegionalAnalyticsRecord,
  SAMPLE_REGIONAL_ANALYTICS_DATA,
} from './analyticsData'

const PAGE_SIZE = 6

interface MonthlySummaryRow {
  month: AnalyticsMonthPeriod
  hubsCount: number
  newUsers: number
  registeredAnimals: number
  healthCases: number
  resolvedCases: number
  resolutionRatePercent: number
}

type TrendChartTab = 'registrations' | 'cases'
type BreakdownTab = 'species' | 'case-status' | 'priority'

export function AnalyticsPage() {
  const navigate = useNavigate()
  const [selectedPeriod, setSelectedPeriod] = useState<
    AnalyticsMonthPeriod | 'All'
  >('All')
  const [selectedState, setSelectedState] = useState<string>('All')
  const [searchQuery, setSearchQuery] = useState('')
  const [currentPage, setCurrentPage] = useState(1)
  const [trendTab, setTrendTab] = useState<TrendChartTab>('registrations')
  const [breakdownTab, setBreakdownTab] = useState<BreakdownTab>('species')

  const filteredRegionalRecords = useMemo(() => {
    const normalizedQuery = searchQuery.trim().toLowerCase()

    return SAMPLE_REGIONAL_ANALYTICS_DATA.filter((record) => {
      const matchesPeriod =
        selectedPeriod === 'All' || record.month === selectedPeriod
      const matchesState =
        selectedState === 'All' || record.state === selectedState

      if (!matchesPeriod || !matchesState) {
        return false
      }

      if (!normalizedQuery) {
        return true
      }

      return (
        record.state.toLowerCase().includes(normalizedQuery) ||
        record.districtHub.toLowerCase().includes(normalizedQuery) ||
        record.month.toLowerCase().includes(normalizedQuery) ||
        record.primarySpecies.toLowerCase().includes(normalizedQuery) ||
        record.id.toLowerCase().includes(normalizedQuery)
      )
    })
  }, [selectedPeriod, selectedState, searchQuery])

  const aggregatedTotals = useMemo(() => {
    return filteredRegionalRecords.reduce(
      (acc, row) => {
        acc.totalUsers += row.sampleUsers
        acc.registeredAnimals += row.sampleAnimals
        acc.healthCases += row.sampleHealthCases
        acc.resolvedHealthCases += row.resolvedHealthCases
        acc.verifiedVeterinarians += row.verifiedVeterinarians
        acc.registeredGoshalas += row.registeredGoshalas
        acc.registeredPharmacies += row.registeredPharmacies
        return acc
      },
      {
        totalUsers: 0,
        registeredAnimals: 0,
        healthCases: 0,
        resolvedHealthCases: 0,
        verifiedVeterinarians: 0,
        registeredGoshalas: 0,
        registeredPharmacies: 0,
      }
    )
  }, [filteredRegionalRecords])

  const monthlyGrowthRows = useMemo<readonly MonthlySummaryRow[]>(() => {
    const periodsToInclude =
      selectedPeriod === 'All' ? ANALYTICS_PERIOD_OPTIONS : [selectedPeriod]

    return periodsToInclude.map((month) => {
      const recordsForMonth = filteredRegionalRecords.filter(
        (r) => r.month === month
      )
      const newUsers = recordsForMonth.reduce(
        (sum, r) => sum + r.sampleUsers,
        0
      )
      const registeredAnimals = recordsForMonth.reduce(
        (sum, r) => sum + r.sampleAnimals,
        0
      )
      const healthCases = recordsForMonth.reduce(
        (sum, r) => sum + r.sampleHealthCases,
        0
      )
      const resolvedCases = recordsForMonth.reduce(
        (sum, r) => sum + r.resolvedHealthCases,
        0
      )
      const resolutionRatePercent =
        healthCases > 0 ? Math.round((resolvedCases / healthCases) * 100) : 0

      return {
        month,
        hubsCount: recordsForMonth.length,
        newUsers,
        registeredAnimals,
        healthCases,
        resolvedCases,
        resolutionRatePercent,
      }
    })
  }, [filteredRegionalRecords, selectedPeriod])

  const registrationChartColumns = useMemo(
    () =>
      monthlyGrowthRows.map((row) => ({
        key: row.month,
        label: row.month,
        shortLabel: row.month.split(' ')[0]?.slice(0, 3) ?? row.month,
        primary: row.registeredAnimals,
        secondary: row.newUsers,
      })),
    [monthlyGrowthRows]
  )

  const caseChartColumns = useMemo(
    () =>
      monthlyGrowthRows.map((row) => ({
        key: row.month,
        label: row.month,
        shortLabel: row.month.split(' ')[0]?.slice(0, 3) ?? row.month,
        primary: row.healthCases,
        secondary: row.resolvedCases,
      })),
    [monthlyGrowthRows]
  )

  const donutBreakdown = useMemo(() => {
    if (breakdownTab === 'case-status') {
      const colors: Record<string, string> = {
        Open: '#4f46e5',
        'Under Treatment': '#d97706',
        Resolved: '#1f8a4c',
      }
      return {
        centerLabel: 'Health Cases',
        segments: HEALTH_CASE_STATUS_OPTIONS.map((status) => ({
          key: status,
          label: status,
          value: SAMPLE_HEALTH_CASES_DATA.filter((c) => c.status === status).length,
          color: colors[status] ?? '#2d6a4f',
        })),
      }
    }

    if (breakdownTab === 'priority') {
      const colors: Record<string, string> = {
        Critical: '#dc2626',
        High: '#d97706',
        Medium: '#4f46e5',
        Low: '#1f8a4c',
      }
      return {
        centerLabel: 'Case Priority',
        segments: HEALTH_CASE_PRIORITY_OPTIONS.map((priority) => ({
          key: priority,
          label: priority,
          value: SAMPLE_HEALTH_CASES_DATA.filter((c) => c.priority === priority)
            .length,
          color: colors[priority] ?? '#2d6a4f',
        })),
      }
    }

    const palette = ['#1b4332', '#2e8b5e', '#d97706', '#4f46e5']
    return {
      centerLabel: 'Registered Animals',
      segments: ANIMAL_SPECIES_OPTIONS.map((species, idx) => ({
        key: species,
        label: species,
        value: SAMPLE_ANIMALS_DATA.filter((a) => a.species === species).length,
        color: palette[idx % palette.length],
      })),
    }
  }, [breakdownTab])

  const partnerVerificationBars = useMemo(() => {
    const vetVerified = SAMPLE_VETERINARIANS_DATA.filter(
      (v) => v.verificationStatus === 'Verified'
    ).length
    const goshalaVerified = SAMPLE_GOSHALAS_DATA.filter(
      (g) => g.verificationStatus === 'Verified'
    ).length
    const pharmacyVerified = SAMPLE_PHARMACIES_DATA.filter(
      (p) => p.verificationStatus === 'Verified'
    ).length

    return [
      {
        key: 'vets',
        label: 'Verified Veterinarians',
        value: vetVerified,
        secondaryText: `${vetVerified} of ${SAMPLE_VETERINARIANS_DATA.length}`,
        color: '#1b4332',
        route: '/veterinarians',
      },
      {
        key: 'pharmacies',
        label: 'Verified Pharmacies',
        value: pharmacyVerified,
        secondaryText: `${pharmacyVerified} of ${SAMPLE_PHARMACIES_DATA.length}`,
        color: '#2d6a4f',
        route: '/pharmacies',
      },
      {
        key: 'goshalas',
        label: 'Verified Goshalas',
        value: goshalaVerified,
        secondaryText: `${goshalaVerified} of ${SAMPLE_GOSHALAS_DATA.length}`,
        color: '#40916c',
        route: '/goshalas',
      },
    ]
  }, [])

  const totalPages = Math.max(
    1,
    Math.ceil(filteredRegionalRecords.length / PAGE_SIZE)
  )
  const safeCurrentPage = Math.min(currentPage, totalPages)

  const paginatedRegionalRecords = useMemo(() => {
    const startIndex = (safeCurrentPage - 1) * PAGE_SIZE
    return filteredRegionalRecords.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredRegionalRecords, safeCurrentPage])

  const hasActiveFilters =
    selectedPeriod !== 'All' ||
    selectedState !== 'All' ||
    searchQuery.trim().length > 0

  function handleClearFilters() {
    setSelectedPeriod('All')
    setSelectedState('All')
    setSearchQuery('')
    setCurrentPage(1)
  }

  const monthlyColumns: readonly DataTableColumn<MonthlySummaryRow>[] = useMemo(
    () => [
      {
        key: 'month',
        header: 'Reporting Period',
        render: (row) => (
          <span className="data-table__primary-text">{row.month}</span>
        ),
      },
      {
        key: 'hubsCount',
        header: 'Regional Hubs',
        render: (row) => `${row.hubsCount} hubs`,
      },
      {
        key: 'newUsers',
        header: 'User Registrations',
        render: (row) => (
          <span className="data-table__mono-text">
            {row.newUsers.toLocaleString()}
          </span>
        ),
      },
      {
        key: 'registeredAnimals',
        header: 'Animals Registered',
        render: (row) => (
          <span className="data-table__mono-text">
            {row.registeredAnimals.toLocaleString()}
          </span>
        ),
      },
      {
        key: 'healthCases',
        header: 'Health Cases Logged',
        render: (row) => (
          <span className="data-table__mono-text">
            {row.resolvedCases} / {row.healthCases} resolved
          </span>
        ),
      },
      {
        key: 'resolutionRate',
        header: 'Resolution Rate',
        render: (row) => (
          <StatusBadge
            label={
              row.healthCases > 0
                ? `${row.resolutionRatePercent}% Resolved`
                : 'No Cases'
            }
            variant={
              row.resolutionRatePercent >= 80
                ? 'success'
                : row.healthCases > 0
                  ? 'info'
                  : 'neutral'
            }
          />
        ),
      },
    ],
    []
  )

  const regionalColumns: readonly DataTableColumn<RegionalAnalyticsRecord>[] =
    useMemo(
      () => [
        {
          key: 'region',
          header: 'State & Hub',
          render: (row) => (
            <div className="users-table-cell-user__meta">
              <span className="data-table__primary-text">{row.state}</span>
              <span className="users-table-cell-user__id">
                {row.districtHub}
              </span>
            </div>
          ),
        },
        {
          key: 'month',
          header: 'Period',
          render: (row) => (
            <span className="data-table__mono-text">{row.month}</span>
          ),
        },
        {
          key: 'primarySpecies',
          header: 'Primary Species',
          render: (row) => (
            <span className="users-role-pill">{row.primarySpecies}</span>
          ),
        },
        {
          key: 'usersAndAnimals',
          header: 'Users / Animals',
          render: (row) => (
            <div className="users-table-cell-user__meta">
              <span className="data-table__primary-text">
                {row.sampleUsers.toLocaleString()} users
              </span>
              <span className="users-table-cell-user__id">
                {row.sampleAnimals.toLocaleString()} animals
              </span>
            </div>
          ),
        },
        {
          key: 'healthCases',
          header: 'Health Cases',
          render: (row) => (
            <div className="users-table-cell-user__meta">
              <span className="data-table__primary-text">
                {row.sampleHealthCases} cases
              </span>
              <span className="users-table-cell-user__id">
                {row.resolvedHealthCases} resolved
              </span>
            </div>
          ),
        },
        {
          key: 'partners',
          header: 'Directory Partners',
          render: (row) => (
            <span className="data-table__mono-text">
              {row.verifiedVeterinarians}V • {row.registeredGoshalas}G •{' '}
              {row.registeredPharmacies}P
            </span>
          ),
        },
        {
          key: 'activityLevel',
          header: 'Activity',
          render: (row) => (
            <StatusBadge
              label={row.activityLevel}
              variant={getActivityLevelBadgeVariant(row.activityLevel)}
            />
          ),
        },
      ],
      []
    )

  const showingFrom =
    filteredRegionalRecords.length === 0
      ? 0
      : (safeCurrentPage - 1) * PAGE_SIZE + 1
  const showingTo = Math.min(
    safeCurrentPage * PAGE_SIZE,
    filteredRegionalRecords.length
  )

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Analytics"
        description="Analyze monthly registrations, livestock distribution, case resolution rates, and partner verifications."
      />

      {/* Filter Controls Bar */}
      <div
        className="users-filters-bar"
        role="search"
        aria-label="Filter analytics by date range and region"
      >
        <div className="form-field users-filters-bar__search">
          <label htmlFor="analytics-search-input" className="form-label">
            Search Regional Hubs or Species
          </label>
          <div className="users-search-input-wrapper">
            <span className="users-search-input-icon" aria-hidden="true">
              <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="11" cy="11" r="8" />
                <line x1="21" y1="21" x2="16.65" y2="16.65" />
              </svg>
            </span>
            <input
              id="analytics-search-input"
              type="search"
              className="form-input users-search-input"
              placeholder="Search by state, hub, month, or primary species..."
              value={searchQuery}
              onChange={(event) => {
                setSearchQuery(event.target.value)
                setCurrentPage(1)
              }}
            />
          </div>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="analytics-period-filter" className="form-label">
            Reporting Period
          </label>
          <select
            id="analytics-period-filter"
            className="form-select"
            value={selectedPeriod}
            onChange={(event) => {
              setSelectedPeriod(
                event.target.value as AnalyticsMonthPeriod | 'All'
              )
              setCurrentPage(1)
            }}
          >
            <option value="All">All Periods (Jan – Apr 2026)</option>
            {ANALYTICS_PERIOD_OPTIONS.map((period) => (
              <option key={period} value={period}>
                {period}
              </option>
            ))}
          </select>
        </div>

        <div className="form-field users-filters-bar__select">
          <label htmlFor="analytics-state-filter" className="form-label">
            State / Region
          </label>
          <select
            id="analytics-state-filter"
            className="form-select"
            value={selectedState}
            onChange={(event) => {
              setSelectedState(event.target.value)
              setCurrentPage(1)
            }}
          >
            <option value="All">All States</option>
            {ANALYTICS_STATE_OPTIONS.map((stateName) => (
              <option key={stateName} value={stateName}>
                {stateName}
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

      {/* Balanced 4-Column Metric Grid */}
      <section className="metric-card-grid" aria-label="Platform Overview Metrics">
        <MetricCard
          title="Cohort Users"
          value={aggregatedTotals.totalUsers.toLocaleString()}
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
          title="Registered Animals"
          value={aggregatedTotals.registeredAnimals.toLocaleString()}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M12 5c-3.5 0-6 2.5-6 6v4a4 4 0 0 0 4 4h4a4 4 0 0 0 4-4v-4c0-3.5-2.5-6-6-6Z" />
              <path d="M6 8 3 5" />
              <path d="m18 8 3-3" />
            </svg>
          }
        />
        <MetricCard
          title="Health Cases Logged"
          value={aggregatedTotals.healthCases.toLocaleString()}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
            </svg>
          }
        />
        <MetricCard
          title="Verified Pharmacies"
          value={aggregatedTotals.registeredPharmacies.toLocaleString()}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <rect x="4" y="5" width="16" height="16" rx="2" />
              <path d="M9 2h6v3H9z" />
              <path d="M12 10v6" />
              <path d="M9 13h6" />
            </svg>
          }
        />
      </section>

      {/* Primary Interactive Bar Charts + Donut Breakdown */}
      <div className="dashboard-charts-grid">
        <section
          className="dash-card"
          aria-labelledby="analytics-trends-chart-heading"
        >
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <line x1="18" y1="20" x2="18" y2="10" />
                  <line x1="12" y1="20" x2="12" y2="4" />
                  <line x1="6" y1="20" x2="6" y2="14" />
                </svg>
              </span>
              <h2 id="analytics-trends-chart-heading" className="dash-card-title">
                Monthly Performance Bar Chart
              </h2>
            </div>

            <div className="dash-card-tabs" role="tablist" aria-label="Trend bar chart mode">
              <button
                type="button"
                role="tab"
                aria-selected={trendTab === 'registrations'}
                className={`dash-card-tab-btn${trendTab === 'registrations' ? ' is-active' : ''}`}
                onClick={() => setTrendTab('registrations')}
              >
                Animals &amp; Users
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={trendTab === 'cases'}
                className={`dash-card-tab-btn${trendTab === 'cases' ? ' is-active' : ''}`}
                onClick={() => setTrendTab('cases')}
              >
                Health Cases
              </button>
            </div>
          </div>

          {trendTab === 'registrations' ? (
            <VerticalColumnChart
              data={registrationChartColumns}
              primaryLabel="Animals"
              secondaryLabel="Users"
              primaryColor="#1b4332"
              secondaryColor="#52b788"
              ariaLabel="Monthly registered animals and users vertical bar chart"
            />
          ) : (
            <VerticalColumnChart
              data={caseChartColumns}
              primaryLabel="Logged Cases"
              secondaryLabel="Resolved"
              primaryColor="#2d6a4f"
              secondaryColor="#34a06c"
              ariaLabel="Monthly logged versus resolved health cases vertical bar chart"
            />
          )}
        </section>

        <section
          className="dash-card"
          aria-labelledby="analytics-donut-breakdown-heading"
        >
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M21.21 15.89A10 10 0 1 1 8 2.83" />
                  <path d="M22 12A10 10 0 0 0 12 2v10z" />
                </svg>
              </span>
              <h2 id="analytics-donut-breakdown-heading" className="dash-card-title">
                Livestock &amp; Clinical Split
              </h2>
            </div>

            <div className="dash-card-tabs" role="tablist" aria-label="Donut breakdown selector">
              <button
                type="button"
                role="tab"
                aria-selected={breakdownTab === 'species'}
                className={`dash-card-tab-btn${breakdownTab === 'species' ? ' is-active' : ''}`}
                onClick={() => setBreakdownTab('species')}
              >
                Species
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={breakdownTab === 'case-status'}
                className={`dash-card-tab-btn${breakdownTab === 'case-status' ? ' is-active' : ''}`}
                onClick={() => setBreakdownTab('case-status')}
              >
                Status
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={breakdownTab === 'priority'}
                className={`dash-card-tab-btn${breakdownTab === 'priority' ? ' is-active' : ''}`}
                onClick={() => setBreakdownTab('priority')}
              >
                Priority
              </button>
            </div>
          </div>

          <AnimatedDonutChart
            segments={donutBreakdown.segments}
            centerLabel={donutBreakdown.centerLabel}
            ariaLabel={`${donutBreakdown.centerLabel} breakdown donut chart`}
          />
        </section>
      </div>

      {/* Partner Verification Bar Chart + Monthly Growth Summary Table */}
      <div className="dashboard-columns">
        <section
          className="dash-card"
          aria-labelledby="analytics-monthly-trends-heading"
        >
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <polyline points="22 12 18 12 15 21 9 3 6 12 2 12" />
                </svg>
              </span>
              <h2 id="analytics-monthly-trends-heading" className="dash-card-title">
                Monthly Cohort Summary
              </h2>
            </div>
            <StatusBadge
              label={selectedPeriod === 'All' ? 'Jan – Apr 2026' : selectedPeriod}
              variant="info"
            />
          </div>

          <DataTable
            columns={monthlyColumns}
            data={monthlyGrowthRows}
            getRowKey={(row) => row.month}
            ariaLabel="Monthly user growth and animal registration trends table"
          />
        </section>

        <section
          className="dash-card"
          aria-labelledby="analytics-partner-activity-heading"
        >
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10Z" />
                  <path d="m9 12 2 2 4-4" />
                </svg>
              </span>
              <h2 id="analytics-partner-activity-heading" className="dash-card-title">
                Partner Verification Progress
              </h2>
            </div>
            <StatusBadge label="3 Directories" variant="success" />
          </div>

          <HorizontalBarChart
            items={partnerVerificationBars}
            ariaLabel="Partner verification horizontal bar chart"
            onSelectItem={(item) => {
              const target = partnerVerificationBars.find((p) => p.key === item.key)
              if (target) {
                navigate(target.route)
              }
            }}
          />
        </section>
      </div>

      {/* Regional & Location-Based Distribution Table */}
      <section
        className="dash-card"
        aria-labelledby="analytics-regional-table-heading"
      >
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <line x1="18" y1="20" x2="18" y2="10" />
                <line x1="12" y1="20" x2="12" y2="4" />
                <line x1="6" y1="20" x2="6" y2="14" />
              </svg>
            </span>
            <h2
              id="analytics-regional-table-heading"
              className="dash-card-title"
            >
              Regional Distribution Table
            </h2>
          </div>
          <StatusBadge
            label={`${filteredRegionalRecords.length} of ${SAMPLE_REGIONAL_ANALYTICS_DATA.length} cohorts`}
            variant="info"
          />
        </div>

        {filteredRegionalRecords.length > 0 ? (
          <>
            <DataTable
              columns={regionalColumns}
              data={paginatedRegionalRecords}
              getRowKey={(row) => row.id}
              ariaLabel="Regional livestock healthcare analytics table"
            />

            <nav
              className="users-pagination"
              aria-label="Regional analytics pagination"
            >
              <p className="users-pagination__summary">
                Showing <strong>{showingFrom}</strong>–<strong>{showingTo}</strong> of{' '}
                <strong>{filteredRegionalRecords.length}</strong> regional analytics records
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
            title="No matching regional analytics records"
            description="No regional cohorts match your selected reporting period or state filter."
            actionLabel="Clear Filters"
            onAction={handleClearFilters}
            icon={
              <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <line x1="18" y1="20" x2="18" y2="10" />
                <line x1="12" y1="20" x2="12" y2="4" />
                <line x1="6" y1="20" x2="6" y2="14" />
              </svg>
            }
          />
        )}
      </section>
    </div>
  )
}
