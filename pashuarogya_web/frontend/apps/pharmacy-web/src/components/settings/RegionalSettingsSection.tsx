import { useState } from 'react'
import { isBackendConfigured } from '../../services/pharmacyApi'
import type { DataConnectionStatus } from '../../types/pharmacy'
import {
  CheckCircleIcon,
  ClockIcon,
  CloseIcon,
  GlobeIcon,
} from '../icons/PharmacyIcons'
import { ThemedSelect } from '../ThemedSelect'

interface RegionalSettingsSectionProps {
  connectionStatus: DataConnectionStatus
}

interface RegionalValues {
  language: 'en-IN' | 'mr-IN' | 'hi-IN'
  timeFormat: '12h' | '24h'
}

const DEFAULT_REGIONAL: RegionalValues = {
  language: 'en-IN',
  timeFormat: '12h',
}

export function RegionalSettingsSection({
  connectionStatus,
}: RegionalSettingsSectionProps) {
  const [saved, setSaved] = useState<RegionalValues>(DEFAULT_REGIONAL)
  const [draft, setDraft] = useState<RegionalValues>(DEFAULT_REGIONAL)
  const [toast, setToast] = useState<string | null>(null)

  const isDirty =
    saved.language !== draft.language || saved.timeFormat !== draft.timeFormat

  const sampleDate = new Date('2026-11-12T17:45:00+05:30')
  const sampleFormattedTime = sampleDate.toLocaleString(draft.language, {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: draft.timeFormat === '12h',
  })

  function handleSave() {
    setSaved(draft)
    setToast(
      isBackendConfigured()
        ? 'Regional preferences updated for this session (backend preference sync pending).'
        : connectionStatus === 'demo'
          ? 'Language & regional preferences saved in demo session.'
          : 'Regional preferences updated.',
    )
  }

  return (
    <section className="dash-card" aria-labelledby="regional-settings-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <GlobeIcon size={18} />
          </span>
          <h2 id="regional-settings-heading" className="dash-card-title">
            Language &amp; Regional
          </h2>
        </div>
      </div>

      {toast && (
        <div className="toast-feedback" style={{ marginBottom: '16px' }} role="status">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CheckCircleIcon size={17} />
            <span>{toast}</span>
          </div>
          <button
            type="button"
            onClick={() => setToast(null)}
            aria-label="Dismiss"
            style={{ color: 'inherit', padding: '2px 6px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      <div className="form-grid">
        <div className="form-field">
          <label className="form-label" htmlFor="reg-language">
            Display Language
          </label>
          <ThemedSelect<RegionalValues['language']>
            id="reg-language"
            ariaLabel="Display Language"
            value={draft.language}
            leadingIcon={<GlobeIcon size={14} />}
            options={[
              { value: 'en-IN', label: 'English (India)', icon: <GlobeIcon size={14} /> },
              { value: 'mr-IN', label: 'Marathi (मराठी)', icon: <GlobeIcon size={14} /> },
              { value: 'hi-IN', label: 'Hindi (हिन्दी)', icon: <GlobeIcon size={14} /> },
            ]}
            onChange={(val) => setDraft((p) => ({ ...p, language: val }))}
          />
        </div>

        <div className="form-field">
          <label className="form-label" htmlFor="reg-time-format">
            Time Format
          </label>
          <ThemedSelect<RegionalValues['timeFormat']>
            id="reg-time-format"
            ariaLabel="Time Format"
            value={draft.timeFormat}
            leadingIcon={<ClockIcon size={14} />}
            options={[
              { value: '12h', label: '12-hour (AM / PM)', icon: <ClockIcon size={14} /> },
              { value: '24h', label: '24-hour (00:00 – 23:59)', icon: <ClockIcon size={14} /> },
            ]}
            onChange={(val) => setDraft((p) => ({ ...p, timeFormat: val }))}
          />
        </div>
      </div>

      <div className="med-detail-spec-card" style={{ marginTop: '14px' }}>
        <span className="med-detail-spec-icon" aria-hidden="true">
          <ClockIcon size={16} />
        </span>
        <div>
          <div className="med-detail-spec-label">Live Timestamp Preview</div>
          <div className="med-detail-spec-value">{sampleFormattedTime}</div>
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
          disabled={!isDirty}
          onClick={() => {
            setDraft(saved)
            setToast(null)
          }}
        >
          Reset
        </button>
        <button
          type="button"
          className="btn-primary"
          disabled={!isDirty}
          onClick={handleSave}
        >
          Save Preferences
        </button>
      </div>
    </section>
  )
}
