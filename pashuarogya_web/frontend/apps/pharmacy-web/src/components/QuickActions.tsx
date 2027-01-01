import { BoltIcon, PlusIcon, RefreshIcon } from './icons/PharmacyIcons'

interface QuickActionsProps {
  onAddNewMedicine: () => void
  onUpdateAvailability: () => void
}

export function QuickActions({
  onAddNewMedicine,
  onUpdateAvailability,
}: QuickActionsProps) {
  return (
    <section className="dash-card" aria-labelledby="quick-actions-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <BoltIcon size={18} />
          </span>
          <h2 id="quick-actions-heading" className="dash-card-title">
            Quick Actions
          </h2>
        </div>
      </div>

      <div className="quick-actions-list">
        <button
          type="button"
          className="quick-action-tile"
          onClick={onAddNewMedicine}
        >
          <span className="quick-action-icon" aria-hidden="true">
            <PlusIcon size={20} />
          </span>
          <span>
            <span className="quick-action-title" style={{ display: 'block' }}>
              Add New Medicine
            </span>
            <span className="quick-action-desc" style={{ display: 'block' }}>
              Add a new veterinary medicine to your catalogue.
            </span>
          </span>
        </button>

        <button
          type="button"
          className="quick-action-tile"
          onClick={onUpdateAvailability}
        >
          <span className="quick-action-icon" aria-hidden="true">
            <RefreshIcon size={19} />
          </span>
          <span>
            <span className="quick-action-title" style={{ display: 'block' }}>
              Update Availability
            </span>
            <span className="quick-action-desc" style={{ display: 'block' }}>
              Update the availability status of your medicines.
            </span>
          </span>
        </button>
      </div>
    </section>
  )
}

