import { useMemo, useState } from 'react'
import type {
  FarmerInquiryRecord,
  MedicineRecord,
  MedicineUpdateRecord,
  SaleRecord,
} from '../types/pharmacy'
import { ArrowRightIcon, BarChartIcon } from './icons/PharmacyIcons'
import {
  formatInrPrice,
  getMedicineExpiryInfo,
  summarizeMedicineExpiry,
} from '../utils/medicineFormat'

interface DashboardAnalyticsProps {
  medicines: MedicineRecord[]
  inquiries: FarmerInquiryRecord[]
  updates: MedicineUpdateRecord[]
  sales?: SaleRecord[]
  onNavigateMedicines: () => void
  onNavigateRequests: () => void
  onNavigateSales?: () => void
}

type AnalyticsTab = 'categories' | 'expiry' | 'activity' | 'inquiries' | 'sales'

const GREEN_SHADES = ['#1b4332', '#2d6a4f', '#40916c', '#52b788', '#74c69d']

export function DashboardAnalytics({
  medicines,
  inquiries,
  updates,
  sales = [],
  onNavigateMedicines,
  onNavigateRequests,
  onNavigateSales,
}: DashboardAnalyticsProps) {
  const [activeTab, setActiveTab] = useState<AnalyticsTab>('categories')
  const [hoveredBar, setHoveredBar] = useState<string | null>(null)
  const [today] = useState(() => new Date())

  const activeMedicines = useMemo(
    () => medicines.filter((m) => !m.isArchived),
    [medicines],
  )

  // 1. Category counts derived directly from active catalogue
  const categoryStats = useMemo(() => {
    const counts = new Map<string, { total: number; inStock: number }>()
    activeMedicines.forEach((med) => {
      const cat = med.category?.trim() || 'Other'
      const prev = counts.get(cat) ?? { total: 0, inStock: 0 }
      counts.set(cat, {
        total: prev.total + 1,
        inStock: prev.inStock + (med.availabilityStatus === 'IN_STOCK' ? 1 : 0),
      })
    })
    return Array.from(counts.entries())
      .map(([name, info]) => ({ name, ...info }))
      .sort((a, b) => b.total - a.total)
      .slice(0, 5)
  }, [activeMedicines])

  const maxCategoryCount = Math.max(1, ...categoryStats.map((c) => c.total))

  // 2. Daily activity series derived from recent updates & inquiries timestamps
  const dailyActivity = useMemo(() => {
    const dayMap = new Map<string, { label: string; updates: number; inquiries: number; sortKey: number }>()

    function addEntry(rawDate: string | undefined, kind: 'updates' | 'inquiries') {
      if (!rawDate) return
      const label = rawDate.split(',')[0]?.trim() || rawDate
      const parsed = new Date(label).getTime()
      const existing = dayMap.get(label) ?? {
        label: label.replace(/\s+\d{4}$/, ''),
        updates: 0,
        inquiries: 0,
        sortKey: Number.isNaN(parsed) ? 0 : parsed,
      }
      existing[kind] += 1
      dayMap.set(label, existing)
    }

    updates.forEach((u) => addEntry(u.updatedOn, 'updates'))
    inquiries.forEach((i) => addEntry(i.receivedOn, 'inquiries'))

    return Array.from(dayMap.values())
      .sort((a, b) => a.sortKey - b.sortKey)
      .slice(-6)
  }, [updates, inquiries])

  const maxDailyTotal = Math.max(
    1,
    ...dailyActivity.map((d) => d.updates + d.inquiries),
  )

  // 3. Farmer Inquiry breakdown derived from inquiries
  const inquiryBreakdown = useMemo(() => {
    const total = Math.max(inquiries.length, 1)
    const pending = inquiries.filter((i) => i.status === 'PENDING').length
    const responded = inquiries.filter((i) => i.status === 'RESPONDED').length
    const resolved = inquiries.filter((i) => i.status === 'RESOLVED').length
    return {
      total: inquiries.length,
      items: [
        { key: 'PENDING', label: 'Pending Review', count: pending, pct: Math.round((pending / total) * 100), color: '#d97706' },
        { key: 'RESPONDED', label: 'Responded', count: responded, pct: Math.round((responded / total) * 100), color: '#2d6a4f' },
        { key: 'RESOLVED', label: 'Resolved', count: resolved, pct: Math.round((resolved / total) * 100), color: '#1b4332' },
      ],
    }
  }, [inquiries])

  // 4. Expiry & Availability summary
  const expirySummary = useMemo(
    () => summarizeMedicineExpiry(medicines, today),
    [medicines, today],
  )

  const expiryAlerts = useMemo(() => {
    return activeMedicines
      .map((med) => ({
        med,
        info: getMedicineExpiryInfo(med.expiryDate, today),
      }))
      .filter((item) => item.info.status === 'EXPIRED' || item.info.status === 'EXPIRING_SOON')
      .sort((a, b) => (a.info.daysLeft ?? 999) - (b.info.daysLeft ?? 999))
      .slice(0, 4)
  }, [activeMedicines, today])

  const salesSummary = useMemo(() => {
    let totalRevenue = 0
    let totalSavings = 0
    let rxRevenue = 0
    let rxCount = 0
    let reqRevenue = 0
    let reqCount = 0

    sales.forEach((sale) => {
      totalRevenue += sale.grandTotal
      totalSavings += sale.discountTotal
      if (sale.source === 'PRESCRIPTION') {
        rxRevenue += sale.grandTotal
        rxCount += 1
      } else {
        reqRevenue += sale.grandTotal
        reqCount += 1
      }
    })

    return {
      totalCount: sales.length,
      totalRevenue: Math.round(totalRevenue * 100) / 100,
      totalSavings: Math.round(totalSavings * 100) / 100,
      rxRevenue: Math.round(rxRevenue * 100) / 100,
      rxCount,
      reqRevenue: Math.round(reqRevenue * 100) / 100,
      reqCount,
    }
  }, [sales])

  return (
    <section className="dash-card" aria-labelledby="dashboard-analytics-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <BarChartIcon size={18} />
          </span>
          <h2 id="dashboard-analytics-heading" className="dash-card-title">
            Catalogue &amp; Activity Graphs
          </h2>
        </div>

        <div className="catalogue-tabs" role="tablist" aria-label="Dashboard chart views">
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'categories'}
            className={`catalogue-tab-btn ${activeTab === 'categories' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('categories')}
          >
            Categories
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'expiry'}
            className={`catalogue-tab-btn ${activeTab === 'expiry' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('expiry')}
          >
            <span>Expiry</span>
            {expirySummary.expiredCount + expirySummary.expiringSoonCount > 0 && (
              <span className="catalogue-tab-badge">
                {expirySummary.expiredCount + expirySummary.expiringSoonCount}
              </span>
            )}
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'activity'}
            className={`catalogue-tab-btn ${activeTab === 'activity' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('activity')}
          >
            Activity
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'inquiries'}
            className={`catalogue-tab-btn ${activeTab === 'inquiries' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('inquiries')}
          >
            Inquiries
          </button>
          <button
            type="button"
            role="tab"
            aria-selected={activeTab === 'sales'}
            className={`catalogue-tab-btn ${activeTab === 'sales' ? 'is-active' : ''}`}
            onClick={() => setActiveTab('sales')}
          >
            Sales
          </button>
        </div>
      </div>

      {/* Tab 1: Animated Horizontal Category Bars */}
      {activeTab === 'categories' && (
        <div className="analytics-body">
          {categoryStats.length === 0 ? (
            <div className="table-empty-state">No catalogue categories available yet.</div>
          ) : (
            <div className="analytics-bars-list">
              {categoryStats.map((cat, idx) => {
                const widthPct = Math.round((cat.total / maxCategoryCount) * 100)
                const isHovered = hoveredBar === cat.name
                return (
                  <button
                    key={cat.name}
                    type="button"
                    className={`analytics-bar-row ${isHovered ? 'is-hovered' : ''}`}
                    onMouseEnter={() => setHoveredBar(cat.name)}
                    onMouseLeave={() => setHoveredBar(null)}
                    onClick={onNavigateMedicines}
                  >
                    <div className="analytics-bar-head">
                      <span className="analytics-bar-label">{cat.name}</span>
                      <span className="analytics-bar-value">
                        <strong>{cat.total}</strong>{' '}
                        <span style={{ color: 'var(--pa-text-muted)', fontWeight: 500 }}>
                          ({cat.inStock} in stock)
                        </span>
                      </span>
                    </div>
                    <div className="analytics-bar-track">
                      <div
                        className="analytics-bar-fill"
                        style={{
                          width: `${widthPct}%`,
                          backgroundColor: GREEN_SHADES[idx % GREEN_SHADES.length],
                          animationDelay: `${idx * 70}ms`,
                        }}
                      />
                    </div>
                  </button>
                )
              })}
            </div>
          )}
        </div>
      )}

      {/* Tab 2: Animated Daily Updates & Inquiries Column + Trend Graph */}
      {activeTab === 'activity' && (
        <div className="analytics-body">
          {dailyActivity.length === 0 ? (
            <div className="table-empty-state">No recent daily activity recorded yet.</div>
          ) : (
            <div className="activity-chart-wrap">
              <div className="activity-columns">
                {dailyActivity.map((day, idx) => {
                  const total = day.updates + day.inquiries
                  const updatePct = Math.round((day.updates / maxDailyTotal) * 100)
                  const inquiryPct = Math.round((day.inquiries / maxDailyTotal) * 100)
                  return (
                    <div key={day.label} className="activity-col-item">
                      <span className="activity-col-total">{total}</span>
                      <div className="activity-col-bars">
                        <div
                          className="activity-col-bar is-updates"
                          style={{
                            height: `${Math.max(updatePct, day.updates > 0 ? 12 : 0)}%`,
                            animationDelay: `${idx * 75}ms`,
                          }}
                          title={`${day.updates} stock updates`}
                        />
                        <div
                          className="activity-col-bar is-inquiries"
                          style={{
                            height: `${Math.max(inquiryPct, day.inquiries > 0 ? 12 : 0)}%`,
                            animationDelay: `${idx * 75 + 40}ms`,
                          }}
                          title={`${day.inquiries} farmer inquiries`}
                        />
                      </div>
                      <span className="activity-col-label">{day.label}</span>
                    </div>
                  )
                })}
              </div>
              <div className="activity-chart-legend">
                <span>
                  <i style={{ backgroundColor: '#2e8b5e' }} /> Stock Updates
                </span>
                <span>
                  <i style={{ backgroundColor: '#52b788' }} /> Farmer Inquiries
                </span>
              </div>
            </div>
          )}
        </div>
      )}

      {/* Tab 3: Animated Farmer Inquiries Status Breakdown */}
      {activeTab === 'inquiries' && (
        <div className="analytics-body">
          <div className="analytics-bars-list">
            {inquiryBreakdown.items.map((item, idx) => (
              <button
                key={item.key}
                type="button"
                className="analytics-bar-row"
                onClick={onNavigateRequests}
              >
                <div className="analytics-bar-head">
                  <span className="analytics-bar-label">{item.label}</span>
                  <span className="analytics-bar-value">
                    <strong>{item.count}</strong>{' '}
                    <span style={{ color: 'var(--pa-text-muted)', fontWeight: 500 }}>({item.pct}%)</span>
                  </span>
                </div>
                <div className="analytics-bar-track">
                  <div
                    className="analytics-bar-fill"
                    style={{
                      width: `${item.count > 0 ? Math.max(item.pct, 8) : 0}%`,
                      backgroundColor: item.color,
                      animationDelay: `${idx * 80}ms`,
                    }}
                  />
                </div>
              </button>
            ))}
          </div>

          <div style={{ display: 'flex', justifyContent: 'flex-end', marginTop: '6px' }}>
            <button type="button" className="dash-card-link" onClick={onNavigateRequests}>
              <span>Open Farmer Requests ({inquiryBreakdown.total})</span>
              <ArrowRightIcon size={14} />
            </button>
          </div>
        </div>
      )}

      {/* Tab 4: Medicine Expiry & Available Summary */}
      {activeTab === 'expiry' && (
        <div className="analytics-body">
          <div className="analytics-bars-list">
            {[
              {
                key: 'AVAILABLE',
                label: 'Available & Valid',
                count: expirySummary.availableValidCount,
                color: '#1f8a4c',
              },
              {
                key: 'SOON',
                label: 'Expiring Soon (≤ 30 days)',
                count: expirySummary.expiringSoonCount,
                color: '#d97706',
              },
              {
                key: 'EXPIRED',
                label: 'Expired Medicines',
                count: expirySummary.expiredCount,
                color: '#dc2626',
              },
            ].map((item, idx) => {
              const denom = Math.max(expirySummary.totalActive, 1)
              const pct = Math.round((item.count / denom) * 100)
              return (
                <button
                  key={item.key}
                  type="button"
                  className="analytics-bar-row"
                  onClick={onNavigateMedicines}
                >
                  <div className="analytics-bar-head">
                    <span className="analytics-bar-label">{item.label}</span>
                    <span className="analytics-bar-value">
                      <strong>{item.count}</strong>{' '}
                      <span style={{ color: 'var(--pa-text-muted)', fontWeight: 500 }}>({pct}%)</span>
                    </span>
                  </div>
                  <div className="analytics-bar-track">
                    <div
                      className="analytics-bar-fill"
                      style={{
                        width: `${item.count > 0 ? Math.max(pct, 8) : 0}%`,
                        backgroundColor: item.color,
                        animationDelay: `${idx * 75}ms`,
                      }}
                    />
                  </div>
                </button>
              )
            })}
          </div>

          {expiryAlerts.length > 0 && (
            <div className="analytics-expiry-alerts">
              {expiryAlerts.map(({ med, info }) => (
                <div key={med.id} className="analytics-expiry-row">
                  <span className="analytics-expiry-name">{med.medicineName}</span>
                  <span
                    className={`expiry-status-pill ${
                      info.status === 'EXPIRED' ? 'is-expired' : 'is-soon'
                    }`}
                  >
                    {info.shortLabel} ({info.formattedDate})
                  </span>
                </div>
              ))}
            </div>
          )}

          <div style={{ display: 'flex', justifyContent: 'flex-end', marginTop: '6px' }}>
            <button type="button" className="dash-card-link" onClick={onNavigateMedicines}>
              <span>Manage Expiry in Medicines</span>
              <ArrowRightIcon size={14} />
            </button>
          </div>
        </div>
      )}

      {/* Tab 5: Sales Revenue Mix */}
      {activeTab === 'sales' && (
        <div className="analytics-body">
          {salesSummary.totalCount === 0 ? (
            <div className="table-empty-state">No completed sales recorded yet.</div>
          ) : (
            <div className="analytics-bars-list">
              {[
                {
                  key: 'PRESCRIPTION',
                  label: `Vet Prescriptions (${salesSummary.rxCount})`,
                  revenue: salesSummary.rxRevenue,
                  color: '#1b4332',
                },
                {
                  key: 'FARMER_REQUEST',
                  label: `Farmer Requests (${salesSummary.reqCount})`,
                  revenue: salesSummary.reqRevenue,
                  color: '#2e8b5e',
                },
              ].map((item, idx) => {
                const denom = Math.max(salesSummary.totalRevenue, 1)
                const pct = Math.round((item.revenue / denom) * 100)
                return (
                  <button
                    key={item.key}
                    type="button"
                    className="analytics-bar-row"
                    onClick={onNavigateSales}
                  >
                    <div className="analytics-bar-head">
                      <span className="analytics-bar-label">{item.label}</span>
                      <span className="analytics-bar-value">
                        <strong>{formatInrPrice(item.revenue) ?? '₹0'}</strong>{' '}
                        <span style={{ color: 'var(--pa-text-muted)', fontWeight: 500 }}>({pct}%)</span>
                      </span>
                    </div>
                    <div className="analytics-bar-track">
                      <div
                        className="analytics-bar-fill"
                        style={{
                          width: `${item.revenue > 0 ? Math.max(pct, 8) : 0}%`,
                          backgroundColor: item.color,
                          animationDelay: `${idx * 75}ms`,
                        }}
                      />
                    </div>
                  </button>
                )
              })}
            </div>
          )}

          {onNavigateSales && (
            <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginTop: '6px', gap: '10px', flexWrap: 'wrap' }}>
              <span style={{ fontSize: '0.79rem', fontWeight: 600, color: 'var(--pa-text-secondary)' }}>
                Discounts Passed to Farmers: <strong>{formatInrPrice(salesSummary.totalSavings) ?? '₹0'}</strong>
              </span>
              <button type="button" className="dash-card-link" onClick={onNavigateSales}>
                <span>Open Sales History ({salesSummary.totalCount})</span>
                <ArrowRightIcon size={14} />
              </button>
            </div>
          )}
        </div>
      )}
    </section>
  )
}
