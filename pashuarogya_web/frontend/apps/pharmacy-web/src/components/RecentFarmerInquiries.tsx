import { useMemo } from 'react'
import type {
  DataConnectionStatus,
  FarmerInquiryRecord,
  MedicineRecord,
} from '../types/pharmacy'
import { ArrowRightIcon, ChatRequestIcon } from './icons/PharmacyIcons'
import { MedicineArtwork } from './MedicineArtwork'
import { InquiryStatusChip } from './StatusChip'

interface RecentFarmerInquiriesProps {
  inquiries: FarmerInquiryRecord[]
  medicines?: MedicineRecord[]
  connectionStatus: DataConnectionStatus
  onViewAll: () => void
}

export function RecentFarmerInquiries({
  inquiries,
  medicines = [],
  connectionStatus,
  onViewAll,
}: RecentFarmerInquiriesProps) {
  const showStatusColumn =
    inquiries.length === 0 || inquiries.some((item) => item.status !== undefined)

  const medicineLookup = useMemo(() => {
    const map = new Map<string, MedicineRecord>()
    medicines.forEach((med) => {
      map.set(med.medicineName.trim().toLowerCase(), med)
    })
    return map
  }, [medicines])

  return (
    <section className="dash-card" aria-labelledby="recent-inquiries-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <ChatRequestIcon size={18} />
          </span>
          <h2 id="recent-inquiries-heading" className="dash-card-title">
            Recent Farmer Inquiries
          </h2>
        </div>

        <button type="button" className="dash-card-link" onClick={onViewAll}>
          <span>View All</span>
          <ArrowRightIcon size={14} />
        </button>
      </div>

      {connectionStatus === 'loading' ? (
        <div className="table-empty-state" role="status">
          <div className="table-empty-title">Loading farmer inquiries…</div>
          <div>Checking recent availability inquiries from the Farmer mobile app.</div>
        </div>
      ) : inquiries.length === 0 ? (
        <div className="table-empty-state">
          <div className="table-empty-title">No recent farmer inquiries</div>
          <div>
            {connectionStatus === 'ready'
              ? 'Farmer medicine availability inquiries will appear here when received.'
              : 'Backend API is not connected yet. Farmer availability inquiries will display once connected.'}
          </div>
        </div>
      ) : (
        <div className="table-scroll">
          <table className="pharmacy-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Medicine</th>
                <th>Received</th>
                {showStatusColumn && <th>Status</th>}
              </tr>
            </thead>
            <tbody>
              {inquiries.slice(0, 5).map((row) => {
                const matchedMed = medicineLookup.get(row.medicineName.trim().toLowerCase())
                return (
                  <tr key={row.inquiryId}>
                    <td style={{ fontWeight: 700, color: 'var(--pa-primary-ink)', whiteSpace: 'nowrap' }}>
                      {row.inquiryId}
                    </td>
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
                    <td style={{ color: 'var(--pa-text-secondary)', whiteSpace: 'nowrap', fontSize: '0.8rem' }}>
                      {row.receivedOn}
                    </td>
                    {showStatusColumn && (
                      <td>
                        {row.status ? (
                          <InquiryStatusChip status={row.status} />
                        ) : (
                          <span style={{ color: 'var(--pa-text-muted)' }}>—</span>
                        )}
                      </td>
                    )}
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
