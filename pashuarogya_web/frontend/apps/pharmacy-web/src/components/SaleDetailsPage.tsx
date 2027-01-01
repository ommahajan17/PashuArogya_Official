import { useMemo } from 'react'
import type { MedicineRecord, SaleRecord } from '../types/pharmacy'
import { formatInrPrice } from '../utils/medicineFormat'
import { MedicineArtwork } from './MedicineArtwork'
import {
  ArrowLeftIcon,
  CheckCircleIcon,
  ClockIcon,
  PrinterIcon,
  ReceiptIcon,
  TagIcon,
  UserIcon,
} from './icons/PharmacyIcons'

interface SaleDetailsPageProps {
  sale: SaleRecord
  medicines: MedicineRecord[]
  onBack: () => void
}

function formatSourceLabel(source: SaleRecord['source']): string {
  if (source === 'PRESCRIPTION') return 'Vet Prescription'
  if (source === 'FARMER_REQUEST') return 'Farmer Request'
  return 'Counter Sale'
}

export function SaleDetailsPage({
  sale,
  medicines,
  onBack,
}: SaleDetailsPageProps) {
  const medicineByName = useMemo(() => {
    const map = new Map<string, MedicineRecord>()
    medicines.forEach((m) => {
      map.set(m.medicineName.trim().toLowerCase(), m)
    })
    return map
  }, [medicines])

  const subtotalMrpLabel = formatInrPrice(sale.subtotalMrp) ?? '₹0'
  const discountLabel = formatInrPrice(sale.discountTotal) ?? '₹0'
  const grandTotalLabel = formatInrPrice(sale.grandTotal) ?? '₹0'
  const deliveryLabel =
    sale.deliveryCharge && sale.deliveryCharge > 0
      ? formatInrPrice(sale.deliveryCharge)
      : null

  return (
    <div className="sale-detail-page">
      {/* Top Back & Print Toolbar */}
      <div className="med-full-topbar">
        <div className="med-full-topbar-left">
          <button
            type="button"
            className="med-full-back-btn"
            onClick={onBack}
          >
            <ArrowLeftIcon size={16} />
            <span>Back to Sales</span>
          </button>
          <span className="med-full-breadcrumb">
            Sales / <strong>#{sale.saleId}</strong>
          </span>
        </div>

        <div className="med-full-top-actions">
          <button
            type="button"
            className="btn-secondary"
            onClick={() => window.print()}
          >
            <PrinterIcon size={15} />
            <span>Print Receipt</span>
          </button>
        </div>
      </div>

      {/* Main 2-Column Invoice Breakdown */}
      <div className="sale-detail-grid">
        {/* Left: Sale & Farmer Summary */}
        <section className="dash-card" aria-labelledby="sale-summary-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon">
                <UserIcon size={17} />
              </span>
              <h2 id="sale-summary-heading" className="dash-card-title">
                Order &amp; Farmer Details
              </h2>
            </div>
            <span
              className={`sale-payment-pill ${
                sale.paymentStatus === 'PAID' ? 'is-paid' : 'is-pending'
              }`}
            >
              <CheckCircleIcon size={13} />
              <span>{sale.paymentStatus === 'PAID' ? 'Paid' : 'Pending'}</span>
            </span>
          </div>

          <div className="sale-detail-badges">
            <span
              className={`sale-source-pill ${
                sale.source === 'PRESCRIPTION'
                  ? 'is-prescription'
                  : sale.source === 'FARMER_REQUEST'
                    ? 'is-inquiry'
                    : 'is-counter'
              }`}
            >
              {formatSourceLabel(sale.source)}
            </span>
            {sale.sourceReferenceId && (
              <span className="medicine-card-strength-pill">
                Ref: {sale.sourceReferenceId}
              </span>
            )}
            <span className="medicine-card-spec-pill">{sale.paymentMethod}</span>
          </div>

          <div className="rx-clean-kv-list">
            <div className="rx-clean-kv-row">
              <span className="rx-clean-kv-key">Sale ID</span>
              <span className="rx-clean-kv-val">#{sale.saleId}</span>
            </div>
            <div className="rx-clean-kv-row">
              <span className="rx-clean-kv-key">Date &amp; Time</span>
              <span className="rx-clean-kv-val" style={{ display: 'inline-flex', alignItems: 'center', gap: '5px' }}>
                <ClockIcon size={13} />
                <span>{sale.soldAt}</span>
              </span>
            </div>
            <div className="rx-clean-kv-row">
              <span className="rx-clean-kv-key">Farmer</span>
              <span className="rx-clean-kv-val">{sale.farmerName}</span>
            </div>
            {sale.farmerPhone && (
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">Phone</span>
                <span className="rx-clean-kv-val">{sale.farmerPhone}</span>
              </div>
            )}
            {sale.farmerLocation && (
              <div className="rx-clean-kv-row">
                <span className="rx-clean-kv-key">Village / Area</span>
                <span className="rx-clean-kv-val">{sale.farmerLocation}</span>
              </div>
            )}
            <div className="rx-clean-kv-row">
              <span className="rx-clean-kv-key">Payment Method</span>
              <span className="rx-clean-kv-val">{sale.paymentMethod}</span>
            </div>
          </div>

          {sale.notes && (
            <div className="sale-detail-note">
              <strong>Notes:</strong> {sale.notes}
            </div>
          )}
        </section>

        {/* Right: Itemized Bill & Savings */}
        <section className="dash-card" aria-labelledby="sale-bill-heading">
          <div className="dash-card-header">
            <div className="dash-card-title-group">
              <span className="dash-card-icon">
                <ReceiptIcon size={17} />
              </span>
              <h2 id="sale-bill-heading" className="dash-card-title">
                Itemized Bill ({sale.items.length}{' '}
                {sale.items.length === 1 ? 'Medicine' : 'Medicines'})
              </h2>
            </div>
            {sale.discountTotal > 0 && (
              <span className="med-full-discount-chip" style={{ marginTop: 0 }}>
                <TagIcon size={12} />
                <span>Saved {discountLabel}</span>
              </span>
            )}
          </div>

          <div className="sale-items-list">
            {sale.items.map((item, idx) => {
              const matched =
                (item.medicineId && medicines.find((m) => m.id === item.medicineId)) ||
                medicineByName.get(item.medicineName.trim().toLowerCase())
              const hasDiscount = item.discountPercent > 0
              const unitFinal = formatInrPrice(item.unitFinalPrice) ?? '₹0'
              const unitMrp = formatInrPrice(item.unitMrp) ?? '₹0'
              const lineFinal = formatInrPrice(item.lineFinalTotal) ?? '₹0'
              const lineMrp = formatInrPrice(item.lineMrpTotal) ?? '₹0'

              return (
                <div
                  key={`${sale.saleId}-${item.medicineName}-${idx}`}
                  className="sale-line-row"
                >
                  <div className="sale-line-left">
                    <div className="dash-table-thumb" style={{ width: '44px', height: '44px' }}>
                      <MedicineArtwork
                        form={item.form || matched?.form || ''}
                        medicineName={item.medicineName}
                        imageUrl={matched?.imageUrl}
                        size={42}
                      />
                    </div>
                    <div style={{ minWidth: 0 }}>
                      <div className="sale-line-name">
                        <span>{item.medicineName}</span>
                        {hasDiscount && (
                          <span className="medicine-card-discount-pill is-inline">
                            {item.discountPercent}% OFF
                          </span>
                        )}
                      </div>
                      <div className="sale-line-meta">
                        <span>
                          {item.quantity} {item.unitLabel || 'Units'} × {unitFinal}
                        </span>
                        {hasDiscount && (
                          <span className="medicine-card-mrp-strike">
                            {unitMrp}
                          </span>
                        )}
                        {item.batchNumber && (
                          <span>• Batch {item.batchNumber}</span>
                        )}
                      </div>
                    </div>
                  </div>

                  <div className="sale-line-right">
                    <div className="sale-line-total">{lineFinal}</div>
                    {hasDiscount && (
                      <div className="medicine-card-mrp-strike">{lineMrp}</div>
                    )}
                  </div>
                </div>
              )
            })}
          </div>

          <div className="sale-totals-box">
            <div className="sale-total-row">
              <span>MRP Subtotal</span>
              <span>{subtotalMrpLabel}</span>
            </div>
            {sale.discountTotal > 0 && (
              <div className="sale-total-row is-discount">
                <span>Farmer Discount</span>
                <span>-{discountLabel}</span>
              </div>
            )}
            {deliveryLabel && (
              <div className="sale-total-row">
                <span>Delivery Charge</span>
                <span>+{deliveryLabel}</span>
              </div>
            )}
            <div className="sale-total-row is-grand">
              <span>Grand Total Paid</span>
              <span>{grandTotalLabel}</span>
            </div>
          </div>
        </section>
      </div>
    </div>
  )
}
