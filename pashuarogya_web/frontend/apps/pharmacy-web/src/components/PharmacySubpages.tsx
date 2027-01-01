export { FarmerRequestsView } from './farmer-requests/FarmerRequests'
export { HelpSupportView } from './help-support/HelpSupport'
export { InventoryView } from './InventoryView'
export { LocationHoursView } from './location-hours/LocationHours'
export { MedicinesView } from './MedicinesView'
export { NotificationsView } from './notifications/Notifications'
export { PharmacyProfileView } from './pharmacy-profile/PharmacyProfile'
export { PrescriptionsView } from './PrescriptionsView'
export { SalesView } from './SalesView'
export { SettingsView } from './settings/Settings'

export function LogoutConfirmModal({
  isOpen,
  onCancel,
  onConfirm,
}: {
  isOpen: boolean
  onCancel: () => void
  onConfirm: () => void
}) {
  if (!isOpen) return null
  return (
    <div className="modal-overlay" role="dialog" aria-modal="true" aria-labelledby="logout-modal-title">
      <div className="modal-card">
        <h2 id="logout-modal-title" style={{ fontSize: '1.1rem', fontWeight: 700, color: 'var(--pa-text-main)' }}>
          Confirm Logout
        </h2>
        <p style={{ marginTop: '8px', fontSize: '0.88rem', color: 'var(--pa-text-secondary)' }}>
          Sign out of the PashuArogya Veterinary Pharmacy session and clear local pharmacy view state?
        </p>
        <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', marginTop: '18px' }}>
          <button type="button" className="btn-secondary" onClick={onCancel}>
            Cancel
          </button>
          <button type="button" className="btn-primary" onClick={onConfirm}>
            Logout
          </button>
        </div>
      </div>
    </div>
  )
}
