import { useMemo, useState, type KeyboardEvent } from 'react'
import type {
  AvailabilityStatus,
  DataConnectionStatus,
  MedicineRecord,
  MedicineUpdateRecord,
  VerificationStatus,
} from '../types/pharmacy'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  ClockIcon,
  CloseIcon,
  EyeIcon,
  FileTextIcon,
  FilterIcon,
  InventoryBoxIcon,
  LayoutGridIcon,
  LeafWatermarkIcon,
  ListIcon,
  PackageCheckIcon,
  PackageXIcon,
  RefreshIcon,
  SearchIcon,
  TagIcon,
} from './icons/PharmacyIcons'
import { MedicineArtwork } from './MedicineArtwork'
import { MedicineFullDetailView } from './MedicineFullDetailView'
import {
  getMedicineExpiryInfo,
  getMedicinePricing,
  summarizeMedicineExpiry,
  type MedicineExpiryStatus,
} from '../utils/medicineFormat'
import { StatCard } from './StatCard'
import { AvailabilityChip } from './StatusChip'
import { ThemedSelect } from './ThemedSelect'

interface InventoryViewProps {
  medicines: MedicineRecord[]
  recentUpdates?: MedicineUpdateRecord[]
  verificationStatus: VerificationStatus
  connectionStatus: DataConnectionStatus
  onUpdateAvailability?: (
    medicineId: string,
    newStatus: AvailabilityStatus,
    reason?: string,
  ) => void
}

type SortOption =
  | 'recently_updated'
  | 'name_asc'
  | 'name_desc'
  | 'category_asc'
  | 'status_priority'

type ExpiryFilterOption = 'ALL' | 'AVAILABLE_VALID' | 'EXPIRING_SOON' | 'EXPIRED'

const STOCK_STATUS_OPTIONS: Array<{
  value: AvailabilityStatus
  label: string
  description: string
  color: string
}> = [
  {
    value: 'IN_STOCK',
    label: 'In Stock',
    description: 'Available for dispensing immediately',
    color: '#15803d',
  },
  {
    value: 'LOW_STOCK',
    label: 'Low Stock',
    description: 'Running low; replenishment needed soon',
    color: '#b45309',
  },
  {
    value: 'OUT_OF_STOCK',
    label: 'Out of Stock',
    description: 'Temporarily depleted / unavailable',
    color: '#b91c1c',
  },
  {
    value: 'UNKNOWN',
    label: 'Unknown',
    description: 'Pending physical verification',
    color: '#475569',
  },
]

const QUICK_REASONS = [
  'Restocked from distributor',
  'Running low after daily demand',
  'Batch depleted',
  'Awaiting supplier delivery',
]

function getReadableStatus(status: AvailabilityStatus): string {
  switch (status) {
    case 'IN_STOCK':
      return 'In Stock'
    case 'LOW_STOCK':
      return 'Low Stock'
    case 'OUT_OF_STOCK':
      return 'Out of Stock'
    default:
      return 'Unknown'
  }
}

