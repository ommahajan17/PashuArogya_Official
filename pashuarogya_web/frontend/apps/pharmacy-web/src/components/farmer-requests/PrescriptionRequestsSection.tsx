import { useMemo, useState, type KeyboardEvent } from 'react'
import type {
  DispensingHistoryRecord,
  MedicineRecord,
  PrescriptionRequestRecord,
} from '../../types/pharmacy'
import { getAnimalEmoji } from '../../utils/medicineFormat'
import {
  isRxRespondedStatus,
  resolvePrescriptionStockSummary,
} from '../../utils/prescriptionAvailability'
import {
  CalendarClockIcon,
  CheckCircleIcon,
  ClipboardRxIcon,
  ClockIcon,
  CloseIcon,
  FileTextIcon,
  MapPinIcon,
  RefreshIcon,
  SearchIcon,
  SendIcon,
  StethoscopeIcon,
  UserIcon,
} from '../icons/PharmacyIcons'
import { StatCard } from '../StatCard'
import { PrescriptionStatusBadge } from './PrescriptionStatusBadge'

interface PrescriptionRequestsSectionProps {
  prescriptions: PrescriptionRequestRecord[]
  dispensingHistory?: DispensingHistoryRecord[]
  medicines: MedicineRecord[]
  onViewDetails: (prescriptionId: string) => void
  showHistorySection?: boolean
}

type SimpleRxFilter = 'ALL' | 'PENDING' | 'RESPONDED' | 'RESOLVED'

const STATUS_PILLS: Array<{
  value: SimpleRxFilter
  label: string
  dotColor?: string
}> = [
  { value: 'ALL', label: 'All Prescriptions' },
  { value: 'PENDING', label: 'Pending', dotColor: '#b45309' },
  { value: 'RESPONDED', label: 'Responded', dotColor: '#2563eb' },
  { value: 'RESOLVED', label: 'Resolved', dotColor: '#15803d' },
]

function mapRxFilterBucket(rx: PrescriptionRequestRecord): Exclude<SimpleRxFilter, 'ALL'> {
  if (rx.status === 'PENDING_REVIEW') return 'PENDING'
  if (rx.status === 'DISPENSED') return 'RESOLVED'
  return 'RESPONDED'
}

