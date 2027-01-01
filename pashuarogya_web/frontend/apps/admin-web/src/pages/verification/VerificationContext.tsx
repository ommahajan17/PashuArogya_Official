import { useCallback, useMemo, useState, type ReactNode } from 'react'
import {
  INITIAL_VERIFICATION_REQUESTS,
  type VerificationRequestRecord,
  type VerificationTabId,
} from './verificationData'
import {
  isPendingVerificationStatus,
  VerificationContext,
  type VerificationContextValue,
  type VerificationStatusUpdatePayload,
} from './verificationStore'

export function VerificationProvider({ children }: { children: ReactNode }) {
  const [requests, setRequests] = useState<readonly VerificationRequestRecord[]>(
    () => INITIAL_VERIFICATION_REQUESTS
  )

  const updateRequestStatus = useCallback(
    ({
      id,
      nextStatus,
      note,
      rejectionReason,
      requestedDocuments,
    }: VerificationStatusUpdatePayload): string | null => {
      const timestamp = new Date().toLocaleTimeString([], {
        hour: '2-digit',
        minute: '2-digit',
      })

      let updatedApplicant: string | null = null
      setRequests((prev) =>
        prev.map((item) => {
          if (item.id !== id) {
            return item
          }
          updatedApplicant = item.applicantName
          return {
            ...item,
            status: nextStatus,
            rejectionReason:
              nextStatus === 'Rejected' ? rejectionReason : undefined,
            requestedDocuments:
              nextStatus === 'More Info Requested'
                ? requestedDocuments
                : undefined,
            documents: item.documents.map((doc) => ({
              ...doc,
              status:
                nextStatus === 'Verified'
                  ? 'Checked'
                  : nextStatus === 'Rejected'
                    ? 'Needs Re-upload'
                    : doc.status,
            })),
            history: [
              {
                id: `HIS-${Date.now()}`,
                timestamp: `Today, ${timestamp}`,
                actor: 'Platform Admin (Local Session)',
                status: nextStatus,
                note,
              },
              ...item.history,
            ],
          }
        })
      )
      return updatedApplicant
    },
    []
  )

  const { pendingCountsByCategory, totalCountsByCategory, totalPendingCount } =
    useMemo(() => {
      const pending: Record<VerificationTabId, number> = {
        veterinarians: 0,
        goshalas: 0,
      }
      const total: Record<VerificationTabId, number> = {
        veterinarians: 0,
        goshalas: 0,
      }

      for (const item of requests) {
        total[item.category] += 1
        if (isPendingVerificationStatus(item.status)) {
          pending[item.category] += 1
        }
      }

      return {
        pendingCountsByCategory: pending,
        totalCountsByCategory: total,
        totalPendingCount: pending.veterinarians + pending.goshalas,
      }
    }, [requests])

  const value = useMemo<VerificationContextValue>(
    () => ({
      requests,
      pendingCountsByCategory,
      totalCountsByCategory,
      totalPendingCount,
      updateRequestStatus,
    }),
    [
      requests,
      pendingCountsByCategory,
      totalCountsByCategory,
      totalPendingCount,
      updateRequestStatus,
    ]
  )

  return (
    <VerificationContext.Provider value={value}>
      {children}
    </VerificationContext.Provider>
  )
}
