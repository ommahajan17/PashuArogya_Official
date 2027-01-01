import { createContext, useContext } from 'react'
import type {
  VerificationRequestRecord,
  VerificationStatus,
  VerificationTabId,
} from './verificationData'

export interface VerificationStatusUpdatePayload {
  id: string
  nextStatus: VerificationStatus
  note: string
  rejectionReason?: string
  requestedDocuments?: readonly string[]
}

export interface VerificationContextValue {
  requests: readonly VerificationRequestRecord[]
  pendingCountsByCategory: Readonly<Record<VerificationTabId, number>>
  totalCountsByCategory: Readonly<Record<VerificationTabId, number>>
  totalPendingCount: number
  updateRequestStatus: (
    payload: VerificationStatusUpdatePayload
  ) => string | null
}

export const VerificationContext =
  createContext<VerificationContextValue | null>(null)

export function isPendingVerificationStatus(
  status: VerificationStatus
): boolean {
  return (
    status === 'Pending' ||
    status === 'Under Review' ||
    status === 'More Info Requested'
  )
}

export function useVerificationQueue(): VerificationContextValue {
  const ctx = useContext(VerificationContext)
  if (!ctx) {
    throw new Error(
      'useVerificationQueue must be used within a VerificationProvider'
    )
  }
  return ctx
}
