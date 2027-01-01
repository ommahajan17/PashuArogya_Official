import { useMemo, useState, type KeyboardEvent } from 'react'
import type {
  MedicineRecord,
  SalePaymentMethod,
  SaleRecord,
  SaleSource,
} from '../types/pharmacy'
import { formatInrPrice } from '../utils/medicineFormat'
import { MedicineArtwork } from './MedicineArtwork'
import { SaleDetailsPage } from './SaleDetailsPage'
import { StatCard } from './StatCard'
import { ThemedSelect } from './ThemedSelect'
import {
  BarChartIcon,
  CheckCircleIcon,
  PackageCheckIcon,
  ReceiptIcon,
  RefreshIcon,
  RupeeIcon,
  SearchIcon,
  TagIcon,
  TrendingUpIcon,
} from './icons/PharmacyIcons'

interface SalesViewProps {
  sales: SaleRecord[]
  medicines: MedicineRecord[]
}

type SourceFilter = 'ALL' | SaleSource | 'DISCOUNTED'
type PaymentFilter = 'ALL' | SalePaymentMethod
type SortOption = 'newest' | 'amount_desc' | 'amount_asc'

const SOURCE_LABELS: Record<SaleSource, string> = {
  PRESCRIPTION: 'Vet Prescription',
  FARMER_REQUEST: 'Farmer Request',
  COUNTER: 'Counter Sale',
}

