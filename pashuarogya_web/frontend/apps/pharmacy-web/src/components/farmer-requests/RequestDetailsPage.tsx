import { useMemo } from 'react'
import type {
  AvailabilityStatus,
  FarmerInquiryRecord,
  InquiryFulfillmentUpdate,
  InquiryStatus,
  MedicineRecord,
} from '../../types/pharmacy'
import {
  buildLiveStockAutoReply,
  buildSnapshotRequestedMedicines,
  resolveInquiryStockSummary,
} from '../../utils/inquiryAvailability'
import { getMedicinePricing } from '../../utils/medicineFormat'
import {
  ArrowLeftIcon,
  ClockIcon,
  MapPinIcon,
  PhoneIcon,
  PillIcon,
  UserIcon,
} from '../icons/PharmacyIcons'
import { MedicineArtwork } from '../MedicineArtwork'
import { AvailabilityChip } from '../StatusChip'
import {
  AvailabilityReplyCard,
  type AvailabilityReplyItemInput,
} from './AvailabilityReplyCard'
import { RequestStatusBadge } from './RequestStatus'

interface RequestDetailsPageProps {
  inquiry: FarmerInquiryRecord
  medicines: MedicineRecord[]
  matchedMedicine?: MedicineRecord
  onBack: () => void
  onSubmitResponse: (
    inquiryId: string,
    nextStatus: InquiryStatus,
    pharmacyResponse?: string,
    fulfillment?: InquiryFulfillmentUpdate,
  ) => void
}

