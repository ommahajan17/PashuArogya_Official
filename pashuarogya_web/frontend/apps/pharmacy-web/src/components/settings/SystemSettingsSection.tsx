import type { DataConnectionStatus, PharmacyRoute } from '../../types/pharmacy'
import {
  ArrowRightIcon,
  ClockIcon,
  GlobeIcon,
  HelpCircleIcon,
  RefreshIcon,
  SettingsGearIcon,
  ShieldCheckIcon,
} from '../icons/PharmacyIcons'

interface SystemSettingsSectionProps {
  connectionStatus: DataConnectionStatus
  onRefresh?: () => void
  onNavigate: (route: PharmacyRoute) => void
}

export function SystemSettingsSection({
  connectionStatus,
  onRefresh,
  onNavigate,
}: SystemSettingsSectionProps) {
  return (
    <section className="dash-card" aria-labelledby="system-settings-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <SettingsGearIcon size={18} />
          </span>
          <h2 id="system-settings-heading" className="dash-card-title">
            System &amp; Sync
          </h2>
        </div>

        {onRefresh && (
          <button type="button" className="btn-secondary" style={{ height: '34px', fontSize: '0.82rem', padding: '0 12px' }} onClick={onRefresh}>
            <RefreshIcon size={14} />
            <span>Sync Now</span>
          </button>
        )}
      </div>

      <div className="med-detail-specs" style={{ marginTop: 0 }}>
        <div className="med-detail-spec-card">
          <span className="med-detail-spec-icon" aria-hidden="true">
            <GlobeIcon size={16} />
          </span>
          <div>
            <div className="med-detail-spec-label">Backend API</div>
            <div className="med-detail-spec-value">
              {connectionStatus === 'ready'
                ? 'Connected'
                : 'Demo Session'}
            </div>
          </div>
        </div>

        <div className="med-detail-spec-card">
          <span className="med-detail-spec-icon" aria-hidden="true">
            <ShieldCheckIcon size={16} />
          </span>
          <div>
            <div className="med-detail-spec-label">Auth Boundary</div>
            <div className="med-detail-spec-value">Firebase ID + RBAC</div>
          </div>
        </div>

        <div className="med-detail-spec-card">
          <span className="med-detail-spec-icon" aria-hidden="true">
            <ClockIcon size={16} />
          </span>
          <div>
            <div className="med-detail-spec-label">Stock Authority</div>
            <div className="med-detail-spec-value">Authoritative Server Time</div>
          </div>
        </div>

        <button
          type="button"
          className="med-detail-spec-card"
          style={{ textAlign: 'left', cursor: 'pointer' }}
          onClick={() => onNavigate('help-support')}
        >
          <span className="med-detail-spec-icon" aria-hidden="true">
            <HelpCircleIcon size={16} />
          </span>
          <div style={{ flex: 1 }}>
            <div className="med-detail-spec-label">Support</div>
            <div className="med-detail-spec-value" style={{ display: 'flex', alignItems: 'center', gap: '4px', color: 'var(--pa-primary-ink)' }}>
              <span>Open Help &amp; Support</span>
              <ArrowRightIcon size={13} />
            </div>
          </div>
        </button>
      </div>
    </section>
  )
}
