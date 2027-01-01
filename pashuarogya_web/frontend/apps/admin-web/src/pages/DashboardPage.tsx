import { useMemo, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import {
  HorizontalBarChart,
  VerticalColumnChart,
} from '../components/AdminCharts'
import {
  AnimatedDonutChart,
  type DonutSegmentItem,
} from '../components/AnimatedDonutChart'
import { DataTable, type DataTableColumn } from '../components/DataTable'
import { MetricCard } from '../components/MetricCard'
import { PageHeader } from '../components/PageHeader'
import { StatusBadge, type StatusBadgeVariant } from '../components/StatusBadge'
import {
  ANALYTICS_PERIOD_OPTIONS,
  SAMPLE_REGIONAL_ANALYTICS_DATA,
} from './analytics/analyticsData'
import { ANIMAL_SPECIES_OPTIONS, SAMPLE_ANIMALS_DATA } from './animals/animalsData'
import { SAMPLE_GOSHALAS_DATA } from './goshalas/goshalasData'
import { SAMPLE_HEALTH_CASES_DATA } from './health-cases/healthCasesData'
import { SAMPLE_PHARMACIES_DATA } from './pharmacies/pharmaciesData'
import { useVerificationQueue } from './verification/verificationStore'
import { SAMPLE_VETERINARIANS_DATA } from './veterinarians/veterinariansData'

type BarChartTab = 'monthly-growth' | 'case-resolution' | 'regional-states'
type DonutTab = 'health-cases' | 'species' | 'verifications'

interface ActivityRow {
  id: string
  activity: string
  module: string
  route: string
  statusLabel: string
  statusVariant: StatusBadgeVariant
  date: string
}

const RECENT_ACTIVITY_ROWS: readonly ActivityRow[] = [
  {
    id: 'act-1',
    activity: 'Dr. Aarav Kulkarni — Veterinarian dossier queued',
    module: 'Veterinary',
    route: '/verification?tab=veterinarians',
    statusLabel: 'Under Review',
    statusVariant: 'info',
    date: 'Today, 10:15 AM',
  },
  {
    id: 'act-2',
    activity: 'KrishiVet Medicos — License compliance verified',
    module: 'Pharmacy',
    route: '/pharmacies',
    statusLabel: 'Verified',
    statusVariant: 'success',
    date: 'Today, 09:30 AM',
  },
  {
    id: 'act-3',
    activity: 'Kamdhenu Goshala Trust — Sanctuary intake check',
    module: 'Goshala',
    route: '/verification?tab=goshalas',
    statusLabel: 'Pending',
    statusVariant: 'warning',
    date: 'Yesterday, 04:45 PM',
  },
  {
    id: 'act-4',
    activity: 'Case #HC-3001 (Lakshmi) — Urgent triage logged',
    module: 'Health Cases',
    route: '/health-cases',
    statusLabel: 'Open',
    statusVariant: 'danger',
    date: 'Yesterday, 02:10 PM',
  },
]

const ACTIVITY_COLUMNS: readonly DataTableColumn<ActivityRow>[] = [
  {
    key: 'activity',
    header: 'Activity',
    render: (row) => (
      <div className="users-table-cell-user__meta">
        <span className="data-table__primary-text">{row.activity}</span>
        <span className="users-table-cell-user__id">{row.module}</span>
      </div>
    ),
  },
  {
    key: 'status',
    header: 'Status',
    render: (row) => (
      <StatusBadge label={row.statusLabel} variant={row.statusVariant} />
    ),
  },
  {
    key: 'date',
    header: 'Time',
    align: 'right',
    render: (row) => (
      <span className="data-table__mono-text">{row.date}</span>
    ),
  },
]

export function DashboardPage() {
  const navigate = useNavigate()
  const {
    pendingCountsByCategory,
    totalCountsByCategory,
    totalPendingCount,
  } = useVerificationQueue()
  const [barTab, setBarTab] = useState<BarChartTab>('monthly-growth')
  const [donutTab, setDonutTab] = useState<DonutTab>('health-cases')

  const pendingVerificationCards = useMemo(
    () => [
      {
        id: 'pending-veterinarians',
        label: 'Pending Veterinarians',
        count: pendingCountsByCategory.veterinarians,
        total: totalCountsByCategory.veterinarians,
        cta: 'Review Veterinarians',
        route: '/verification?tab=veterinarians',
        icon: (
          <svg
            width="20"
            height="20"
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
        id: 'pending-goshalas',
        label: 'Pending Goshalas',
        count: pendingCountsByCategory.goshalas,
        total: totalCountsByCategory.goshalas,
        cta: 'Review Goshalas',
        route: '/verification?tab=goshalas',
        icon: (
          <svg
            width="20"
            height="20"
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
    ],
    [pendingCountsByCategory, totalCountsByCategory]
  )

  // Platform totals calculated from regional analytics + directory samples
  const platformTotals = useMemo(() => {
    return SAMPLE_REGIONAL_ANALYTICS_DATA.reduce(
      (acc, row) => {
        acc.users += row.sampleUsers
        acc.animals += row.sampleAnimals
        acc.vets += row.verifiedVeterinarians
        acc.cases += row.sampleHealthCases
        acc.resolvedCases += row.resolvedHealthCases
        acc.goshalas += row.registeredGoshalas
        acc.pharmacies += row.registeredPharmacies
        return acc
      },
      {
        users: 0,
        animals: 0,
        vets: 0,
        cases: 0,
        resolvedCases: 0,
        goshalas: 0,
        pharmacies: 0,
      }
    )
  }, [])

  const openCasesCount = useMemo(
    () =>
      SAMPLE_HEALTH_CASES_DATA.filter((item) => item.status !== 'Resolved').length,
    []
  )

  const monthlyGrowthColumns = useMemo(() => {
    return ANALYTICS_PERIOD_OPTIONS.map((period) => {
      const items = SAMPLE_REGIONAL_ANALYTICS_DATA.filter(
        (r) => r.month === period
      )
      const users = items.reduce((s, r) => s + r.sampleUsers, 0)
      const animals = items.reduce((s, r) => s + r.sampleAnimals, 0)
      return {
        key: period,
        label: period,
        shortLabel: period.split(' ')[0]?.slice(0, 3) ?? period,
        primary: animals,
        secondary: users,
      }
    })
  }, [])

  const monthlyResolutionColumns = useMemo(() => {
    return ANALYTICS_PERIOD_OPTIONS.map((period) => {
      const items = SAMPLE_REGIONAL_ANALYTICS_DATA.filter(
        (r) => r.month === period
      )
      const totalCases = items.reduce((s, r) => s + r.sampleHealthCases, 0)
      const resolvedCases = items.reduce((s, r) => s + r.resolvedHealthCases, 0)
      return {
        key: period,
        label: period,
        shortLabel: period.split(' ')[0]?.slice(0, 3) ?? period,
        primary: totalCases,
        secondary: resolvedCases,
      }
    })
  }, [])

  const topStatesBars = useMemo(() => {
    const stateTotals = new Map<string, { animals: number; users: number }>()
    SAMPLE_REGIONAL_ANALYTICS_DATA.forEach((row) => {
      const prev = stateTotals.get(row.state) ?? { animals: 0, users: 0 }
      stateTotals.set(row.state, {
        animals: prev.animals + row.sampleAnimals,
        users: prev.users + row.sampleUsers,
      })
    })
    return Array.from(stateTotals.entries())
      .map(([state, stats]) => ({
        key: state,
        label: state,
        value: stats.animals,
        secondaryText: `${stats.users.toLocaleString()} users`,
      }))
      .sort((a, b) => b.value - a.value)
      .slice(0, 5)
  }, [])

  const insightCards = useMemo(() => {
    const resolutionRate =
      platformTotals.cases > 0
        ? Math.round((platformTotals.resolvedCases / platformTotals.cases) * 100)
        : 0
    const verifiedGoshalas = SAMPLE_GOSHALAS_DATA.filter(
      (g) => g.verificationStatus === 'Verified'
    ).length
    const verifiedPharmacies = SAMPLE_PHARMACIES_DATA.filter(
      (p) => p.verificationStatus === 'Verified'
    ).length
    const topState = topStatesBars[0]

    return [
      {
        id: 'insight-resolution',
        label: 'Case Resolution Rate',
        value: `${resolutionRate}%`,
        meta: `${platformTotals.resolvedCases.toLocaleString()} of ${platformTotals.cases.toLocaleString()} cases resolved`,
        badge: resolutionRate >= 80 ? 'On Track' : 'In Progress',
        badgeVariant: (resolutionRate >= 80 ? 'success' : 'info') as StatusBadgeVariant,
        route: '/health-cases',
      },
      {
        id: 'insight-goshalas',
        label: 'Registered Goshalas',
        value: platformTotals.goshalas.toLocaleString(),
        meta: `${verifiedGoshalas} of ${SAMPLE_GOSHALAS_DATA.length} verified partners`,
        badge: 'Goshalas',
        badgeVariant: 'info' as StatusBadgeVariant,
        route: '/goshalas',
      },
      {
        id: 'insight-pharmacies',
        label: 'Registered Pharmacies',
        value: platformTotals.pharmacies.toLocaleString(),
        meta: `${verifiedPharmacies} of ${SAMPLE_PHARMACIES_DATA.length} verified partners`,
        badge: 'Pharmacies',
        badgeVariant: 'success' as StatusBadgeVariant,
        route: '/pharmacies',
      },
      {
        id: 'insight-top-region',
        label: 'Top Active State',
        value: topState ? topState.label : '—',
        meta: topState
          ? `${topState.value.toLocaleString()} animals · ${topState.secondaryText}`
          : 'No regional records',
        badge: 'Regional',
        badgeVariant: 'neutral' as StatusBadgeVariant,
        route: '/animals',
      },
    ]
  }, [platformTotals, topStatesBars])

  const donutData = useMemo<{
    segments: DonutSegmentItem[]
    centerLabel: string
    targetRoute: string
  }>(() => {
    if (donutTab === 'species') {
      const palette = ['#1b4332', '#2e8b5e', '#d97706', '#4f46e5']
      return {
        centerLabel: 'Registered Animals',
        targetRoute: '/animals',
        segments: ANIMAL_SPECIES_OPTIONS.map((species, idx) => ({
          key: species,
          label: species,
          value: SAMPLE_ANIMALS_DATA.filter((a) => a.species === species).length,
          color: palette[idx % palette.length],
        })),
      }
    }

    if (donutTab === 'verifications') {
      const verifiedPartners =
        SAMPLE_VETERINARIANS_DATA.filter((v) => v.verificationStatus === 'Verified').length +
        SAMPLE_PHARMACIES_DATA.filter((p) => p.verificationStatus === 'Verified').length +
        SAMPLE_GOSHALAS_DATA.filter((g) => g.verificationStatus === 'Verified').length
      const pendingPartners =
        SAMPLE_VETERINARIANS_DATA.filter((v) => v.verificationStatus === 'Pending').length +
        SAMPLE_PHARMACIES_DATA.filter((p) => p.verificationStatus === 'Pending').length +
        SAMPLE_GOSHALAS_DATA.filter((g) => g.verificationStatus === 'Pending').length
      const rejectedPartners =
        SAMPLE_VETERINARIANS_DATA.filter((v) => v.verificationStatus === 'Rejected').length +
        SAMPLE_PHARMACIES_DATA.filter((p) => p.verificationStatus === 'Rejected').length +
        SAMPLE_GOSHALAS_DATA.filter((g) => g.verificationStatus === 'Rejected').length

      return {
        centerLabel: 'Partner Accounts',
        targetRoute: '/veterinarians',
        segments: [
          { key: 'Verified', label: 'Verified', value: verifiedPartners, color: '#1f8a4c' },
          { key: 'Pending', label: 'Pending Review', value: pendingPartners, color: '#d97706' },
          { key: 'Rejected', label: 'Rejected', value: rejectedPartners, color: '#dc2626' },
        ],
      }
    }

    const open = SAMPLE_HEALTH_CASES_DATA.filter((c) => c.status === 'Open').length
    const treating = SAMPLE_HEALTH_CASES_DATA.filter(
      (c) => c.status === 'Under Treatment'
    ).length
    const resolved = SAMPLE_HEALTH_CASES_DATA.filter(
      (c) => c.status === 'Resolved'
    ).length

    return {
      centerLabel: 'Health Cases',
      targetRoute: '/health-cases',
      segments: [
        { key: 'Open', label: 'Open', value: open, color: '#4f46e5' },
        {
          key: 'Under Treatment',
          label: 'Under Treatment',
          value: treating,
          color: '#d97706',
        },
        { key: 'Resolved', label: 'Resolved', value: resolved, color: '#1f8a4c' },
      ],
    }
  }, [donutTab])

  return (
    <div className="dashboard-page">
      <PageHeader
        title="Dashboard"
        description="Unified overview of platform growth, livestock health analytics, and partner verifications."
      />

      {/* Row 1: Key Platform Metric Cards */}
      <section className="metric-card-grid" aria-label="Platform Overview Metrics">
        <MetricCard
          title="Total Users"
          value={platformTotals.users.toLocaleString()}
          onClick={() => navigate('/farmers')}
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
          title="Total Animals"
          value={platformTotals.animals.toLocaleString()}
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
          title="Verified Veterinarians"
          value={platformTotals.vets.toLocaleString()}
          onClick={() => navigate('/veterinarians')}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M4.8 2.3A.3.3 0 1 0 5 2H4a2 2 0 0 0-2 2v5a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6V4a2 2 0 0 0-2-2h-1a.2.2 0 1 0 .3.3" />
              <path d="M8 15v1a6 6 0 0 0 6 6v0a6 6 0 0 0 6-6v-4" />
              <circle cx="20" cy="10" r="2" />
            </svg>
          }
        />
        <MetricCard
          title="Active Health Cases"
          value={openCasesCount}
          onClick={() => navigate('/health-cases')}
          icon={
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M22 12h-4l-3 9L9 3l-3 9H2" />
            </svg>
          }
        />
      </section>

      {/* Pending Verification Counts (Clickable to Verification Center Tabs) */}
      <section
        className="dash-card"
        aria-labelledby="dashboard-pending-verifications-heading"
      >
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
                <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z" />
                <path d="m9 12 2 2 4-4" />
              </svg>
            </span>
            <h2
              id="dashboard-pending-verifications-heading"
              className="dash-card-title"
            >
              Pending Verifications
            </h2>
            <StatusBadge
              label={`${totalPendingCount} Pending`}
              variant={totalPendingCount > 0 ? 'warning' : 'success'}
            />
          </div>

          <button
            type="button"
            className="dash-card-link-btn"
            onClick={() => navigate('/verification')}
          >
            <span>Open Verification Center →</span>
          </button>
        </div>

        <div className="verification-dash-grid">
          {pendingVerificationCards.map((item) => (
            <button
              key={item.id}
              type="button"
              className="verification-dash-card"
              onClick={() => navigate(item.route)}
              aria-label={`${item.label}: ${item.count} pending out of ${item.total} applications. Open Verification Center.`}
            >
              <div className="verification-dash-card__top">
                <span className="verification-dash-card__icon">
                  {item.icon}
                </span>
                <StatusBadge
                  label={`${item.count} Pending`}
                  variant={item.count > 0 ? 'warning' : 'success'}
                />
              </div>

              <div className="verification-dash-card__body">
                <span className="verification-dash-card__label">
                  {item.label}
                </span>
                <span className="verification-dash-card__count">
                  {item.count.toLocaleString()}
                </span>
                <span className="verification-dash-card__meta">
                  of {item.total} total applications
                </span>
              </div>

              <span className="verification-dash-card__cta">
                {item.cta} →
              </span>
            </button>
          ))}
        </div>
      </section>

      {/* Row 2: Analytical Bar Graphs & SVG Donut Breakdown */}
      <div className="dashboard-charts-grid">
        {/* Left: Tabbed Bar Graph Widget */}
        <section className="dash-card" aria-labelledby="dashboard-bar-charts-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <line x1="18" y1="20" x2="18" y2="10" />
                  <line x1="12" y1="20" x2="12" y2="4" />
                  <line x1="6" y1="20" x2="6" y2="14" />
                </svg>
              </span>
              <h2 id="dashboard-bar-charts-heading" className="dash-card-title">
                Platform Growth &amp; Case Analytics
              </h2>
            </div>

            <div className="dash-card-tabs" role="tablist" aria-label="Bar chart metrics">
              <button
                type="button"
                role="tab"
                aria-selected={barTab === 'monthly-growth'}
                className={`dash-card-tab-btn${barTab === 'monthly-growth' ? ' is-active' : ''}`}
                onClick={() => setBarTab('monthly-growth')}
              >
                Monthly Growth
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={barTab === 'case-resolution'}
                className={`dash-card-tab-btn${barTab === 'case-resolution' ? ' is-active' : ''}`}
                onClick={() => setBarTab('case-resolution')}
              >
                Cases Resolved
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={barTab === 'regional-states'}
                className={`dash-card-tab-btn${barTab === 'regional-states' ? ' is-active' : ''}`}
                onClick={() => setBarTab('regional-states')}
              >
                Top States
              </button>
            </div>
          </div>

          {barTab === 'monthly-growth' && (
            <VerticalColumnChart
              data={monthlyGrowthColumns}
              primaryLabel="Animals Registered"
              secondaryLabel="Users Joined"
              primaryColor="#1b4332"
              secondaryColor="#52b788"
              ariaLabel="Monthly registered animals and users vertical bar chart"
            />
          )}

          {barTab === 'case-resolution' && (
            <VerticalColumnChart
              data={monthlyResolutionColumns}
              primaryLabel="Logged Cases"
              secondaryLabel="Resolved"
              primaryColor="#2d6a4f"
              secondaryColor="#34a06c"
              ariaLabel="Monthly logged versus resolved health cases bar chart"
            />
          )}

          {barTab === 'regional-states' && (
            <HorizontalBarChart
              items={topStatesBars}
              ariaLabel="Top states by registered livestock"
              onSelectItem={() => navigate('/animals')}
            />
          )}
        </section>

        {/* Right: Interactive Donut Chart Breakdown */}
        <section className="dash-card" aria-labelledby="dashboard-donut-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon" aria-hidden="true">
                <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M21.21 15.89A10 10 0 1 1 8 2.83" />
                  <path d="M22 12A10 10 0 0 0 12 2v10z" />
                </svg>
              </span>
              <h2 id="dashboard-donut-heading" className="dash-card-title">
                Distribution Overview
              </h2>
            </div>

            <div className="dash-card-tabs" role="tablist" aria-label="Donut breakdown category">
              <button
                type="button"
                role="tab"
                aria-selected={donutTab === 'health-cases'}
                className={`dash-card-tab-btn${donutTab === 'health-cases' ? ' is-active' : ''}`}
                onClick={() => setDonutTab('health-cases')}
              >
                Cases
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={donutTab === 'species'}
                className={`dash-card-tab-btn${donutTab === 'species' ? ' is-active' : ''}`}
                onClick={() => setDonutTab('species')}
              >
                Animals
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={donutTab === 'verifications'}
                className={`dash-card-tab-btn${donutTab === 'verifications' ? ' is-active' : ''}`}
                onClick={() => setDonutTab('verifications')}
              >
                Partners
              </button>
            </div>
          </div>

          <AnimatedDonutChart
            segments={donutData.segments}
            centerLabel={donutData.centerLabel}
            ariaLabel={`${donutData.centerLabel} breakdown donut chart`}
            onSelectSegment={() => navigate(donutData.targetRoute)}
          />
        </section>
      </div>

      {/* Row 3: Simple Platform Insight Cards (Key Analytics Highlights) */}
      <section
        className="dash-insights-grid"
        aria-label="Key Platform Insights"
      >
        {insightCards.map((item) => (
          <button
            key={item.id}
            type="button"
            className="dash-insight-card"
            onClick={() => navigate(item.route)}
          >
            <div className="dash-insight-card__top">
              <span className="dash-insight-card__label">{item.label}</span>
              <StatusBadge label={item.badge} variant={item.badgeVariant} />
            </div>
            <span className="dash-insight-card__value">{item.value}</span>
            <span className="dash-insight-card__meta">{item.meta}</span>
          </button>
        ))}
      </section>

      {/* Row 4: Recent Platform Activity */}
      <section className="dash-card" aria-labelledby="dashboard-recent-activity-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon" aria-hidden="true">
              <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <circle cx="12" cy="12" r="10" />
                <polyline points="12 6 12 12 16 14" />
              </svg>
            </span>
            <h2 id="dashboard-recent-activity-heading" className="dash-card-title">
              Recent Activity
            </h2>
          </div>
        </div>

        <DataTable
          columns={ACTIVITY_COLUMNS}
          data={RECENT_ACTIVITY_ROWS}
          getRowKey={(row) => row.id}
          onRowClick={(row) => navigate(row.route)}
          ariaLabel="Recent platform activity"
        />
      </section>
    </div>
  )
}