export function RequestDetailsPage({
  inquiry,
  medicines,
  matchedMedicine,
  onBack,
  onSubmitResponse,
}: RequestDetailsPageProps) {
  const stockSummary = useMemo(
    () => resolveInquiryStockSummary(inquiry, medicines),
    [inquiry, medicines],
  )

  const replyItems = useMemo<AvailabilityReplyItemInput[]>(
    () =>
      stockSummary.items.map((item) => ({
        key: item.medicineName,
        medicineName: item.medicineName,
        liveStatus: item.liveStatus,
        savedStatus: item.previousSnapshot,
        matchedMedicine: item.matchedMedicine,
      })),
    [stockSummary.items],
  )

  const singlePricing = getMedicinePricing(
    matchedMedicine?.price,
    matchedMedicine?.discountPercent,
  )

  function buildPayload(
    choices: Record<string, AvailabilityStatus>,
    autoSyncEnabled: boolean,
  ): InquiryFulfillmentUpdate {
    return {
      fulfillmentMethod: 'INFO_ONLY',
      autoSyncWithStock: autoSyncEnabled,
      requestedMedicines: buildSnapshotRequestedMedicines(inquiry, medicines, choices),
    }
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '18px' }}>
      {/* Clean Top Navigation Bar */}
      <div className="med-full-topbar">
        <div className="med-full-breadcrumb-row">
          <button
            type="button"
            className="btn-secondary med-full-back-btn"
            onClick={onBack}
          >
            <ArrowLeftIcon size={15} />
            <span>Back to Farmer Requests</span>
          </button>
          <span className="med-full-breadcrumb">
            Farmer Requests / <strong>{inquiry.inquiryId}</strong>
          </span>
        </div>

        <div className="med-full-top-actions">
          <span className="inquiry-time-chip">
            <ClockIcon size={12} />
            <span>{inquiry.receivedOn}</span>
          </span>
          <RequestStatusBadge status={inquiry.status} />
        </div>
      </div>

      {/* Main Split View */}
      <div className="rx-clean-split">
        {/* Left Column: Mint Requested Medicines Card + Sky-Blue Farmer Card */}
        <div className="rx-clean-sidebar">
          <section
            className="dash-card inquiry-section-card inquiry-section-medicine"
            aria-labelledby="req-medicine-heading"
          >
            <div className="dash-card-header" style={{ marginBottom: '12px' }}>
              <div className="dash-card-title-group">
                <span className="dash-card-icon inquiry-icon-mint">
                  <PillIcon size={18} />
                </span>
                <h2 id="req-medicine-heading" className="dash-card-title">
                  {stockSummary.isMultiItem
                    ? `Requested Medicines (${stockSummary.totalCount})`
                    : 'Requested Medicine'}
                </h2>
              </div>

              {stockSummary.isMultiItem ? (
                <span className="status-chip status-chip--instock">
                  <span>
                    {stockSummary.availableItems.length}/{stockSummary.totalCount} In Stock
                  </span>
                </span>
              ) : matchedMedicine && !matchedMedicine.isArchived ? (
                <AvailabilityChip status={matchedMedicine.availabilityStatus} />
              ) : (
                <span className="status-chip status-chip--unknown">
                  <span>{matchedMedicine?.isArchived ? 'Archived' : 'Check Stock'}</span>
                </span>
              )}
            </div>

            {stockSummary.isMultiItem ? (
              <div className="inquiry-multi-med-list">
                {stockSummary.items.map((item) => {
                  const med = item.matchedMedicine
                  const itemPricing = getMedicinePricing(med?.price, med?.discountPercent)
                  return (
                    <div key={item.medicineName} className="inquiry-multi-med-row">
                      <div className="inquiry-multi-med-thumb">
                        <MedicineArtwork
                          form={med?.form || ''}
                          medicineName={item.medicineName}
                          imageUrl={med?.imageUrl}
                          fill
                        />
                      </div>
                      <div className="inquiry-multi-med-main">
                        <div className="inquiry-multi-med-head">
                          <span className="inquiry-multi-med-title">{item.medicineName}</span>
                          <AvailabilityChip status={item.liveStatus} />
                        </div>
                        <div className="inquiry-med-meta-chips">
                          <span className="inquiry-med-chip">
                            Req: {item.requestedQuantity || '1 unit'}
                          </span>
                          {med?.stockQuantity !== undefined && (
                            <span className="inquiry-med-chip">
                              Store: {med.stockQuantity} {med.stockUnit || 'units'}
                            </span>
                          )}
                          {itemPricing.hasPrice && (
                            <span className="inquiry-med-chip is-price">
                              {itemPricing.formattedFinal}
                            </span>
                          )}
                        </div>
                      </div>
                    </div>
                  )
                })}
              </div>
            ) : (
              <>
                <div className="inquiry-detail-med-hero">
                  <div className="inquiry-detail-med-img">
                    <MedicineArtwork
                      form={matchedMedicine?.form || ''}
                      medicineName={inquiry.medicineName}
                      imageUrl={matchedMedicine?.imageUrl}
                      fill
                    />
                  </div>
                  <div style={{ minWidth: 0, flex: 1 }}>
                    <h3 className="inquiry-detail-med-title">{inquiry.medicineName}</h3>
                    {matchedMedicine ? (
                      <p className="inquiry-detail-med-sub">
                        {matchedMedicine.genericName}
                        {matchedMedicine.form ? ` • ${matchedMedicine.form}` : ''}
                        {matchedMedicine.strength ? ` (${matchedMedicine.strength})` : ''}
                      </p>
                    ) : (
                      <p className="inquiry-detail-med-sub">
                        Not matched in catalogue — confirm availability directly.
                      </p>
                    )}
                  </div>
                </div>

                <div className="inquiry-kv-surface" style={{ marginTop: '12px' }}>
                  <div className="rx-clean-kv-row">
                    <span className="rx-clean-kv-key">Requested Quantity</span>
                    <span className="rx-clean-kv-val">
                      {inquiry.requestedQuantity || '1 unit'}
                    </span>
                  </div>
                  {matchedMedicine && (
                    <>
                      <div className="rx-clean-kv-row">
                        <span className="rx-clean-kv-key">Store Stock</span>
                        <span className="rx-clean-kv-val">
                          {matchedMedicine.stockQuantity !== undefined
                            ? `${matchedMedicine.stockQuantity} ${matchedMedicine.stockUnit || 'units'}`
                            : matchedMedicine.availabilityStatus.replace(/_/g, ' ')}
                        </span>
                      </div>
                      <div className="rx-clean-kv-row">
                        <span className="rx-clean-kv-key">Farmer Price</span>
                        <span className="rx-clean-kv-val">
                          {singlePricing.hasPrice ? (
                            <span className="rx-clean-price-inline">
                              <span>
                                {singlePricing.formattedFinal}
                                {matchedMedicine.priceUnit
                                  ? ` / ${matchedMedicine.priceUnit.replace(/^Per\s+/i, '')}`
                                  : ''}
                              </span>
                              {singlePricing.hasDiscount && singlePricing.formattedOriginal && (
                                <>
                                  <span className="medicine-card-mrp-strike">
                                    {singlePricing.formattedOriginal}
                                  </span>
                                  <span className="medicine-card-discount-pill is-inline">
                                    {singlePricing.discountPercent}% OFF
                                  </span>
                                </>
                              )}
                            </span>
                          ) : (
                            'Not set'
                          )}
                        </span>
                      </div>
                    </>
                  )}
                </div>
              </>
            )}
          </section>

          {/* Card 2: Farmer Details (Soft Sky-Blue Light Card) */}
          <section
            className="dash-card inquiry-section-card inquiry-section-farmer"
            aria-labelledby="req-farmer-heading"
          >
            <div className="dash-card-header" style={{ marginBottom: '12px' }}>
              <div className="dash-card-title-group">
                <span className="dash-card-icon inquiry-icon-sky">
                  <UserIcon size={18} />
                </span>
                <h2 id="req-farmer-heading" className="dash-card-title">
                  Farmer Details
                </h2>
              </div>
            </div>

            <div className="inquiry-kv-surface">
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <UserIcon size={13} /> Farmer
                </span>
                <span className="rx-clean-kv-val">{inquiry.farmerName || 'Farmer'}</span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <PhoneIcon size={13} /> Phone
                </span>
                <span className="rx-clean-kv-val">
                  {inquiry.farmerPhone ? (
                    <a
                      href={`tel:${inquiry.farmerPhone.replace(/\s+/g, '')}`}
                      style={{ color: '#1d4ed8', textDecoration: 'underline' }}
                    >
                      {inquiry.farmerPhone}
                    </a>
                  ) : (
                    'Not shared'
                  )}
                </span>
              </div>
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">
                  <MapPinIcon size={13} /> Village
                </span>
                <span className="rx-clean-kv-val">
                  {inquiry.farmerLocation || 'Not specified'}
                </span>
              </div>
            </div>

            {inquiry.message && (
              <div className="inquiry-farmer-message-box">
                <div className="inquiry-farmer-message-label">Farmer Note</div>
                <p className="inquiry-farmer-message-text">{inquiry.message}</p>
              </div>
            )}
          </section>
        </div>

        {/* Right Column: Interactive Stock Selection & Readable Reply */}
        <div className="rx-clean-main">
          <AvailabilityReplyCard
            key={`${inquiry.inquiryId}-${inquiry.status ?? 'PENDING'}-${inquiry.respondedAt ?? 'init'}`}
            headingId="req-availability-heading"
            sentAudienceLabel="Farmer"
            items={replyItems}
            hasSavedReply={Boolean(inquiry.pharmacyResponse)}
            savedResponse={inquiry.pharmacyResponse}
            savedRespondedAt={inquiry.respondedAt}
            savedResolvedAt={inquiry.resolvedAt}
            isResolved={inquiry.status === 'RESOLVED'}
            autoSyncDefault={inquiry.autoSyncWithStock ?? true}
            stockChangedSinceReply={stockSummary.hasStockChangedSinceReply}
            buildAutoMessage={(choices) =>
              buildLiveStockAutoReply(inquiry, medicines, choices)
            }
            onSendAvailability={(replyText, choices, autoSyncEnabled) => {
              const nextStatus: InquiryStatus =
                inquiry.status === 'RESOLVED' ? 'RESOLVED' : 'RESPONDED'
              onSubmitResponse(
                inquiry.inquiryId,
                nextStatus,
                replyText,
                buildPayload(choices, autoSyncEnabled),
              )
            }}
            onMarkResolved={(replyText, choices, autoSyncEnabled) => {
              onSubmitResponse(
                inquiry.inquiryId,
                'RESOLVED',
                replyText,
                buildPayload(choices, autoSyncEnabled),
              )
            }}
            onReopenToResponded={(replyText, choices, autoSyncEnabled) => {
              onSubmitResponse(
                inquiry.inquiryId,
                'RESPONDED',
                replyText,
                buildPayload(choices, autoSyncEnabled),
              )
            }}
          />
        </div>
      </div>
    </div>
  )
}
