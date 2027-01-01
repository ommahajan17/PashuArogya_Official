import type { PharmacyTemporaryClosure } from '../../types/pharmacy'
import { CalendarClockIcon } from '../icons/PharmacyIcons'

export type TemporaryClosureErrors = Partial<Record<'reason' | 'reopenDate', string>>

interface TemporaryAvailabilitySectionProps {
  value: PharmacyTemporaryClosure
  errors: TemporaryClosureErrors
  onChange: (patch: Partial<PharmacyTemporaryClosure>) => void
}

export function TemporaryAvailabilitySection({
  value,
  errors,
  onChange,
}: TemporaryAvailabilitySectionProps) {
  return (
    <section className="dash-card" aria-labelledby="temp-availability-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <CalendarClockIcon size={18} />
          </span>
          <h2 id="temp-availability-heading" className="dash-card-title">
            Temporary Closure
          </h2>
        </div>

        <span
          className={`status-chip ${
            value.isTemporarilyClosed
              ? 'status-chip--lowstock'
              : 'status-chip--instock'
          }`}
        >
          <span>
            {value.isTemporarilyClosed
              ? 'Temporarily Closed'
              : 'Regular Schedule'}
          </span>
        </span>
      </div>

      <label
        htmlFor="temp-closure-toggle"
        className={`closure-toggle-box ${value.isTemporarilyClosed ? 'is-active' : ''}`}
      >
        <input
          id="temp-closure-toggle"
          type="checkbox"
          checked={value.isTemporarilyClosed}
          onChange={(e) =>
            onChange({
              isTemporarilyClosed: e.target.checked,
              reason: e.target.checked ? value.reason : '',
              reopenDate: e.target.checked ? value.reopenDate : '',
            })
          }
          style={{ width: 17, height: 17, marginTop: '2px', accentColor: '#1b4332' }}
        />
        <div>
          <div style={{ fontWeight: 700, fontSize: '0.9rem', color: 'var(--pa-text-main)' }}>
            Mark pharmacy temporarily closed
          </div>
          <div style={{ fontSize: '0.8rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
            Overrides weekly hours temporarily without modifying them.
          </div>
        </div>
      </label>

      {value.isTemporarilyClosed && (
        <div className="form-grid" style={{ marginTop: '14px' }}>
          <div className="form-field">
            <label htmlFor="temp-closure-reason" className="form-label">
              Reason <span style={{ color: '#b91c1c' }}>*</span>
            </label>
            <input
              id="temp-closure-reason"
              type="text"
              className="form-input"
              value={value.reason ?? ''}
              onChange={(e) => onChange({ reason: e.target.value })}
              placeholder="e.g. Festival holiday"
            />
            {errors.reason && <span className="form-error">{errors.reason}</span>}
          </div>

          <div className="form-field">
            <label htmlFor="temp-reopen-date" className="form-label">
              Expected Reopen Date
            </label>
            <input
              id="temp-reopen-date"
              type="date"
              className="form-input"
              value={value.reopenDate ?? ''}
              onChange={(e) => onChange({ reopenDate: e.target.value })}
            />
            {errors.reopenDate && (
              <span className="form-error">{errors.reopenDate}</span>
            )}
          </div>
        </div>
      )}
    </section>
  )
}