export function SalesView({ sales, medicines }: SalesViewProps) {
  const [selectedSaleId, setSelectedSaleId] = useState<string | null>(null)
  const [searchQuery, setSearchQuery] = useState('')
  const [sourceFilter, setSourceFilter] = useState<SourceFilter>('ALL')
  const [paymentFilter, setPaymentFilter] = useState<PaymentFilter>('ALL')
  const [sortBy, setSortBy] = useState<SortOption>('newest')

  const selectedSale = useMemo(
    () => (selectedSaleId ? sales.find((s) => s.saleId === selectedSaleId) ?? null : null),
    [sales, selectedSaleId],
  )

  const medicineByName = useMemo(() => {
    const map = new Map<string, MedicineRecord>()
    medicines.forEach((m) => {
      map.set(m.medicineName.trim().toLowerCase(), m)
    })
    return map
  }, [medicines])

  const summary = useMemo(() => {
    let totalRevenue = 0
    let totalDiscount = 0
    let totalUnits = 0
    let rxCount = 0
    let rxRevenue = 0
    let reqCount = 0
    let reqRevenue = 0
    let discountedSalesCount = 0

    const medMap = new Map<
      string,
      { medicineName: string; form?: string; units: number; revenue: number; hasDiscount: boolean }
    >()

    sales.forEach((sale) => {
      totalRevenue += sale.grandTotal
      totalDiscount += sale.discountTotal
      if (sale.discountTotal > 0) discountedSalesCount += 1

      if (sale.source === 'PRESCRIPTION') {
        rxCount += 1
        rxRevenue += sale.grandTotal
      } else {
        reqCount += 1
        reqRevenue += sale.grandTotal
      }

      sale.items.forEach((item) => {
        totalUnits += item.quantity
        const key = item.medicineName.trim().toLowerCase()
        const existing = medMap.get(key) ?? {
          medicineName: item.medicineName,
          form: item.form,
          units: 0,
          revenue: 0,
          hasDiscount: false,
        }
        existing.units += item.quantity
        existing.revenue += item.lineFinalTotal
        if (item.discountPercent > 0) existing.hasDiscount = true
        medMap.set(key, existing)
      })
    })

    const topMedicines = Array.from(medMap.values())
      .sort((a, b) => b.revenue - a.revenue)
      .slice(0, 5)

    const maxMedRevenue = Math.max(1, ...topMedicines.map((m) => m.revenue))

    return {
      totalCount: sales.length,
      totalRevenue: Math.round(totalRevenue * 100) / 100,
      totalDiscount: Math.round(totalDiscount * 100) / 100,
      totalUnits,
      rxCount,
      rxRevenue: Math.round(rxRevenue * 100) / 100,
      reqCount,
      reqRevenue: Math.round(reqRevenue * 100) / 100,
      discountedSalesCount,
      topMedicines,
      maxMedRevenue,
    }
  }, [sales])

  const filteredSales = useMemo(() => {
    const q = searchQuery.trim().toLowerCase()
    const list = sales.filter((sale) => {
      const matchQuery =
        !q ||
        sale.saleId.toLowerCase().includes(q) ||
        sale.farmerName.toLowerCase().includes(q) ||
        (sale.sourceReferenceId?.toLowerCase().includes(q) ?? false) ||
        sale.items.some((item) => item.medicineName.toLowerCase().includes(q))

      const matchSource =
        sourceFilter === 'ALL'
          ? true
          : sourceFilter === 'DISCOUNTED'
            ? sale.discountTotal > 0
            : sale.source === sourceFilter

      const matchPayment =
        paymentFilter === 'ALL' || sale.paymentMethod === paymentFilter

      return matchQuery && matchSource && matchPayment
    })

    list.sort((a, b) => {
      if (sortBy === 'amount_desc') return b.grandTotal - a.grandTotal
      if (sortBy === 'amount_asc') return a.grandTotal - b.grandTotal
      return new Date(b.soldAtIso).getTime() - new Date(a.soldAtIso).getTime()
    })

    return list
  }, [sales, searchQuery, sourceFilter, paymentFilter, sortBy])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    sourceFilter !== 'ALL' ||
    paymentFilter !== 'ALL' ||
    sortBy !== 'newest'

  function handleResetFilters() {
    setSearchQuery('')
    setSourceFilter('ALL')
    setPaymentFilter('ALL')
    setSortBy('newest')
  }

  function handleCardKeyDown(e: KeyboardEvent<HTMLElement>, saleId: string) {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      setSelectedSaleId(saleId)
      window.scrollTo({ top: 0, behavior: 'smooth' })
    }
  }

  if (selectedSale) {
    return (
      <SaleDetailsPage
        sale={selectedSale}
        medicines={medicines}
        onBack={() => setSelectedSaleId(null)}
      />
    )
  }

  const rxSharePct =
    summary.totalRevenue > 0
      ? Math.round((summary.rxRevenue / summary.totalRevenue) * 100)
      : 0
  const reqSharePct = summary.totalRevenue > 0 ? Math.max(0, 100 - rxSharePct) : 0

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* 1. Four Clean KPI Summary Cards */}
      <section className="kpi-grid" aria-label="Sales & Revenue Summary">
        <StatCard
          title="Total Revenue"
          value={formatInrPrice(summary.totalRevenue) ?? '₹0'}
          tone="total"
          icon={<RupeeIcon size={23} />}
        />
        <StatCard
          title="Completed Sales"
          value={summary.totalCount}
          tone="instock"
          icon={<ReceiptIcon size={23} />}
        />
        <StatCard
          title="Discounts Given"
          value={formatInrPrice(summary.totalDiscount) ?? '₹0'}
          tone="inquiry"
          icon={<TagIcon size={23} />}
        />
        <StatCard
          title="Units Sold"
          value={summary.totalUnits}
          tone="lowstock"
          icon={<PackageCheckIcon size={23} />}
        />
      </section>

      {/* 2. Revenue Analytics Row */}
      <div className="sales-analytics-grid">
        {/* Source Breakdown Card */}
        <section className="dash-card" aria-labelledby="sales-source-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon">
                <TrendingUpIcon size={18} />
              </span>
              <h2 id="sales-source-heading" className="dash-card-title">
                Revenue by Source
              </h2>
            </div>
          </div>

          <div className="sales-source-mix">
            <div className="analytics-bar-row">
              <div className="analytics-bar-head">
                <span className="analytics-bar-label">Vet Prescriptions</span>
                <span className="analytics-bar-value">
                  {formatInrPrice(summary.rxRevenue) ?? '₹0'} ({summary.rxCount} orders • {rxSharePct}%)
                </span>
              </div>
              <div className="analytics-bar-track">
                <div
                  className="analytics-bar-fill"
                  style={{ width: `${rxSharePct}%`, backgroundColor: '#1b4332' }}
                />
              </div>
            </div>

            <div className="analytics-bar-row">
              <div className="analytics-bar-head">
                <span className="analytics-bar-label">Farmer Requests</span>
                <span className="analytics-bar-value">
                  {formatInrPrice(summary.reqRevenue) ?? '₹0'} ({summary.reqCount} orders • {reqSharePct}%)
                </span>
              </div>
              <div className="analytics-bar-track">
                <div
                  className="analytics-bar-fill"
                  style={{ width: `${reqSharePct}%`, backgroundColor: '#2d6a4f' }}
                />
              </div>
            </div>
          </div>
        </section>

        {/* Top Selling Medicines Card */}
        <section className="dash-card" aria-labelledby="sales-top-meds-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon">
                <BarChartIcon size={18} />
              </span>
              <h2 id="sales-top-meds-heading" className="dash-card-title">
                Top Selling Medicines
              </h2>
            </div>
          </div>

          {summary.topMedicines.length === 0 ? (
            <div className="table-empty-state">
              <div className="table-empty-title">No medicine sales recorded yet</div>
            </div>
          ) : (
            <div className="analytics-bars-list">
              {summary.topMedicines.map((item) => {
                const pct = Math.max(8, Math.round((item.revenue / summary.maxMedRevenue) * 100))
                return (
                  <div key={item.medicineName} className="analytics-bar-row">
                    <div className="analytics-bar-head">
                      <span className="analytics-bar-label" style={{ display: 'inline-flex', alignItems: 'center', gap: '8px' }}>
                        <span>{item.medicineName}</span>
                        {item.hasDiscount && (
                          <span className="medicine-card-discount-pill is-inline">Offer</span>
                        )}
                      </span>
                      <span className="analytics-bar-value">
                        {formatInrPrice(item.revenue) ?? '₹0'} ({item.units} sold)
                      </span>
                    </div>
                    <div className="analytics-bar-track">
                      <div
                        className="analytics-bar-fill"
                        style={{ width: `${pct}%`, backgroundColor: '#2e8b5e' }}
                      />
                    </div>
                  </div>
                )
              })}
            </div>
          )}
        </section>
      </div>

      {/* 3. Search & Filter Toolbar */}
      <section className="medicines-toolbar-card" aria-label="Sales Search and Filters">
        <div className="medicines-toolbar-row">
          <div className="medicines-filters-group">
            <div style={{ position: 'relative', flex: '1 1 240px', maxWidth: '380px' }}>
              <span
                style={{
                  position: 'absolute',
                  left: '12px',
                  top: '50%',
                  transform: 'translateY(-50%)',
                  color: 'var(--pa-text-muted)',
                  pointerEvents: 'none',
                  display: 'inline-flex',
                }}
              >
                <SearchIcon size={16} />
              </span>
              <input
                type="search"
                className="form-input"
                style={{ width: '100%', paddingLeft: '36px' }}
                placeholder="Search sale ID, farmer name, or medicine..."
                aria-label="Search sales"
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
              />
            </div>

            <div className="medicines-filter-control" style={{ minWidth: '155px' }}>
              <ThemedSelect
                ariaLabel="Filter by payment method"
                value={paymentFilter}
                options={[
                  { value: 'ALL', label: 'All Payments' },
                  { value: 'UPI', label: 'UPI' },
                  { value: 'CASH', label: 'Cash' },
                  { value: 'CARD', label: 'Card' },
                ]}
                onChange={(val) => setPaymentFilter(val as PaymentFilter)}
              />
            </div>

            <div className="medicines-filter-control" style={{ minWidth: '165px' }}>
              <ThemedSelect
                ariaLabel="Sort sales"
                value={sortBy}
                options={[
                  { value: 'newest', label: 'Newest First' },
                  { value: 'amount_desc', label: 'Highest Amount' },
                  { value: 'amount_asc', label: 'Lowest Amount' },
                ]}
                onChange={(val) => setSortBy(val as SortOption)}
              />
            </div>

            {hasActiveFilters && (
              <button
                type="button"
                className="btn-secondary"
                onClick={handleResetFilters}
                style={{ padding: '8px 12px', fontSize: '0.8rem' }}
              >
                <RefreshIcon size={13} />
                <span>Reset</span>
              </button>
            )}
          </div>
        </div>

        {/* Source & Offer Quick Pills */}
        <div className="expiry-filter-strip" role="group" aria-label="Filter sales by source">
          {(
            [
              { key: 'ALL' as const, label: 'All Sales', count: summary.totalCount, tone: 'neutral' },
              {
                key: 'PRESCRIPTION' as const,
                label: 'Vet Prescriptions',
                count: summary.rxCount,
                tone: 'valid',
              },
              {
                key: 'FARMER_REQUEST' as const,
                label: 'Farmer Requests',
                count: summary.reqCount,
                tone: 'neutral',
              },
              {
                key: 'DISCOUNTED' as const,
                label: 'With Discount',
                count: summary.discountedSalesCount,
                tone: 'discount',
              },
            ] satisfies Array<{ key: SourceFilter; label: string; count: number; tone: string }>
          ).map((pill) => (
            <button
              key={pill.key}
              type="button"
              className={`expiry-filter-pill tone-${pill.tone} ${
                sourceFilter === pill.key ? 'is-active' : ''
              }`}
              onClick={() => setSourceFilter(pill.key)}
              aria-pressed={sourceFilter === pill.key}
            >
              <span>{pill.label}</span>
              <span className="expiry-filter-count">{pill.count}</span>
            </button>
          ))}
        </div>
      </section>

      {/* 4. Sales History Cards Grid */}
      <section className="dash-card" aria-labelledby="sales-history-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <ReceiptIcon size={18} />
            </span>
            <h2 id="sales-history-heading" className="dash-card-title">
              Sales History ({filteredSales.length})
            </h2>
          </div>
        </div>

        {filteredSales.length === 0 ? (
          <div className="table-empty-state">
            <div className="table-empty-title">
              {sales.length === 0
                ? 'No completed sales yet'
                : 'No sales match your filters'}
            </div>
            <div style={{ marginTop: '4px' }}>
              {sales.length === 0
                ? 'Completed Farmer Requests and Dispensed Vet Prescriptions will automatically appear here.'
                : 'Try adjusting your search query or clearing active filters.'}
            </div>
          </div>
        ) : (
          <div className="sales-cards-grid">
            {filteredSales.map((sale) => {
              const firstItem = sale.items[0]
              const matchedFirstMed =
                firstItem &&
                ((firstItem.medicineId && medicines.find((m) => m.id === firstItem.medicineId)) ||
                  medicineByName.get(firstItem.medicineName.trim().toLowerCase()))
              const extraCount = Math.max(0, sale.items.length - 1)
              const grandLabel = formatInrPrice(sale.grandTotal) ?? '₹0'
              const mrpLabel = formatInrPrice(sale.subtotalMrp) ?? '₹0'
              const savingsLabel = formatInrPrice(sale.discountTotal)

              return (
                <article
                  key={sale.saleId}
                  className="sale-card"
                  role="button"
                  tabIndex={0}
                  onClick={() => {
                    setSelectedSaleId(sale.saleId)
                    window.scrollTo({ top: 0, behavior: 'smooth' })
                  }}
                  onKeyDown={(e) => handleCardKeyDown(e, sale.saleId)}
                  aria-label={`View bill details for sale ${sale.saleId}`}
                >
                  <div className="sale-card-top">
                    <div className="sale-card-top-badges">
                      <span
                        className={`sale-source-pill ${
                          sale.source === 'PRESCRIPTION'
                            ? 'is-prescription'
                            : sale.source === 'FARMER_REQUEST'
                              ? 'is-inquiry'
                              : 'is-counter'
                        }`}
                      >
                        {SOURCE_LABELS[sale.source]}
                      </span>
                      <span className="sale-card-id">#{sale.saleId}</span>
                    </div>
                    <span
                      className={`sale-payment-pill ${
                        sale.paymentStatus === 'PAID' ? 'is-paid' : 'is-pending'
                      }`}
                    >
                      <CheckCircleIcon size={12} />
                      <span>{sale.paymentMethod}</span>
                    </span>
                  </div>

                  <div className="sale-card-customer">
                    <h3 className="sale-card-farmer">{sale.farmerName}</h3>
                    <div className="sale-card-date">
                      <span>{sale.soldAt}</span>
                      {sale.sourceReferenceId && (
                        <span>• {sale.sourceReferenceId}</span>
                      )}
                    </div>
                  </div>

                  {firstItem && (
                    <div className="sale-card-item-box">
                      <div className="dash-table-thumb" style={{ width: '38px', height: '38px' }}>
                        <MedicineArtwork
                          form={firstItem.form || matchedFirstMed?.form || ''}
                          medicineName={firstItem.medicineName}
                          imageUrl={matchedFirstMed?.imageUrl}
                          size={36}
                        />
                      </div>
                      <div className="sale-card-item-meta">
                        <div className="sale-card-item-name">
                          {firstItem.medicineName}
                        </div>
                        <div className="sale-card-item-sub">
                          {firstItem.quantity} {firstItem.unitLabel || 'Units'}
                          {extraCount > 0 ? ` + ${extraCount} more` : ''}
                        </div>
                      </div>
                      {sale.discountTotal > 0 && savingsLabel && (
                        <span className="medicine-card-discount-pill is-inline">
                          Save {savingsLabel}
                        </span>
                      )}
                    </div>
                  )}

                  <div className="sale-card-footer">
                    <div className="sale-card-price-group">
                      <span className="medicine-card-price-val">{grandLabel}</span>
                      {sale.discountTotal > 0 && (
                        <span className="medicine-card-mrp-strike">{mrpLabel}</span>
                      )}
                    </div>
                    <span className="sale-card-units-meta">
                      {sale.items.reduce((acc, it) => acc + it.quantity, 0)} items
                    </span>
                  </div>
                </article>
              )
            })}
          </div>
        )}
      </section>
    </div>
  )
}
