import { MOCK_PHARMACY_DASHBOARD_DATA } from '../data/mockDashboardData'
import type { PharmacyAuthSession } from '../types/auth'
import type {
  DataConnectionStatus,
  PharmacyDashboardPayload,
} from '../types/pharmacy'

export interface DashboardFetchResult {
  status: Exclude<DataConnectionStatus, 'loading'>
  data: PharmacyDashboardPayload
  errorMessage: string | null
}

const EMPTY_PAYLOAD: PharmacyDashboardPayload = {
  profile: null,
  summary: {
    totalMedicines: null,
    inStockCount: null,
    lowStockCount: null,
    outOfStockCount: null,
    unknownStockCount: null,
    farmerInquiriesCount: null,
  },
  recentUpdates: [],
  recentInquiries: [],
  prescriptions: [],
  dispensingHistory: [],
  sales: [],
  medicines: [],
  notifications: [],
  lastUpdatedAt: null,
}

function buildRegisteredStorePayload(
  session: PharmacyAuthSession,
): PharmacyDashboardPayload {
  const nowLabel = new Date().toLocaleString('en-IN', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
    hour12: true,
  })

  return {
    profile: session.profile,
    summary: {
      totalMedicines: 0,
      inStockCount: 0,
      lowStockCount: 0,
      outOfStockCount: 0,
      unknownStockCount: 0,
      farmerInquiriesCount: 0,
    },
    recentUpdates: [],
    recentInquiries: [],
    prescriptions: [],
    dispensingHistory: [],
    sales: [],
    medicines: [],
    notifications: [
      {
        id: `notif-welcome-${session.userId}`,
        title: `${session.profile.pharmacyName} Verified`,
        message:
          'Your pharmacy profile and regulatory documents are verified. Add medicines to make stock discoverable to nearby farmers.',
        createdAt: nowLabel,
        read: false,
        category: 'verification',
        targetRoute: 'medicines',
      },
    ],
    lastUpdatedAt: new Date().toISOString(),
  }
}

/**
 * Retrieves the authoritative pharmacy dashboard state when a backend API base URL
 * is configured. Explicitly scopes local demo sessions to the signed-in pharmacy account.
 */
export async function fetchPharmacyDashboardState(
  signal?: AbortSignal,
  session?: PharmacyAuthSession | null,
): Promise<DashboardFetchResult> {
  const apiBaseUrl = import.meta.env.VITE_API_BASE_URL?.trim()

  if (!apiBaseUrl) {
    if (!session) {
      return {
        status: 'demo',
        data: EMPTY_PAYLOAD,
        errorMessage: null,
      }
    }

    if (session.userId === 'demo-pharmacy-001') {
      return {
        status: 'demo',
        data: {
          ...MOCK_PHARMACY_DASHBOARD_DATA,
          profile: session.profile,
        },
        errorMessage: null,
      }
    }

    return {
      status: 'demo',
      data: buildRegisteredStorePayload(session),
      errorMessage: null,
    }
  }

  try {
    const normalizedBase = apiBaseUrl.replace(/\/+$/, '')
    const response = await fetch(`${normalizedBase}/api/pharmacy/dashboard`, {
      method: 'GET',
      headers: {
        Accept: 'application/json',
      },
      credentials: 'include',
      signal,
    })

    if (!response.ok) {
      return {
        status: 'error',
        data: EMPTY_PAYLOAD,
        errorMessage: `Unable to load pharmacy dashboard (HTTP ${response.status}).`,
      }
    }

    const payload = (await response.json()) as PharmacyDashboardPayload
    return {
      status: 'ready',
      data: payload,
      errorMessage: null,
    }
  } catch (error) {
    if (error instanceof DOMException && error.name === 'AbortError') {
      throw error
    }
    return {
      status: 'error',
      data: EMPTY_PAYLOAD,
      errorMessage:
        'Could not reach the pharmacy backend service. Verify server connectivity and retry.',
    }
  }
}

export function isBackendConfigured(): boolean {
  return Boolean(import.meta.env.VITE_API_BASE_URL?.trim())
}