export function PrescriptionRequestsSection({
  prescriptions,
  medicines,
  onViewDetails,
}: PrescriptionRequestsSectionProps) {
  const [searchQuery, setSearchQuery] = useState('')
  const [statusFilter, setStatusFilter] = useState<SimpleRxFilter>('ALL')

  const counts = useMemo(() => {
    const ALL = prescriptions.length
    const PENDING = prescriptions.filter((p) => mapRxFilterBucket(p) === 'PENDING').length
    const RESPONDED = prescriptions.filter((p) => mapRxFilterBucket(p) === 'RESPONDED').length
    const RESOLVED = prescriptions.filter((p) => mapRxFilterBucket(p) === 'RESOLVED').length
    return { ALL, PENDING, RESPONDED, RESOLVED }
  }, [prescriptions])

  const filteredPrescriptions = useMemo(() => {
    const query = searchQuery.trim().toLowerCase()
    return prescriptions.filter((rx) => {
      const bucket = mapRxFilterBucket(rx)
      const matchesStatus = statusFilter === 'ALL' || bucket === statusFilter
      const matchesSearch =
        !query ||
        rx.prescriptionId.toLowerCase().includes(query) ||
        rx.farmerName.toLowerCase().includes(query) ||
        rx.farmerLocation.toLowerCase().includes(query) ||
        rx.veterinarian.name.toLowerCase().includes(query) ||
        rx.animalDetails.species.toLowerCase().includes(query) ||
        (rx.animalDetails.breed?.toLowerCase().includes(query) ?? false) ||
        rx.prescribedMedicines.some((m) => m.medicineName.toLowerCase().includes(query))
      return matchesStatus && matchesSearch
    })
  }, [prescriptions, searchQuery, statusFilter])

  const hasActiveFilters = searchQuery.trim().length > 0 || statusFilter !== 'ALL'

  function handleCardKeyDown(e: KeyboardEvent<HTMLElement>, rxId: string) {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      onViewDetails(rxId)
    }
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Clean Overview Cards matching Farmer Requests */}
      <section className="kpi-grid" aria-label="Vet Prescriptions Summary">
        <StatCard
          title="Total Prescriptions"
          value={counts.ALL}
          tone="total"
          icon={<ClipboardRxIcon size={28} />}
        />
        <StatCard
          title="Pending"
          value={counts.PENDING}
          tone="lowstock"
          icon={<ClockIcon size={28} />}
        />
        <StatCard
          title="Responded"
          value={counts.RESPONDED}
          tone="inquiry"
          icon={<SendIcon size={26} />}
        />
        <StatCard
          title="Resolved"
          value={counts.RESOLVED}
          tone="instock"
          icon={<CheckCircleIcon size={28} />}
        />
      </section>

      {/* Outside 1-Click Status Pills & Search Toolbar */}
      <section className="medicines-toolbar-card" aria-label="Vet Prescriptions Filters">
        <div
          className="inquiry-status-filter-strip"
          role="tablist"
          aria-label="Filter prescriptions by status"
        >
          {STATUS_PILLS.map((pill) => {
            const isActive = statusFilter === pill.value
            const count = counts[pill.value]
            return (
              <button
                key={pill.value}
                type="button"
                role="tab"
                aria-selected={isActive}
                className={`inquiry-status-tab ${isActive ? 'is-active' : ''}`}
                onClick={() => setStatusFilter(pill.value)}
              >
                {pill.dotColor && (
                  <span
                    aria-hidden="true"
                    style={{
                      width: '8px',
                      height: '8px',
                      borderRadius: '999px',
                      backgroundColor: pill.dotColor,
                      flexShrink: 0,
                    }}
                  />
                )}
                <span>{pill.label}</span>
                <span className="catalogue-tab-badge">{count}</span>
              </button>
            )
          })}
        </div>

        <div className="medicines-toolbar-row">
          <div className="medicines-filters-group">
            <div style={{ position: 'relative', flex: '1 1 260px', maxWidth: '420px' }}>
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
                placeholder="Search Rx ID, farmer, vet doctor, animal, or medicine..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                style={{
                  width: '100%',
                  paddingLeft: '36px',
                  paddingRight: searchQuery ? '32px' : '12px',
                  height: '38px',
                  fontSize: '0.86rem',
                }}
                aria-label="Search veterinary prescriptions"
              />
              {searchQuery && (
                <button
                  type="button"
                  onClick={() => setSearchQuery('')}
                  aria-label="Clear prescription search"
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

            {hasActiveFilters && (
              <button
                type="button"
                className="btn-secondary"
                onClick={() => {
                  setSearchQuery('')
                  setStatusFilter('ALL')
                }}
                style={{ height: '38px', padding: '0 12px', fontSize: '0.82rem' }}
              >
                <RefreshIcon size={13} />
                <span>Clear Filters</span>
              </button>
            )}
          </div>
        </div>

        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            flexWrap: 'wrap',
            gap: '8px',
            fontSize: '0.82rem',
            fontWeight: 500,
            color: 'var(--pa-text-secondary)',
            paddingTop: '8px',
            borderTop: '1px solid #edf3ee',
          }}
        >
          <span>
            Showing <strong>{filteredPrescriptions.length}</strong> of{' '}
            <strong>{prescriptions.length}</strong>{' '}
            {prescriptions.length === 1 ? 'prescription' : 'prescriptions'} • Click any card to view
            details &amp; reply with medicine availability
          </span>
        </div>
      </section>

      {/* Clickable Colorful Light-Theme Prescription Cards */}
      <section className="dash-card" aria-labelledby="prescription-requests-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <ClipboardRxIcon size={18} />
            </span>
            <h2 id="prescription-requests-heading" className="dash-card-title">
              Veterinary Prescriptions
            </h2>
          </div>
        </div>

        {filteredPrescriptions.length === 0 ? (
          <div className="table-empty-state">
            <div className="table-empty-title">No prescriptions match your filter</div>
            <div style={{ marginTop: '4px' }}>
              Try clearing your search query or choosing a different status tab.
            </div>
          </div>
        ) : (
          <div className="inquiry-cards-grid">
            {filteredPrescriptions.map((rx) => {
              const stockSummary = resolvePrescriptionStockSummary(rx, medicines)
              const bucket = mapRxFilterBucket(rx)
              const statusToneClass =
                bucket === 'RESOLVED'
                  ? 'is-resolved'
                  : bucket === 'RESPONDED'
                    ? 'is-responded'
                    : 'is-pending'

              return (
                <article
                  key={rx.prescriptionId}
                  className={`inquiry-card inquiry-card--interactive ${statusToneClass}`}
                  role="button"
                  tabIndex={0}
                  onClick={() => onViewDetails(rx.prescriptionId)}
                  onKeyDown={(e) => handleCardKeyDown(e, rx.prescriptionId)}
                  aria-label={`Open availability details for prescription #${rx.prescriptionId}`}
                >
                  <div className="inquiry-card-top">
                    <div style={{ display: 'inline-flex', alignItems: 'center', gap: '7px' }}>
                      <span className="inquiry-card-id">#{rx.prescriptionId}</span>
                      <span className="rx-doc-type-pill">
                        <FileTextIcon size={11} />
                        <span>{rx.attachment.kind === 'pdf' ? 'PDF' : 'Image'}</span>
                      </span>
                    </div>

                    <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px' }}>
                      {rx.autoSyncWithStock && isRxRespondedStatus(rx.status) && (
                        <span className="inquiry-autosync-badge" title="Auto-updates when store stock changes">
                          Auto-Sync
                        </span>
                      )}
                      <PrescriptionStatusBadge status={rx.status} />
                    </div>
                  </div>

                  {/* Soft Mint Vet, Patient & Live Prescribed Stock Summary */}
                  <div className="inquiry-card-med">
                    <div className="inquiry-card-thumb" aria-hidden="true">
                      <span className="rx-card-animal-emoji">
                        {getAnimalEmoji(rx.animalDetails.species)}
                      </span>
                    </div>
                    <div className="inquiry-card-med-info">
                      <div className="inquiry-card-med-name" title={rx.veterinarian.name}>
                        {rx.prescribedMedicines.length}{' '}
                        {rx.prescribedMedicines.length === 1 ? 'Medicine' : 'Medicines'} •{' '}
                        {rx.animalDetails.species}
                      </div>
                      <div
                        style={{
                          display: 'flex',
                          alignItems: 'center',
                          gap: '5px',
                          fontSize: '0.78rem',
                          fontWeight: 700,
                          color: 'var(--pa-text-secondary)',
                        }}
                      >
                        <StethoscopeIcon size={12} style={{ color: '#065f46', flexShrink: 0 }} />
                        <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                          {rx.veterinarian.name}
                        </span>
                      </div>

                      <div className="inquiry-live-counts-strip" style={{ marginTop: '2px' }}>
                        {stockSummary.availableItems.length > 0 && (
                          <span className="inquiry-live-count-pill is-in">
                            {stockSummary.availableItems.length} In Stock
                          </span>
                        )}
                        {stockSummary.lowStockItems.length > 0 && (
                          <span className="inquiry-live-count-pill is-low">
                            {stockSummary.lowStockItems.length} Low
                          </span>
                        )}
                        {stockSummary.outOfStockItems.length > 0 && (
                          <span className="inquiry-live-count-pill is-out">
                            {stockSummary.outOfStockItems.length} Out
                          </span>
                        )}
                      </div>
                    </div>
                  </div>

                  {/* Soft Sky-Blue Farmer Details Strip */}
                  <div className="inquiry-card-body">
                    <div className="inquiry-farmer-strip">
                      <div className="inquiry-farmer-row">
                        <span className="inquiry-farmer-name">
                          <UserIcon size={14} style={{ color: '#2563eb', flexShrink: 0 }} />
                          <span>{rx.farmerName}</span>
                        </span>
                        <span className="inquiry-farmer-location">
                          <MapPinIcon size={13} style={{ color: '#0284c7', flexShrink: 0 }} />
                          <span>{rx.farmerLocation}</span>
                        </span>
                      </div>

                      <span className="inquiry-time-chip">
                        <CalendarClockIcon size={12} style={{ flexShrink: 0 }} />
                        <span>{rx.prescribedDate}</span>
                      </span>
                    </div>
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
