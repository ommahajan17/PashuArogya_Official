import { useMemo } from 'react'
import type {
  DataConnectionStatus,
  MedicineRecord,
  MedicineUpdateRecord,
} from '../types/pharmacy'
import { ArrowRightIcon, ClockIcon } from './icons/PharmacyIcons'
import { MedicineArtwork } from './MedicineArtwork'
import { AvailabilityChip } from './StatusChip'

interface RecentMedicineUpdatesProps {
  updates: MedicineUpdateRecord[]
  medicines?: MedicineRecord[]
  connectionStatus: DataConnectionStatus
  onViewAll: () => void
}

export function RecentMedicineUpdates({
  updates,
  medicines = [],
  connectionStatus,
  onViewAll,
}: RecentMedicineUpdatesProps) {
  const showPreviousColumn =
    updates.length === 0 || updates.some((item) => item.previousStatus !== undefined)

  const medicineLookup = useMemo(() => {
    const map = new Map<string, MedicineRecord>()
    medicines.forEach((med) => {
      map.set(med.medicineName.trim().toLowerCase(), med)
    })
    return map
  }, [medicines])

  return (
    <section className="dash-card" aria-labelledby="recent-updates-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <ClockIcon size={18} />
          </span>
          <h2 id="recent-updates-heading" className="dash-card-title">
            Recent Medicine Updates
          </h2>
        </div>

        <button type="button" className="dash-card-link" onClick={onViewAll}>
          <span>View All</span>
          <ArrowRightIcon size={14} />
        </button>
      </div>

      {connectionStatus === 'loading' ? (
        <div className="table-empty-state" role="status">
          <div className="table-empty-title">Loading recent medicine updates…</div>
          <div>Fetching authoritative stock update history from the backend.</div>
        </div>
      ) : updates.length === 0 ? (
        <div className="table-empty-state">
          <div className="table-empty-title">No recent medicine updates</div>
          <div>
            {connectionStatus === 'ready'
              ? 'Stock status changes recorded by your pharmacy will appear here.'
              : 'Backend API is not connected yet. Real medicine availability updates will display once connected.'}
          </div>
        </div>
      ) : (
        <div className="table-scroll">
          <table className="pharmacy-table">
            <thead>
              <tr>
                <th>Medicine</th>
                {showPreviousColumn && <th>Previous</th>}
                <th>Current</th>
                <th>Updated</th>
              </tr>
            </thead>
            <tbody>
              {updates.slice(0, 5).map((row) => {
                const matchedMed = medicineLookup.get(row.medicineName.trim().toLowerCase())
                return (
                  <tr key={row.id}>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                        <div className="dash-table-thumb">
                          <MedicineArtwork
                            form={matchedMed?.form || ''}
                            medicineName={row.medicineName}
                            imageUrl={matchedMed?.imageUrl}
                            size={30}
                          />
                        </div>
                        <span style={{ fontWeight: 600 }}>{row.medicineName}</span>
                      </div>
                    </td>
                    {showPreviousColumn && (
                      <td>
                        {row.previousStatus ? (
                          <AvailabilityChip status={row.previousStatus} />
                        ) : (
                          <span style={{ color: 'var(--pa-text-muted)' }}>—</span>
                        )}
                      </td>
                    )}
                    <td>
                      <AvailabilityChip status={row.currentStatus} />
                    </td>
                    <td style={{ color: 'var(--pa-text-secondary)', whiteSpace: 'nowrap', fontSize: '0.8rem' }}>
                      {row.updatedOn}
                    </td>
                  </tr>
                )
              })}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
