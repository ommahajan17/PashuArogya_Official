import { useMemo, type KeyboardEvent } from 'react'
import type {
  DataConnectionStatus,
  FarmerInquiryRecord,
  MedicineRecord,
} from '../../types/pharmacy'
import { resolveInquiryStockSummary } from '../../utils/inquiryAvailability'
import {
  AlertTriangleIcon,
  ChatRequestIcon,
  ClockIcon,
  FilterIcon,
  MapPinIcon,
  RefreshIcon,
  UserIcon,
} from '../icons/PharmacyIcons'
import { MedicineArtwork } from '../MedicineArtwork'
import { AvailabilityChip } from '../StatusChip'
import { RequestStatusBadge } from './RequestStatus'

interface RequestTableProps {
  inquiries: FarmerInquiryRecord[]
  medicines: MedicineRecord[]
  totalCount: number
  connectionStatus: DataConnectionStatus
  errorMessage: string | null
  hasActiveFilters: boolean
  currentPage: number
  totalPages: number
  onPageChange: (page: number) => void
  onClearFilters: () => void
  onRetry?: () => void
  onViewDetails: (inquiry: FarmerInquiryRecord) => void
}

export function RequestTable({
  inquiries,
  medicines,
  totalCount,
  connectionStatus,
  errorMessage,
  hasActiveFilters,
  currentPage,
  totalPages,
  onPageChange,
  onClearFilters,
  onRetry,
  onViewDetails,
}: RequestTableProps) {
  const medicineLookup = useMemo(() => {
    const map = new Map<string, MedicineRecord>()
    medicines.forEach((med) => {
      map.set(med.medicineName.trim().toLowerCase(), med)
    })
    return map
  }, [medicines])

  const isLoading = connectionStatus === 'loading'
  const isError =
    (connectionStatus === 'error' || connectionStatus === 'backend_unavailable') &&
    totalCount === 0

  function handleCardKeyDown(e: KeyboardEvent<HTMLElement>, item: FarmerInquiryRecord) {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      onViewDetails(item)
    }
  }

  return (
    <section className="dash-card" aria-labelledby="farmer-requests-cards-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <ChatRequestIcon size={18} />
          </span>
          <h2 id="farmer-requests-cards-heading" className="dash-card-title">
            Farmer Medicine Requests
          </h2>
        </div>
      </div>

      {isLoading ? (
        <div className="table-empty-state" role="status">
          <div className="table-empty-title">Loading farmer requests…</div>
          <div>Retrieving incoming medicine availability inquiries for your pharmacy.</div>
        </div>
      ) : isError ? (
        <div className="table-empty-state" role="alert">
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: 40,
              height: 40,
              borderRadius: '50%',
              backgroundColor: '#fee2e2',
              color: '#991b1b',
              marginBottom: '8px',
            }}
          >
            <AlertTriangleIcon size={20} />
          </div>
          <div className="table-empty-title">Unable to load farmer requests</div>
          <div style={{ maxWidth: '460px', margin: '4px auto 0' }}>
            {errorMessage ||
              'The pharmacy backend service could not be reached. Please verify server connectivity and try again.'}
          </div>
          {onRetry && (
            <div style={{ marginTop: '14px' }}>
              <button type="button" className="btn-secondary" onClick={onRetry}>
                <RefreshIcon size={14} />
                <span>Retry</span>
              </button>
            </div>
          )}
        </div>
      ) : totalCount === 0 ? (
        <div className="table-empty-state">
          <div
            style={{
              display: 'inline-flex',
              alignItems: 'center',
              justifyContent: 'center',
              width: 42,
              height: 42,
              borderRadius: '50%',
              backgroundColor: 'var(--pa-surface-tint)',
              color: 'var(--pa-primary-ink)',
              marginBottom: '8px',
            }}
          >
            <ChatRequestIcon size={20} />
          </div>
          <div className="table-empty-title">No farmer requests yet</div>
          <div>
            New medicine availability inquiries submitted by farmers through the PashuArogya mobile app will appear here.
          </div>
        </div>
      ) : inquiries.length === 0 ? (
        <div className="table-empty-state">
          <div className="table-empty-title">No farmer requests match your filters</div>
          <div style={{ marginTop: '4px' }}>
            Try adjusting your search keywords, status selection, or date filter.
          </div>
          {hasActiveFilters && (
            <div style={{ marginTop: '14px' }}>
              <button type="button" className="btn-secondary" onClick={onClearFilters}>
                <FilterIcon size={14} />
                <span>Clear All Filters</span>
              </button>
            </div>
          )}
        </div>
      ) : (
        <>
          <div className="inquiry-cards-grid">
            {inquiries.map((item) => {
              const summary = resolveInquiryStockSummary(item, medicines)
              const primaryMed = summary.items[0]?.matchedMedicine ?? medicineLookup.get(item.medicineName.trim().toLowerCase())
              const statusToneClass =
                item.status === 'RESOLVED'
                  ? 'is-resolved'
                  : item.status === 'RESPONDED'
                    ? 'is-responded'
                    : 'is-pending'
              return (
                <article
                  key={item.inquiryId}
                  className={`inquiry-card inquiry-card--interactive ${statusToneClass}`}
                  role="button"
                  tabIndex={0}
                  onClick={() => onViewDetails(item)}
                  onKeyDown={(e) => handleCardKeyDown(e, item)}
                  aria-label={`Open availability details for ${item.inquiryId} - ${
                    summary.isMultiItem ? `${summary.totalCount} medicines` : item.medicineName
                  }`}
                >
                  <div className="inquiry-card-top">
                    <span className="inquiry-card-id">{item.inquiryId}</span>
                    <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px' }}>
                      {item.autoSyncWithStock && item.status === 'RESPONDED' && (
                        <span className="inquiry-autosync-badge" title="Auto-updates when store inventory changes">
                          Auto-Sync
                        </span>
                      )}
                      <RequestStatusBadge status={item.status} />
                    </div>
                  </div>

                  <div className="inquiry-card-med">
                    <div className="inquiry-card-thumb">
                      <MedicineArtwork
                        form={primaryMed?.form || ''}
                        medicineName={item.medicineName}
                        imageUrl={primaryMed?.imageUrl}
                        fill
                      />
                    </div>
                    <div className="inquiry-card-med-info">
                      <div
                        className="inquiry-card-med-name"
                        title={
                          summary.isMultiItem
                            ? summary.items.map((i) => i.medicineName).join(', ')
                            : item.medicineName
                        }
                      >
                        {summary.isMultiItem
                          ? `${summary.totalCount} Medicines Requested`
                          : item.medicineName}
                      </div>

                      {summary.isMultiItem ? (
                        <div className="inquiry-live-counts-strip">
                          {summary.availableItems.length > 0 && (
                            <span className="inquiry-live-count-pill is-in">
                              {summary.availableItems.length} In Stock
                            </span>
                          )}
                          {summary.lowStockItems.length > 0 && (
                            <span className="inquiry-live-count-pill is-low">
                              {summary.lowStockItems.length} Low
                            </span>
                          )}
                          {summary.outOfStockItems.length > 0 && (
                            <span className="inquiry-live-count-pill is-out">
                              {summary.outOfStockItems.length} Out
                            </span>
                          )}
                        </div>
                      ) : (
                        <div className="inquiry-card-med-sub">
                          <span>{item.requestedQuantity || '1 unit'}</span>
                          {primaryMed && !primaryMed.isArchived ? (
                            <AvailabilityChip status={primaryMed.availabilityStatus} />
                          ) : null}
                        </div>
                      )}
                    </div>
                  </div>

                  <div className="inquiry-card-body">
                    <div className="inquiry-farmer-strip">
                      <div className="inquiry-farmer-row">
                        <span className="inquiry-farmer-name">
                          <UserIcon size={14} style={{ color: '#2563eb', flexShrink: 0 }} />
                          <span>{item.farmerName || 'Farmer'}</span>
                        </span>
                        {item.farmerLocation && (
                          <span className="inquiry-farmer-location">
                            <MapPinIcon size={13} style={{ color: '#0284c7', flexShrink: 0 }} />
                            <span>{item.farmerLocation}</span>
                          </span>
                        )}
                      </div>

                      <span className="inquiry-time-chip">
                        <ClockIcon size={12} style={{ flexShrink: 0 }} />
                        <span>{item.receivedOn}</span>
                      </span>
                    </div>
                  </div>
                </article>
              )
            })}
          </div>

          {totalPages > 1 && (
            <div className="pagination-bar">
              <span>
                Page <strong>{currentPage}</strong> of <strong>{totalPages}</strong>
              </span>
              <div style={{ display: 'inline-flex', gap: '8px' }}>
                <button
                  type="button"
                  className="btn-secondary"
                  disabled={currentPage <= 1}
                  onClick={() => onPageChange(currentPage - 1)}
                  style={{ padding: '6px 12px', fontSize: '0.8rem' }}
                >
                  Previous
                </button>
                <button
                  type="button"
                  className="btn-secondary"
                  disabled={currentPage >= totalPages}
                  onClick={() => onPageChange(currentPage + 1)}
                  style={{ padding: '6px 12px', fontSize: '0.8rem' }}
                >
                  Next
                </button>
              </div>
            </div>
          )}
        </>
      )}
    </section>
  )
}