export function InventoryView({
  medicines,
  recentUpdates = [],
  verificationStatus,
  onUpdateAvailability,
}: InventoryViewProps) {
  // Exclude archived medicines: archived medicines cannot receive inventory updates
  const activeMedicines = useMemo(() => medicines.filter((m) => !m.isArchived), [medicines])

  // Layout, Filters & Sorting state
  const [viewMode, setViewMode] = useState<'cards' | 'table'>('cards')
  const [searchQuery, setSearchQuery] = useState('')
  const [categoryFilter, setCategoryFilter] = useState<string>('ALL')
  const [statusFilter, setStatusFilter] = useState<'ALL' | 'ATTENTION' | AvailabilityStatus>('ALL')
  const [expiryFilter, setExpiryFilter] = useState<ExpiryFilterOption>('ALL')
  const [sortBy, setSortBy] = useState<SortOption>('recently_updated')
  const [today] = useState(() => new Date())

  // Modals & Full-Page Detail state
  const [viewingMedicineId, setViewingMedicineId] = useState<string | null>(null)
  const [updatingMedicine, setUpdatingMedicine] = useState<MedicineRecord | null>(null)
  const [selectedStatus, setSelectedStatus] = useState<AvailabilityStatus>('IN_STOCK')
  const [updateReason, setUpdateReason] = useState<string>('')
  const [feedbackToast, setFeedbackToast] = useState<{ message: string; type: 'success' | 'info' } | null>(null)

  const viewingMedicine = useMemo(
    () => (viewingMedicineId ? activeMedicines.find((m) => m.id === viewingMedicineId) ?? null : null),
    [activeMedicines, viewingMedicineId],
  )

  // 1. Dynamic Overview Counts
  const stats = useMemo(() => {
    const total = activeMedicines.length
    const inStock = activeMedicines.filter((m) => m.availabilityStatus === 'IN_STOCK').length
    const lowStock = activeMedicines.filter((m) => m.availabilityStatus === 'LOW_STOCK').length
    const outOfStock = activeMedicines.filter((m) => m.availabilityStatus === 'OUT_OF_STOCK').length
    return { total, inStock, lowStock, outOfStock }
  }, [activeMedicines])

  const expiryStats = useMemo(
    () => summarizeMedicineExpiry(activeMedicines, today),
    [activeMedicines, today],
  )

  // Dynamic categories
  const availableCategories = useMemo(() => {
    const set = new Set<string>()
    activeMedicines.forEach((m) => {
      if (m.category?.trim()) set.add(m.category.trim())
    })
    return Array.from(set).sort()
  }, [activeMedicines])

  // 2. Filter & Sort
  const filteredMedicines = useMemo(() => {
    const trimmedQuery = searchQuery.trim().toLowerCase()

    const result = activeMedicines.filter((med) => {
      const matchSearch =
        !trimmedQuery ||
        med.medicineName.toLowerCase().includes(trimmedQuery) ||
        med.genericName.toLowerCase().includes(trimmedQuery) ||
        med.category.toLowerCase().includes(trimmedQuery)

      const matchCategory =
        categoryFilter === 'ALL' || med.category.toLowerCase() === categoryFilter.toLowerCase()

      let matchStatus = true
      if (statusFilter === 'ATTENTION') {
        matchStatus = med.availabilityStatus === 'LOW_STOCK' || med.availabilityStatus === 'OUT_OF_STOCK'
      } else if (statusFilter !== 'ALL') {
        matchStatus = med.availabilityStatus === statusFilter
      }

      let matchExpiry = true
      if (expiryFilter !== 'ALL') {
        const expInfo = getMedicineExpiryInfo(med.expiryDate, today)
        if (expiryFilter === 'EXPIRED') {
          matchExpiry = expInfo.status === 'EXPIRED'
        } else if (expiryFilter === 'EXPIRING_SOON') {
          matchExpiry = expInfo.status === 'EXPIRING_SOON'
        } else if (expiryFilter === 'AVAILABLE_VALID') {
          matchExpiry =
            expInfo.status !== 'EXPIRED' &&
            (med.availabilityStatus === 'IN_STOCK' || med.availabilityStatus === 'LOW_STOCK')
        }
      }

      return matchSearch && matchCategory && matchStatus && matchExpiry
    })

    result.sort((a, b) => {
      switch (sortBy) {
        case 'name_asc':
          return a.medicineName.localeCompare(b.medicineName)
        case 'name_desc':
          return b.medicineName.localeCompare(a.medicineName)
        case 'category_asc':
          return a.category.localeCompare(b.category)
        case 'status_priority': {
          const priorityMap: Record<AvailabilityStatus, number> = {
            OUT_OF_STOCK: 1,
            LOW_STOCK: 2,
            UNKNOWN: 3,
            IN_STOCK: 4,
          }
          return (priorityMap[a.availabilityStatus] || 5) - (priorityMap[b.availabilityStatus] || 5)
        }
        case 'recently_updated':
        default:
          return b.id.localeCompare(a.id)
      }
    })

    return result
  }, [activeMedicines, searchQuery, categoryFilter, statusFilter, expiryFilter, sortBy, today])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    categoryFilter !== 'ALL' ||
    statusFilter !== 'ALL' ||
    expiryFilter !== 'ALL' ||
    sortBy !== 'recently_updated'

  function handleClearFilters() {
    setSearchQuery('')
    setCategoryFilter('ALL')
    setStatusFilter('ALL')
    setExpiryFilter('ALL')
    setSortBy('recently_updated')
  }

  // Quick 1-click stock status update on card
  function handleQuickStatusUpdate(med: MedicineRecord, nextStatus: AvailabilityStatus) {
    if (med.isArchived || med.availabilityStatus === nextStatus) return
    onUpdateAvailability?.(med.id, nextStatus, 'Quick stock update')
    setFeedbackToast({
      message: `Availability for "${med.medicineName}" updated to ${getReadableStatus(nextStatus)}.`,
      type: 'success',
    })
  }

  function handleOpenDetails(medicineId: string) {
    setViewingMedicineId(medicineId)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function handleCardKeyDown(e: KeyboardEvent<HTMLElement>, medicineId: string) {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      handleOpenDetails(medicineId)
    }
  }

  // Open Update Stock Modal
  function handleOpenUpdateStock(med: MedicineRecord) {
    if (med.isArchived) return
    setUpdatingMedicine(med)
    setSelectedStatus(med.availabilityStatus)
    setUpdateReason('')
  }

  // Submit Stock Update
  function handleSaveStockUpdate() {
    if (!updatingMedicine) return

    onUpdateAvailability?.(updatingMedicine.id, selectedStatus, updateReason.trim() || undefined)
    setFeedbackToast({
      message: `Availability for "${updatingMedicine.medicineName}" updated to ${getReadableStatus(selectedStatus)}.`,
      type: 'success',
    })

    setUpdatingMedicine(null)
    setUpdateReason('')
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Toast Feedback */}
      {feedbackToast && (
        <div className="toast-feedback" role="status">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CheckCircleIcon size={18} />
            <span>{feedbackToast.message}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedbackToast(null)}
            aria-label="Dismiss feedback"
            style={{ color: 'inherit', padding: '2px 6px', borderRadius: '4px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      {/* Verification Warning if gated */}
      {verificationStatus !== 'VERIFIED' && (
        <div className="connection-banner is-warning" role="status">
          <div className="connection-banner-left">
            <AlertTriangleIcon size={17} />
            <span>
              Inventory updates are gated until your pharmacy verification is approved by an administrator.
            </span>
          </div>
        </div>
      )}

      {viewingMedicine ? (
        <MedicineFullDetailView
          medicine={viewingMedicine}
          sectionLabel="Inventory"
          backLabel="Back to Inventory"
          onBack={() => {
            setViewingMedicineId(null)
            window.scrollTo({ top: 0, behavior: 'smooth' })
          }}
          actions={
            <button
              type="button"
              className="btn-primary"
              onClick={() => handleOpenUpdateStock(viewingMedicine)}
            >
              <RefreshIcon size={15} />
              <span>Update Stock</span>
            </button>
          }
        />
      ) : (
        <>
          {/* 1. Four Summary Cards */}
          <section className="kpi-grid" aria-label="Inventory Stock Summary">
        <StatCard
          title="Total Items"
          value={stats.total}
          description="Active catalogue inventory items"
          tone="total"
          icon={<InventoryBoxIcon size={28} />}
          watermark={<LeafWatermarkIcon size={64} />}
        />
        <StatCard
          title="In Stock"
          value={stats.inStock}
          description="Available"
          tone="instock"
          icon={<PackageCheckIcon size={28} />}
          watermark={<CheckCircleIcon size={60} />}
        />
        <StatCard
          title="Low Stock"
          value={stats.lowStock}
          description="Needs restock"
          tone="lowstock"
          icon={<AlertTriangleIcon size={28} />}
          watermark={<AlertTriangleIcon size={60} />}
        />
        <StatCard
          title="Out of Stock"
          value={stats.outOfStock}
          description="Depleted"
          tone="outstock"
          icon={<PackageXIcon size={28} />}
          watermark={<AlertTriangleIcon size={60} />}
        />
      </section>

      {/* 2. Interactive Stock Alert Banner for Low / Out of Stock items */}
      {(stats.lowStock > 0 || stats.outOfStock > 0) && (
        <div className="stock-alert-banner" role="alert">
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <span style={{ display: 'inline-flex', flexShrink: 0 }}>
              <AlertTriangleIcon size={18} />
            </span>
            <span>
              <strong>Stock Attention:</strong> {stats.lowStock} Low Stock, {stats.outOfStock} Out of Stock.
            </span>
          </div>
          <button
            type="button"
            className="btn-secondary"
            onClick={() =>
              setStatusFilter((prev) => (prev === 'ATTENTION' ? 'ALL' : 'ATTENTION'))
            }
            style={{
              padding: '6px 14px',
              fontSize: '0.82rem',
              backgroundColor: statusFilter === 'ATTENTION' ? '#fef3c7' : '#ffffff',
              borderColor: '#f59e0b',
              color: '#92400e',
              whiteSpace: 'nowrap',
            }}
          >
            {statusFilter === 'ATTENTION'
              ? 'Show All Items'
              : `Show Attention (${stats.lowStock + stats.outOfStock})`}
          </button>
        </div>
      )}

      {/* 3. Search and Filter Toolbar */}
      <section className="medicines-toolbar-card" aria-label="Inventory Search and Filter Controls">
        <div className="medicines-toolbar-row">
          <div className="medicines-filters-group">
            {/* Search Input */}
            <div style={{ position: 'relative', flex: '1 1 240px', maxWidth: '360px' }}>
              <span
                style={{
                  position: 'absolute',
                  left: '12px',
                  top: '50%',
                  transform: 'translateY(-50%)',
                  color: 'var(--pa-text-muted)',
                  pointerEvents: 'none',
                  display: 'flex',
                }}
              >
                <SearchIcon size={16} />
              </span>
              <input
                type="text"
                autoComplete="off"
                className="form-input"
                placeholder="Search inventory by medicine or generic..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                style={{ width: '100%', paddingLeft: '36px', height: '38px', fontSize: '0.86rem' }}
                aria-label="Search inventory by medicine or generic name"
              />
              {searchQuery && (
                <button
                  type="button"
                  onClick={() => setSearchQuery('')}
                  aria-label="Clear search text"
                  style={{
                    position: 'absolute',
                    right: '8px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    color: 'var(--pa-text-muted)',
                    padding: '4px',
                    display: 'flex',
                  }}
                >
                  <CloseIcon size={14} />
                </button>
              )}
            </div>

            {/* Category Filter */}
            <div style={{ minWidth: '170px' }}>
              <ThemedSelect
                ariaLabel="Filter inventory by category"
                height={38}
                value={categoryFilter}
                onChange={setCategoryFilter}
                leadingIcon={<TagIcon size={14} />}
                options={[
                  { value: 'ALL', label: 'All Categories', icon: <FilterIcon size={14} /> },
                  ...availableCategories.map((cat) => ({
                    value: cat,
                    label: cat,
                    icon: <TagIcon size={14} />,
                  })),
                ]}
              />
            </div>

            {/* Availability Filter */}
            <div style={{ minWidth: '185px' }}>
              <ThemedSelect<'ALL' | 'ATTENTION' | AvailabilityStatus>
                ariaLabel="Filter inventory by stock status"
                height={38}
                value={statusFilter}
                onChange={setStatusFilter}
                options={[
                  { value: 'ALL', label: 'All Statuses', icon: <PackageCheckIcon size={14} /> },
                  { value: 'ATTENTION', label: 'Attention Items (Low + Out)', dotColor: '#d97706' },
                  { value: 'IN_STOCK', label: 'In Stock', dotColor: '#15803d' },
                  { value: 'LOW_STOCK', label: 'Low Stock', dotColor: '#b45309' },
                  { value: 'OUT_OF_STOCK', label: 'Out of Stock', dotColor: '#b91c1c' },
                  { value: 'UNKNOWN', label: 'Unknown', dotColor: '#64748b' },
                ]}
              />
            </div>

            {/* Sort Dropdown */}
            <div style={{ minWidth: '175px' }}>
              <ThemedSelect<SortOption>
                ariaLabel="Sort inventory items"
                height={38}
                value={sortBy}
                onChange={setSortBy}
                options={[
                  { value: 'recently_updated', label: 'Recently Updated' },
                  { value: 'name_asc', label: 'Name (A → Z)' },
                  { value: 'name_desc', label: 'Name (Z → A)' },
                  { value: 'category_asc', label: 'Category (A → Z)' },
                  { value: 'status_priority', label: 'Priority (Out/Low first)' },
                ]}
              />
            </div>

            {/* Clear Filters */}
            {hasActiveFilters && (
              <button
                type="button"
                className="btn-secondary"
                onClick={handleClearFilters}
                style={{ height: '38px', padding: '0 12px', fontSize: '0.82rem' }}
                title="Clear all filters"
              >
                <CloseIcon size={14} />
                <span>Clear Filters</span>
              </button>
            )}
          </div>
        </div>

        {/* Expiry Overview Filter Pills */}
        <div className="expiry-filter-strip" role="group" aria-label="Filter inventory by expiry and availability">
          {(
            [
              {
                key: 'ALL' as const,
                label: 'All Items',
                count: expiryStats.totalActive,
                tone: 'neutral',
              },
              {
                key: 'AVAILABLE_VALID' as const,
                label: 'Available & Valid',
                count: expiryStats.availableValidCount,
                tone: 'valid',
              },
              {
                key: 'EXPIRING_SOON' as const,
                label: 'Expiring Soon',
                count: expiryStats.expiringSoonCount,
                tone: 'soon',
              },
              {
                key: 'EXPIRED' as const,
                label: 'Expired',
                count: expiryStats.expiredCount,
                tone: 'expired',
              },
            ] satisfies Array<{ key: ExpiryFilterOption; label: string; count: number; tone: string }>
          ).map((pill) => (
            <button
              key={pill.key}
              type="button"
              className={`expiry-filter-pill tone-${pill.tone} ${
                expiryFilter === pill.key ? 'is-active' : ''
              }`}
              onClick={() => setExpiryFilter(pill.key)}
              aria-pressed={expiryFilter === pill.key}
            >
              <span>{pill.label}</span>
              <span className="expiry-filter-count">{pill.count}</span>
            </button>
          ))}
        </div>

        {/* Results Counter Sub-bar */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            fontSize: '0.8rem',
            color: 'var(--pa-text-secondary)',
            paddingTop: '6px',
            borderTop: '1px solid var(--pa-border-subtle)',
          }}
        >
          <span>
            Showing <strong>{filteredMedicines.length}</strong> of{' '}
            <strong>{activeMedicines.length}</strong> active inventory items
          </span>
          {hasActiveFilters && (
            <span style={{ color: 'var(--pa-secondary-ink)', fontWeight: 600 }}>Filtered view active</span>
          )}
        </div>
      </section>

      {/* 4. Stock Availability Showcase (Cards & Table) */}
      <section className="dash-card" aria-labelledby="inventory-table-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <InventoryBoxIcon size={18} />
            </span>
            <h2 id="inventory-table-heading" className="dash-card-title">
              Stock Availability
            </h2>
          </div>

          <div className="catalogue-tabs" role="group" aria-label="Inventory layout">
            <button
              type="button"
              className={`catalogue-tab-btn ${viewMode === 'cards' ? 'is-active' : ''}`}
              onClick={() => setViewMode('cards')}
              aria-pressed={viewMode === 'cards'}
              title="Card Grid View"
            >
              <LayoutGridIcon size={14} />
              <span>Cards</span>
            </button>
            <button
              type="button"
              className={`catalogue-tab-btn ${viewMode === 'table' ? 'is-active' : ''}`}
              onClick={() => setViewMode('table')}
              aria-pressed={viewMode === 'table'}
              title="Table List View"
            >
              <ListIcon size={14} />
              <span>Table</span>
            </button>
          </div>
        </div>

        {filteredMedicines.length === 0 ? (
          <div className="table-empty-state">
            <div className="table-empty-title">
              {activeMedicines.length === 0
                ? 'No active items in inventory'
                : 'No inventory items match your filter criteria'}
            </div>
            <div style={{ marginTop: '4px' }}>
              {activeMedicines.length === 0
                ? 'Your active inventory catalogue is empty. Add medicines in the Medicines page to manage their stock.'
                : 'Try adjusting your search terms, changing the category, or clearing active filters.'}
            </div>
            {hasActiveFilters && (
              <div style={{ marginTop: '14px' }}>
                <button type="button" className="btn-secondary" onClick={handleClearFilters}>
                  <FilterIcon size={14} />
                  <span>Clear All Filters</span>
                </button>
              </div>
            )}
          </div>
        ) : viewMode === 'cards' ? (
          <div className="medicines-card-grid">
            {filteredMedicines.map((med) => {
              const expInfo = getMedicineExpiryInfo(med.expiryDate, today)
              const pricing = getMedicinePricing(med.price, med.discountPercent)
              const expiryToneClass: Record<MedicineExpiryStatus, string> = {
                EXPIRED: 'is-expired',
                EXPIRING_SOON: 'is-soon',
                VALID: 'is-valid',
                UNKNOWN: '',
              }
              return (
              <article
                key={med.id}
                className="medicine-card medicine-card--interactive"
                role="button"
                tabIndex={0}
                onClick={() => handleOpenDetails(med.id)}
                onKeyDown={(e) => handleCardKeyDown(e, med.id)}
                aria-label={`View and update stock details for ${med.medicineName}`}
              >
                <div className="medicine-card-media" style={{ width: '100%' }}>
                  <div className="medicine-card-media-top">
                    <span className="medicine-card-form-pill">{med.form}</span>
                    <AvailabilityChip status={med.availabilityStatus} />
                  </div>
                  <MedicineArtwork
                    form={med.form}
                    medicineName={med.medicineName}
                    imageUrl={med.imageUrl}
                    fill
                  />
                </div>

                <div className="medicine-card-body">
                  <h3 className="medicine-card-title">{med.medicineName}</h3>
                  <p className="medicine-card-generic" title={med.genericName}>
                    {med.genericName}
                  </p>
                  <div className="medicine-card-specs">
                    <span className="medicine-card-spec-pill">{med.category}</span>
                    {med.strength ? (
                      <span className="medicine-card-strength-pill">{med.strength}</span>
                    ) : null}
                    {expInfo.status !== 'UNKNOWN' && (
                      <span className={`expiry-status-pill ${expiryToneClass[expInfo.status]}`}>
                        {expInfo.status === 'VALID'
                          ? `Exp: ${expInfo.formattedDate}`
                          : expInfo.shortLabel}
                      </span>
                    )}
                    {pricing.hasDiscount && (
                      <span className="medicine-card-discount-pill is-inline">
                        {pricing.discountPercent}% OFF
                      </span>
                    )}
                  </div>
                </div>

                {/* Quick 1-click stock status toggle */}
                <div
                  className="inventory-quick-bar"
                  role="group"
                  aria-label={`Quick status for ${med.medicineName}`}
                  onClick={(e) => e.stopPropagation()}
                  onKeyDown={(e) => e.stopPropagation()}
                >
                  <button
                    type="button"
                    className={`inventory-quick-btn is-in ${
                      med.availabilityStatus === 'IN_STOCK' ? 'is-active' : ''
                    }`}
                    onClick={() => handleQuickStatusUpdate(med, 'IN_STOCK')}
                    aria-pressed={med.availabilityStatus === 'IN_STOCK'}
                  >
                    <span className="inventory-quick-dot" style={{ backgroundColor: '#1f8a4c' }} />
                    <span>In Stock</span>
                  </button>
                  <button
                    type="button"
                    className={`inventory-quick-btn is-low ${
                      med.availabilityStatus === 'LOW_STOCK' ? 'is-active' : ''
                    }`}
                    onClick={() => handleQuickStatusUpdate(med, 'LOW_STOCK')}
                    aria-pressed={med.availabilityStatus === 'LOW_STOCK'}
                  >
                    <span className="inventory-quick-dot" style={{ backgroundColor: '#d97706' }} />
                    <span>Low</span>
                  </button>
                  <button
                    type="button"
                    className={`inventory-quick-btn is-out ${
                      med.availabilityStatus === 'OUT_OF_STOCK' ? 'is-active' : ''
                    }`}
                    onClick={() => handleQuickStatusUpdate(med, 'OUT_OF_STOCK')}
                    aria-pressed={med.availabilityStatus === 'OUT_OF_STOCK'}
                  >
                    <span className="inventory-quick-dot" style={{ backgroundColor: '#dc2626' }} />
                    <span>Out</span>
                  </button>
                </div>
              </article>
              )
            })}
          </div>
        ) : (
          <div className="table-scroll">
            <table className="pharmacy-table">
              <thead>
                <tr>
                  <th>Medicine Name</th>
                  <th>Category</th>
                  <th>Form</th>
                  <th>Strength</th>
                  <th>Expiry</th>
                  <th>Availability Status</th>
                  <th>Last Updated</th>
                  <th style={{ textAlign: 'right' }}>Actions</th>
                </tr>
              </thead>
              <tbody>
                {filteredMedicines.map((med) => {
                  const expInfo = getMedicineExpiryInfo(med.expiryDate, today)
                  return (
                  <tr key={med.id}>
                    <td>
                      <div>
                        <button
                          type="button"
                          onClick={() => setViewingMedicineId(med.id)}
                          style={{
                            fontWeight: 700,
                            color: 'var(--pa-text-main)',
                            textAlign: 'left',
                            cursor: 'pointer',
                            display: 'block',
                          }}
                          title="Click to view details"
                        >
                          {med.medicineName}
                        </button>
                        <span style={{ fontSize: '0.78rem', color: 'var(--pa-text-muted)' }}>
                          {med.genericName}
                        </span>
                      </div>
                    </td>
                    <td>
                      <span
                        style={{
                          display: 'inline-block',
                          padding: '3px 8px',
                          borderRadius: '6px',
                          backgroundColor: 'var(--pa-surface-tint)',
                          color: 'var(--pa-secondary-ink)',
                          fontSize: '0.78rem',
                          fontWeight: 600,
                        }}
                      >
                        {med.category}
                      </span>
                    </td>
                    <td>{med.form}</td>
                    <td>{med.strength || '—'}</td>
                    <td style={{ whiteSpace: 'nowrap' }}>
                      {expInfo.status === 'UNKNOWN' ? (
                        <span style={{ color: 'var(--pa-text-muted)', fontSize: '0.8rem' }}>—</span>
                      ) : (
                        <span
                          className={`expiry-status-pill ${
                            expInfo.status === 'EXPIRED'
                              ? 'is-expired'
                              : expInfo.status === 'EXPIRING_SOON'
                              ? 'is-soon'
                              : 'is-valid'
                          }`}
                        >
                          {expInfo.status === 'VALID' ? expInfo.formattedDate : expInfo.shortLabel}
                        </span>
                      )}
                    </td>
                    <td>
                      <AvailabilityChip status={med.availabilityStatus} />
                    </td>
                    <td style={{ color: 'var(--pa-text-secondary)', whiteSpace: 'nowrap' }}>{med.lastUpdated}</td>
                    <td style={{ textAlign: 'right' }}>
                      <div style={{ display: 'inline-flex', gap: '6px' }}>
                        <button
                          type="button"
                          className="btn-action btn-action-view"
                          onClick={() => setViewingMedicineId(med.id)}
                          aria-label={`View details for ${med.medicineName}`}
                          title="View Details"
                        >
                          <EyeIcon size={14} />
                          <span>View</span>
                        </button>
                        <button
                          type="button"
                          className="btn-action btn-action-edit"
                          onClick={() => handleOpenUpdateStock(med)}
                          aria-label={`Update stock for ${med.medicineName}`}
                          title="Update Availability Status"
                        >
                          <RefreshIcon size={14} />
                          <span>Update</span>
                        </button>
                      </div>
                    </td>
                  </tr>
                  )
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>
        </>
      )}

      {/* 5. Update Stock Modal */}
      {updatingMedicine && (
        <div
          className="modal-overlay"
          role="dialog"
          aria-modal="true"
          aria-labelledby="update-stock-modal-title"
        >
          <div className="modal-card med-detail-modal">
            <button
              type="button"
              className="modal-close-corner"
              onClick={() => setUpdatingMedicine(null)}
              aria-label="Close modal"
            >
              <CloseIcon size={18} />
            </button>

            <div className="modal-title-row" style={{ paddingRight: '36px', marginBottom: '14px' }}>
              <span className="modal-title-badge" aria-hidden="true">
                <RefreshIcon size={19} />
              </span>
              <h2
                id="update-stock-modal-title"
                style={{ fontSize: '1.2rem', fontWeight: 800, color: 'var(--pa-forest-ink)', margin: 0 }}
              >
                Update Stock Availability
              </h2>
            </div>

            {/* Selected Medicine Context Card */}
            <div
              style={{
                backgroundColor: 'var(--pa-surface-tint)',
                border: '1px solid var(--pa-border)',
                borderRadius: '12px',
                padding: '12px 14px',
                marginBottom: '16px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '12px',
              }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px', minWidth: 0 }}>
                <div
                  style={{
                    width: '52px',
                    height: '52px',
                    borderRadius: '10px',
                    backgroundColor: '#eef3ef',
                    border: '1px solid var(--pa-border)',
                    display: 'flex',
                    alignItems: 'center',
                    justifyContent: 'center',
                    overflow: 'hidden',
                    flexShrink: 0,
                  }}
                >
                  <MedicineArtwork
                    form={updatingMedicine.form}
                    medicineName={updatingMedicine.medicineName}
                    imageUrl={updatingMedicine.imageUrl}
                    size={46}
                  />
                </div>
                <div style={{ minWidth: 0 }}>
                  <div style={{ fontWeight: 800, color: 'var(--pa-text-main)', fontSize: '0.98rem' }}>
                    {updatingMedicine.medicineName}
                  </div>
                  <div style={{ fontSize: '0.8rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
                    {updatingMedicine.form}
                    {updatingMedicine.strength ? ` • ${updatingMedicine.strength}` : ''}
                  </div>
                </div>
              </div>
              <div style={{ flexShrink: 0 }}>
                <AvailabilityChip status={updatingMedicine.availabilityStatus} />
              </div>
            </div>

            {/* New Availability Status Selector */}
            <div style={{ marginBottom: '16px' }}>
              <span
                style={{
                  display: 'block',
                  fontSize: '0.84rem',
                  fontWeight: 700,
                  color: 'var(--pa-text-main)',
                  marginBottom: '8px',
                }}
              >
                Select Availability Status
              </span>
              <div className="stock-status-grid" role="radiogroup" aria-label="Availability status">
                {STOCK_STATUS_OPTIONS.map((opt) => {
                  const isSelected = selectedStatus === opt.value
                  return (
                    <button
                      key={opt.value}
                      type="button"
                      className={`stock-status-option ${isSelected ? 'is-selected' : ''}`}
                      onClick={() => setSelectedStatus(opt.value)}
                      role="radio"
                      aria-checked={isSelected}
                    >
                      <div className="stock-status-radio-dot" />
                      <div>
                        <div style={{ fontWeight: 700, fontSize: '0.88rem', color: opt.color }}>
                          {opt.label}
                        </div>
                        <div style={{ fontSize: '0.74rem', color: 'var(--pa-text-secondary)', marginTop: '2px', lineHeight: 1.35 }}>
                          {opt.description}
                        </div>
                      </div>
                    </button>
                  )
                })}
              </div>
            </div>

            {/* Optional Reason / Notes */}
            <div style={{ marginBottom: '16px' }}>
              <label
                htmlFor="inventory-reason-input"
                className="form-label form-label-row"
                style={{ marginBottom: '6px' }}
              >
                <span className="form-label-icon">
                  <FileTextIcon size={14} />
                </span>
                <span>Update Note</span>
              </label>
              <input
                id="inventory-reason-input"
                name="inventory-reason-entry"
                type="text"
                autoComplete="off"
                className="form-input"
                placeholder="Enter reason (optional)"
                value={updateReason}
                onChange={(e) => setUpdateReason(e.target.value)}
                style={{ width: '100%', height: '38px', fontSize: '0.86rem', marginBottom: '8px' }}
              />

              {/* Quick Reason Suggestions */}
              <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px' }}>
                {QUICK_REASONS.map((reason) => (
                  <button
                    key={reason}
                    type="button"
                    className="inventory-reason-chip"
                    onClick={() => setUpdateReason(reason)}
                  >
                    + {reason}
                  </button>
                ))}
              </div>
            </div>

            {/* Action Buttons */}
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'flex-end',
                gap: '10px',
                borderTop: '1px solid #e2ebe4',
                paddingTop: '14px',
              }}
            >
              <button
                type="button"
                className="btn-secondary"
                onClick={() => setUpdatingMedicine(null)}
              >
                Cancel
              </button>
              <button
                type="button"
                className="btn-primary"
                onClick={handleSaveStockUpdate}
              >
                Save Changes
              </button>
            </div>
          </div>
        </div>
      )}

      {/* 6. Recent Stock Status Changes (History) */}
      {!viewingMedicine && recentUpdates.length > 0 && (
        <section className="dash-card" aria-labelledby="inventory-history-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon">
                <ClockIcon size={18} />
              </span>
              <h2 id="inventory-history-heading" className="dash-card-title">
                Recent Stock Status Changes
              </h2>
            </div>
            <span style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)' }}>
              Showing {Math.min(recentUpdates.length, 5)} most recent updates
            </span>
          </div>

          <div className="table-scroll">
            <table className="pharmacy-table">
              <thead>
                <tr>
                  <th>Medicine Name</th>
                  <th>Previous Status</th>
                  <th>Current Status</th>
                  <th>Updated On</th>
                </tr>
              </thead>
              <tbody>
                {recentUpdates.slice(0, 5).map((upd) => (
                  <tr key={upd.id}>
                    <td style={{ fontWeight: 700, color: 'var(--pa-text-main)' }}>{upd.medicineName}</td>
                    <td>
                      {upd.previousStatus ? (
                        <AvailabilityChip status={upd.previousStatus} />
                      ) : (
                        <span style={{ color: 'var(--pa-text-muted)', fontSize: '0.8rem' }}>—</span>
                      )}
                    </td>
                    <td>
                      <AvailabilityChip status={upd.currentStatus} />
                    </td>
                    <td style={{ color: 'var(--pa-text-secondary)', fontSize: '0.85rem' }}>{upd.updatedOn}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      )}
    </div>
  )
}
