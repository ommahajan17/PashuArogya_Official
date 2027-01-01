import type { MedicineRecord } from '../types/pharmacy'
import { ArrowRightIcon, PillIcon } from './icons/PharmacyIcons'
import { MedicineArtwork } from './MedicineArtwork'
import { AvailabilityChip } from './StatusChip'

interface DashboardCatalogueShowcaseProps {
  medicines: MedicineRecord[]
  onViewCatalogue: () => void
}

export function DashboardCatalogueShowcase({
  medicines,
  onViewCatalogue,
}: DashboardCatalogueShowcaseProps) {
  const featured = medicines.filter((m) => !m.isArchived).slice(0, 4)

  if (featured.length === 0) return null

  return (
    <section className="dash-card" aria-labelledby="featured-medicines-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <PillIcon size={18} />
          </span>
          <h2 id="featured-medicines-heading" className="dash-card-title">
            Pharmacy Medicines Spotlight
          </h2>
        </div>

        <button type="button" className="dash-card-link" onClick={onViewCatalogue}>
          <span>View Catalogue</span>
          <ArrowRightIcon size={14} />
        </button>
      </div>

      <div className="dash-spotlight-grid">
        {featured.map((med) => (
          <article key={med.id} className="dash-spotlight-card">
            <div className="dash-spotlight-thumb">
              <MedicineArtwork
                form={med.form}
                medicineName={med.medicineName}
                imageUrl={med.imageUrl}
                fill
              />
            </div>
            <div className="dash-spotlight-info">
              <div className="dash-spotlight-name">{med.medicineName}</div>
              <div className="dash-spotlight-meta">
                {med.form}
                {med.strength ? ` • ${med.strength}` : ''}
              </div>
              <div style={{ marginTop: '6px' }}>
                <AvailabilityChip status={med.availabilityStatus} />
              </div>
            </div>
          </article>
        ))}
      </div>
    </section>
  )
}
