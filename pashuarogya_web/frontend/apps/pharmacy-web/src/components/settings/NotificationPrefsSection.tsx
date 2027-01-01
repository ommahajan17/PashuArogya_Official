import { useState, type ReactNode } from 'react'
import { isBackendConfigured } from '../../services/pharmacyApi'
import type { DataConnectionStatus, PharmacyRoute } from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  ArrowRightIcon,
  BellIcon,
  ChatRequestIcon,
  CheckCircleIcon,
  CloseIcon,
  InventoryBoxIcon,
  PillIcon,
  ShieldCheckIcon,
} from '../icons/PharmacyIcons'

export interface NotificationPreferenceState {
  farmerRequests: boolean
  medicineUpdates: boolean
  inventoryAlerts: boolean
  systemAlerts: boolean
}

const DEFAULT_PREFERENCES: NotificationPreferenceState = {
  farmerRequests: true,
  medicineUpdates: true,
  inventoryAlerts: true,
  systemAlerts: true,
}

interface NotificationPrefsSectionProps {
  connectionStatus: DataConnectionStatus
  onNavigate: (route: PharmacyRoute) => void
}

const PREFERENCE_ITEMS: Array<{
  key: keyof NotificationPreferenceState
  title: string
  desc: string
  icon: ReactNode
}> = [
  {
    key: 'farmerRequests',
    title: 'Farmer Inquiries',
    desc: 'Medicine availability requests from farmers',
    icon: <ChatRequestIcon size={16} />,
  },
  {
    key: 'inventoryAlerts',
    title: 'Inventory & Low-Stock Alerts',
    desc: 'Alerts when items enter Low Stock or Out of Stock',
    icon: <InventoryBoxIcon size={16} />,
  },
  {
    key: 'medicineUpdates',
    title: 'Medicine Catalogue Updates',
    desc: 'Changes to active medicine listings',
    icon: <PillIcon size={16} />,
  },
  {
    key: 'systemAlerts',
    title: 'System & Verification Notices',
    desc: 'Account verification and portal status alerts',
    icon: <ShieldCheckIcon size={16} />,
  },
]

export function NotificationPrefsSection({
  connectionStatus,
  onNavigate,
}: NotificationPrefsSectionProps) {
  const [savedPrefs, setSavedPrefs] =
    useState<NotificationPreferenceState>(DEFAULT_PREFERENCES)
  const [draftPrefs, setDraftPrefs] =
    useState<NotificationPreferenceState>(DEFAULT_PREFERENCES)
  const [feedback, setFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)

  const isDirty =
    savedPrefs.farmerRequests !== draftPrefs.farmerRequests ||
    savedPrefs.medicineUpdates !== draftPrefs.medicineUpdates ||
    savedPrefs.inventoryAlerts !== draftPrefs.inventoryAlerts ||
    savedPrefs.systemAlerts !== draftPrefs.systemAlerts

  function handleSave() {
    if (isBackendConfigured()) {
      setFeedback({
        type: 'error',
        message:
          'Notification preference persistence endpoint is not yet connected on the backend service.',
      })
      return
    }

    setSavedPrefs(draftPrefs)
    setFeedback({
      type: 'success',
      message:
        connectionStatus === 'demo'
          ? 'Notification preferences saved in local demo session.'
          : 'Notification preferences updated locally.',
    })
  }

  function handleReset() {
    setDraftPrefs(savedPrefs)
    setFeedback(null)
  }

  return (
    <section className="dash-card" aria-labelledby="notif-prefs-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <BellIcon size={18} />
          </span>
          <h2 id="notif-prefs-heading" className="dash-card-title">
            Notification Preferences
          </h2>
        </div>

        <button
          type="button"
          className="dash-card-link"
          onClick={() => onNavigate('notifications')}
        >
          <span>View Notifications</span>
          <ArrowRightIcon size={14} />
        </button>
      </div>

      {feedback && (
        <div
          className={`toast-feedback ${
            feedback.type === 'error' ? 'toast-feedback--error' : ''
          }`}
          style={{ marginBottom: '16px' }}
          role={feedback.type === 'error' ? 'alert' : 'status'}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {feedback.type === 'error' ? (
              <AlertTriangleIcon size={17} />
            ) : (
              <CheckCircleIcon size={17} />
            )}
            <span>{feedback.message}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedback(null)}
            aria-label="Dismiss feedback"
            style={{ color: 'inherit', padding: '2px 6px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      <div className="settings-toggle-list">
        {PREFERENCE_ITEMS.map((item) => {
          const isOn = draftPrefs[item.key]
          return (
            <button
              key={item.key}
              type="button"
              role="switch"
              aria-checked={isOn}
              className="settings-toggle-row"
              style={{ width: '100%', textAlign: 'left', cursor: 'pointer' }}
              onClick={() =>
                setDraftPrefs((p) => ({ ...p, [item.key]: !p[item.key] }))
              }
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px', minWidth: 0 }}>
                <span className="med-detail-spec-icon" aria-hidden="true">
                  {item.icon}
                </span>
                <div>
                  <div style={{ fontWeight: 700, fontSize: '0.9rem', color: 'var(--pa-text-main)' }}>
                    {item.title}
                  </div>
                  <div style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
                    {item.desc}
                  </div>
                </div>
              </div>
              <span
                className={`settings-switch-track ${isOn ? 'is-on' : ''}`}
                aria-hidden="true"
              >
                <span className="settings-switch-thumb" />
              </span>
            </button>
          )
        })}

        <div className="settings-toggle-row is-disabled">
          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <span className="med-detail-spec-icon" aria-hidden="true">
              <BellIcon size={16} />
            </span>
            <div>
              <div style={{ fontWeight: 700, fontSize: '0.9rem', color: 'var(--pa-text-main)' }}>
                Push (FCM) &amp; Email Delivery
              </div>
              <div style={{ fontSize: '0.78rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
                External alert channels
              </div>
            </div>
          </div>
          <span className="status-chip status-chip--unknown">
            <span>Pending Backend</span>
          </span>
        </div>
      </div>

      <div
        style={{
          marginTop: '18px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'flex-end',
          gap: '10px',
        }}
      >
        <button
          type="button"
          className="btn-secondary"
          onClick={handleReset}
          disabled={!isDirty}
        >
          Reset
        </button>
        <button
          type="button"
          className="btn-primary"
          onClick={handleSave}
          disabled={!isDirty}
        >
          Save Preferences
        </button>
      </div>
    </section>
  )
}
