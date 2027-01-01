import { useState, type ReactNode } from 'react'
import type { MedicineRecord } from '../types/pharmacy'
import {
  ArrowLeftIcon,
  ClockIcon,
  FileTextIcon,
  FlaskIcon,
} from './icons/PharmacyIcons'
import { MedicineArtwork } from './MedicineArtwork'
import { AvailabilityChip } from './StatusChip'
import {
  formatPackagingDate,
  getMedicineExpiryInfo,
  getMedicinePricing,
} from '../utils/medicineFormat'

interface MedicineFullDetailViewProps {
  medicine: MedicineRecord
  sectionLabel: string
  backLabel: string
  onBack: () => void
  actions?: ReactNode
  showStockStatus?: boolean
}

export function MedicineFullDetailView({
  medicine,
  sectionLabel,
  backLabel,
  onBack,
  actions,
  showStockStatus = true,
}: MedicineFullDetailViewProps) {
  const [today] = useState(() => new Date())
  const pricing = getMedicinePricing(medicine.price, medicine.discountPercent)
  const expiryInfo = getMedicineExpiryInfo(medicine.expiryDate, today)

  return (
    <section
      className="med-full-page"
      aria-label={`Details for ${medicine.medicineName}`}
    >
      <div className="med-full-topbar">
        <div className="med-full-breadcrumb-row">
          <button
            type="button"
            className="btn-secondary med-full-back-btn"
            onClick={onBack}
          >
            <ArrowLeftIcon size={15} />
            <span>{backLabel}</span>
          </button>
          <span className="med-full-breadcrumb">
            {sectionLabel} <span>/</span> <strong>{medicine.medicineName}</strong>
          </span>
        </div>

        {actions ? <div className="med-full-top-actions">{actions}</div> : null}
      </div>

      <div className="med-full-grid">
        {/* Left Side: Product Photo Stage */}
        <aside className="med-full-media-col">
          <div className="med-full-photo-card">
            <div className="med-full-photo-badges">
              {showStockStatus ? (
                <AvailabilityChip status={medicine.availabilityStatus} />
              ) : null}
              {pricing.hasDiscount && (
                <span className="medicine-card-discount-pill">
                  {pricing.discountPercent}% OFF
                </span>
              )}
              <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', flexWrap: 'wrap', marginLeft: 'auto' }}>
                {expiryInfo.status !== 'UNKNOWN' && (
                  <span
                    className={`expiry-status-pill ${expiryInfo.status === 'EXPIRED'
                      ? 'is-expired'
                      : expiryInfo.status === 'EXPIRING_SOON'
                        ? 'is-soon'
                        : 'is-valid'
                      }`}
                  >
                    {expiryInfo.shortLabel}
                  </span>
                )}
                <span className="med-full-rx-pill">
                  {medicine.prescriptionRequired === false
                    ? 'OTC / General'
                    : 'Prescription'}
                </span>
              </div>
            </div>
            <div className="med-full-photo-stage">
              <MedicineArtwork
                form={medicine.form}
                medicineName={medicine.medicineName}
                imageUrl={medicine.imageUrl}
                fill
              />
            </div>
            <div className="med-full-photo-meta">
              <div>
                <span className="med-full-meta-label">Brand / Manufacturer</span>
                <strong className="med-full-meta-value">
                  {medicine.brandName || '—'}
                </strong>
              </div>
              <div>
                <span className="med-full-meta-label">Target Animals</span>
                <strong className="med-full-meta-value">
                  {medicine.targetSpecies || 'Livestock'}
                </strong>
              </div>
            </div>
          </div>
        </aside>

        {/* Right Side: Complete Medicine Details & Specifications */}
        <div className="med-full-info-col">
          <div className="med-full-header-card">
            <div className="med-full-eyebrow">
              <span className="medicine-card-spec-pill">{medicine.category}</span>
              <span className="medicine-card-strength-pill">{medicine.form}</span>
              {medicine.packSize ? (
                <span className="medicine-card-strength-pill">{medicine.packSize}</span>
              ) : null}
            </div>

            <h2 className="med-full-title">{medicine.medicineName}</h2>
            <div className="med-full-composition">
              <FlaskIcon size={15} />
              <span>{medicine.genericName}</span>
            </div>

            <div className="med-full-price-box">
              <div className="med-full-price-left">
                <span className="med-full-price-label">
                  {pricing.hasDiscount ? 'Farmer Offer Price' : 'Retail / MRP Price'}
                </span>
                <div className="med-full-price-value-row">
                  <span className="med-full-price-amount">
                    {pricing.formattedFinal ?? 'Price not set'}
                  </span>
                  {pricing.hasDiscount && pricing.formattedOriginal && (
                    <span className="med-full-price-mrp">{pricing.formattedOriginal}</span>
                  )}
                  {medicine.price != null && medicine.priceUnit ? (
                    <span className="med-full-price-unit">
                      / {medicine.priceUnit}
                    </span>
                  ) : null}
                </div>
                {pricing.hasDiscount && (
                  <div className="med-full-discount-chip">
                    <span>{pricing.discountPercent}% Farmer Discount</span>
                    {pricing.formattedSavings ? (
                      <span>• Save {pricing.formattedSavings}</span>
                    ) : null}
                  </div>
                )}
              </div>
              <div className="med-full-updated-pill">
                <ClockIcon size={13} />
                <span>
                  {medicine.isArchived ? 'Archived: ' : 'Updated: '}
                  {medicine.isArchived
                    ? medicine.archivedAt || medicine.lastUpdated
                    : medicine.lastUpdated}
                </span>
              </div>
            </div>
          </div>

          <div className="med-full-spec-card">
            <h3 className="med-full-section-heading">Medicine Specifications</h3>
            <div
              className="med-full-spec-table"
              role="table"
              aria-label="Medicine specifications"
            >
              {[
                { label: 'Medicine Name', value: medicine.medicineName },
                { label: 'Generic / Composition', value: medicine.genericName },
                {
                  label: pricing.hasDiscount ? 'MRP Price' : 'Price',
                  value: pricing.formattedOriginal
                    ? `${pricing.formattedOriginal}${medicine.priceUnit ? ` (${medicine.priceUnit})` : ''}`
                    : '—',
                },
                ...(pricing.hasDiscount
                  ? [
                      {
                        label: 'Farmer Discount',
                        value: `${pricing.discountPercent}% OFF${
                          pricing.formattedSavings ? ` (Save ${pricing.formattedSavings})` : ''
                        }`,
                      },
                      {
                        label: 'Final Farmer Price',
                        value: pricing.formattedFinal
                          ? `${pricing.formattedFinal}${medicine.priceUnit ? ` (${medicine.priceUnit})` : ''}`
                          : '—',
                      },
                    ]
                  : [
                      {
                        label: 'Farmer Discount',
                        value: 'No Discount',
                      },
                    ]),
                { label: 'Category / Treatment', value: medicine.category },
                { label: 'Dosage Form', value: medicine.form },
                { label: 'Strength', value: medicine.strength || '—' },
                { label: 'Pack Size', value: medicine.packSize || '—' },
                { label: 'Packaging Type', value: medicine.packagingType || '—' },
                { label: 'Brand / Manufacturer', value: medicine.brandName || '—' },
                { label: 'Target Animals / Usage', value: medicine.targetSpecies || '—' },
                {
                  label: 'Prescription Type',
                  value:
                    medicine.prescriptionRequired === false
                      ? 'OTC / Non-Prescription'
                      : 'Prescription Required',
                },
                {
                  label: 'Packaging Date (Mfg.)',
                  value: formatPackagingDate(medicine.packagingDate),
                },
                {
                  label: 'Expiry Date',
                  value:
                    expiryInfo.formattedDate !== '—'
                      ? `${expiryInfo.formattedDate} (${expiryInfo.label})`
                      : '—',
                },
                { label: 'Shelf Life', value: medicine.shelfLife || '—' },
                { label: 'Country of Origin', value: medicine.countryOfOrigin || '—' },
                {
                  label: 'Storage Instructions',
                  value: medicine.storageInstructions || '—',
                },
              ].map((row) => (
                <div key={row.label} className="med-full-spec-row" role="row">
                  <div className="med-full-spec-key" role="rowheader">
                    {row.label}
                  </div>
                  <div className="med-full-spec-val" role="cell">
                    {row.value}
                  </div>
                </div>
              ))}
            </div>
          </div>

          <div className="med-full-desc-card">
            <div className="med-full-section-heading">
              <FileTextIcon size={14} />
              <span>Description &amp; Therapeutic Use</span>
            </div>
            <p className="med-full-desc-text">
              {medicine.description ||
                'No description provided for this medicine listing.'}
            </p>
          </div>
        </div>
      </div>
    </section>
  )
}
