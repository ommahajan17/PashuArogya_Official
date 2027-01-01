import type { DayOfWeek, WeeklyOperatingDay } from '../../types/pharmacy'
import { ClockIcon, CopyIcon } from '../icons/PharmacyIcons'

interface WeeklyHoursSectionProps {
  schedule: WeeklyOperatingDay[]
  dayErrors: Partial<Record<DayOfWeek, string>>
  onUpdateDay: (day: DayOfWeek, patch: Partial<WeeklyOperatingDay>) => void
  onCopyMondayToWeekdays: () => void
}

export function WeeklyHoursSection({
  schedule,
  dayErrors,
  onUpdateDay,
  onCopyMondayToWeekdays,
}: WeeklyHoursSectionProps) {
  const monday = schedule.find((d) => d.day === 'Monday')
  const canCopyMonday =
    Boolean(monday) &&
    !monday?.isClosed &&
    Boolean(monday?.openTime) &&
    Boolean(monday?.closeTime) &&
    (monday?.closeTime ?? '') > (monday?.openTime ?? '')

  return (
    <section className="dash-card" aria-labelledby="weekly-hours-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <ClockIcon size={18} />
          </span>
          <h2 id="weekly-hours-heading" className="dash-card-title">
            Weekly Operating Hours
          </h2>
        </div>

        <button
          type="button"
          className="btn-secondary"
          onClick={onCopyMondayToWeekdays}
          disabled={!canCopyMonday}
          style={{ fontSize: '0.8rem', padding: '7px 12px' }}
        >
          <CopyIcon size={14} />
          <span>Copy Monday to Mon–Sat</span>
        </button>
      </div>

      <div className="schedule-list">
        {schedule.map((item) => {
          const error = dayErrors[item.day]
          return (
            <div
              key={item.day}
              className={`schedule-row ${item.isClosed ? 'is-closed' : ''}`}
            >
              <div className="schedule-day-name">{item.day}</div>

              <label className="schedule-toggle">
                <input
                  type="checkbox"
                  checked={item.isClosed}
                  onChange={(e) =>
                    onUpdateDay(item.day, { isClosed: e.target.checked })
                  }
                  style={{ width: 16, height: 16, accentColor: '#1b4332' }}
                />
                <span>{item.isClosed ? 'Closed' : 'Open'}</span>
              </label>

              <div className="schedule-times">
                {item.isClosed ? (
                  <span className="status-chip status-chip--unknown">
                    <span>Closed</span>
                  </span>
                ) : (
                  <>
                    <input
                      id={`open-${item.day}`}
                      aria-label={`${item.day} opening time`}
                      type="time"
                      className="form-input"
                      value={item.openTime}
                      onChange={(e) =>
                        onUpdateDay(item.day, { openTime: e.target.value })
                      }
                      style={{ height: '36px', width: '132px' }}
                    />

                    <span style={{ color: 'var(--pa-text-muted)', fontWeight: 600 }}>to</span>

                    <input
                      id={`close-${item.day}`}
                      aria-label={`${item.day} closing time`}
                      type="time"
                      className="form-input"
                      value={item.closeTime}
                      onChange={(e) =>
                        onUpdateDay(item.day, { closeTime: e.target.value })
                      }
                      style={{ height: '36px', width: '132px' }}
                    />
                  </>
                )}

                {error && <span className="form-error">{error}</span>}
              </div>
            </div>
          )
        })}
      </div>
    </section>
  )
}
