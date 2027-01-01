import { useCallback, useEffect, useState } from 'react'
import { PharmacyAuthPortal, type AuthMode } from './components/auth/PharmacyAuthPortal'
import { VerificationGateView } from './components/auth/VerificationGateView'
import { DashboardHeader } from './components/DashboardHeader'
import { DashboardAnalytics } from './components/DashboardAnalytics'
import { NotificationDrawerPanel } from './components/NotificationDrawerPanel'
import {
  AlertTriangleIcon,
  ChatRequestIcon,
  CheckCircleIcon,
  EditIcon,
  LeafWatermarkIcon,
  PackageCheckIcon,
  PillIcon,
  UsersWatermarkIcon,
} from './components/icons/PharmacyIcons'
import type { LocationHoursUpdateValues } from './components/location-hours/LocationHours'
import { PharmacyBanner } from './components/PharmacyBanner'
import type { PharmacyProfileUpdateValues } from './components/pharmacy-profile/PharmacyProfile'
import { PharmacySidebar } from './components/PharmacySidebar'
import {
  FarmerRequestsView,
  HelpSupportView,
  InventoryView,
  LogoutConfirmModal,
  MedicinesView,
  NotificationsView,
  PharmacyProfileView,
  PrescriptionsView,
  SalesView,
  SettingsView,
} from './components/PharmacySubpages'
import type { SettingsTab } from './components/settings/Settings'
import { PharmacyTopbar, type AppThemeMode } from './components/PharmacyTopbar'
import { QuickActions } from './components/QuickActions'
import { RecentFarmerInquiries } from './components/RecentFarmerInquiries'
import { RecentMedicineUpdates } from './components/RecentMedicineUpdates'
import { StatCard } from './components/StatCard'
import { StockOverview } from './components/StockOverview'
import { fetchPharmacyDashboardState, isBackendConfigured } from './services/pharmacyApi'
import {
  isAuthorizedPharmacyRole,
  replaceVerifiedDocumentInSession,
  restorePharmacySession,
  signOutPharmacyAccount,
  updateDemoAccountCredentials,
} from './services/pharmacyAuthService'
import {
  findMatchingStoreMedicine,
  getInquiryItems,
  syncAutoRespondingInquiries,
} from './utils/inquiryAvailability'
import { getMedicinePricing } from './utils/medicineFormat'
import { syncAutoRespondingPrescriptions } from './utils/prescriptionAvailability'
import type { PharmacyAuthSession, VerifiedDocumentRecord } from './types/auth'
import type {
  AvailabilityStatus,
  DataConnectionStatus,
  InquiryFulfillmentUpdate,
  InquiryStatus,
  MedicineRecord,
  MedicineUpdateRecord,
  PharmacyDashboardPayload,
  PharmacyRoute,
  PrescribedMedicineItem,
  PrescriptionStatus,
  SaleLineItem,
  SaleRecord,
  VerificationStatus,
} from './types/pharmacy'

const ROUTE_META: Record<
  PharmacyRoute,
  { title: string; breadcrumb: string; subtitle: string }
> = {
  dashboard: {
    title: 'Dashboard',
    breadcrumb: 'Dashboard',
    subtitle:
      'Monitor your veterinary medicine catalogue, availability updates, and farmer availability inquiries.',
  },
  medicines: {
    title: 'Medicines',
    breadcrumb: 'Medicines',
    subtitle: 'Manage veterinary medicine catalogue listings and search available items.',
  },
  inventory: {
    title: 'Inventory',
    breadcrumb: 'Inventory',
    subtitle:
      'Keep stock availability (IN_STOCK, LOW_STOCK, OUT_OF_STOCK, UNKNOWN) accurate for nearby farmers.',
  },
  'farmer-requests': {
    title: 'Farmer Requests',
    breadcrumb: 'Farmer Requests',
    subtitle: 'Review incoming farmer medicine availability inquiries from the mobile app.',
  },
  prescriptions: {
    title: 'Vet Prescriptions',
    breadcrumb: 'Vet Prescriptions',
    subtitle: 'Check prescribed medicine stock availability and reply directly to farmers and veterinarians.',
  },
  sales: {
    title: 'Sales',
    breadcrumb: 'Sales',
    subtitle: 'Track completed revenue, medicine discounts, and sales from Vet Prescriptions and Farmer Requests.',
  },
  'pharmacy-profile': {
    title: 'Pharmacy Profile',
    breadcrumb: 'Pharmacy Profile',
    subtitle: 'Review your organization profile, contact details, and admin verification state.',
  },
  'location-hours': {
    title: 'Location & Hours',
    breadcrumb: 'Location & Hours',
    subtitle: 'Manage premises location, operating hours, and emergency availability details.',
  },
  notifications: {
    title: 'Notifications',
    breadcrumb: 'Notifications',
    subtitle: 'Verification notices, availability reminders, and inquiry alerts.',
  },
  settings: {
    title: 'Settings',
    breadcrumb: 'Settings',
    subtitle: 'Review API connection status and pharmacy account security boundaries.',
  },
  'help-support': {
    title: 'Help & Support',
    breadcrumb: 'Help & Support',
    subtitle: 'Platform scope, availability definitions, and veterinary safety guidelines.',
  },
}

const INITIAL_DATA: PharmacyDashboardPayload = {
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

const THEME_STORAGE_KEY = 'pashuarogya_pharmacy_theme'

function getInitialTheme(): AppThemeMode {
  try {
    const saved = window.localStorage.getItem(THEME_STORAGE_KEY)
    if (saved === 'dark' || saved === 'light') return saved
  } catch {
    // ignore storage errors
  }
  return 'light'
}

function getInitialAuthMode(): AuthMode {
  try {
    const params = new URLSearchParams(window.location.search)
    if (params.get('mode')?.toLowerCase() === 'register') {
      return 'register'
    }
  } catch {
    // Ignore URL parse issues
  }
  return 'login'
}

export default function App() {
  const [theme, setTheme] = useState<AppThemeMode>(getInitialTheme)
  const [initialAuthMode] = useState<AuthMode>(getInitialAuthMode)
  const [authChecking, setAuthChecking] = useState(true)
  const [authSession, setAuthSession] = useState<PharmacyAuthSession | null>(null)
  const [activeRoute, setActiveRoute] = useState<PharmacyRoute>('dashboard')
  const [settingsTab, setSettingsTab] = useState<SettingsTab>('account')
  const [notificationsOpen, setNotificationsOpen] = useState(false)
  const [openAddMedicineOnNav, setOpenAddMedicineOnNav] = useState(false)
  const [sidebarOpen, setSidebarOpen] = useState(false)
  const [logoutModalOpen, setLogoutModalOpen] = useState(false)
  const [logoutNotice, setLogoutNotice] = useState<string | null>(null)
  const [searchQuery, setSearchQuery] = useState('')
  const [isEditingProfile, setIsEditingProfile] = useState(false)
  const [notificationFeedback, setNotificationFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)

  const [connectionStatus, setConnectionStatus] =
    useState<DataConnectionStatus>('loading')
  const [errorMessage, setErrorMessage] = useState<string | null>(null)
  const [payload, setPayload] = useState<PharmacyDashboardPayload>(INITIAL_DATA)

  const applyFetchResult = useCallback(
    (result: Awaited<ReturnType<typeof fetchPharmacyDashboardState>>) => {
      setPayload(result.data)
      setConnectionStatus(result.status)
      setErrorMessage(result.errorMessage)
    },
    [],
  )

  useEffect(() => {
    let active = true
    restorePharmacySession()
      .then((session) => {
        if (active) {
          setAuthSession(session)
          setAuthChecking(false)
        }
      })
      .catch(() => {
        if (active) {
          setAuthSession(null)
          setAuthChecking(false)
        }
      })
    return () => {
      active = false
    }
  }, [])

  useEffect(() => {
    if (!authSession || authSession.verificationStatus !== 'VERIFIED') {
      return
    }
    const controller = new AbortController()
    fetchPharmacyDashboardState(controller.signal, authSession)
      .then((result) => {
        if (!controller.signal.aborted) {
          applyFetchResult(result)
        }
      })
      .catch((err: unknown) => {
        if (err instanceof DOMException && err.name === 'AbortError') return
        setConnectionStatus('error')
        setErrorMessage('Unexpected error while loading pharmacy dashboard.')
      })
    return () => controller.abort()
  }, [applyFetchResult, authSession])

  useEffect(() => {
    const meta = ROUTE_META[activeRoute]
    document.title = `${meta.title} | PashuArogya Veterinary Pharmacy`
  }, [activeRoute])

  useEffect(() => {
    document.documentElement.dataset.theme = theme
    document.documentElement.style.colorScheme = theme
    try {
      window.localStorage.setItem(THEME_STORAGE_KEY, theme)
    } catch {
      // ignore storage errors
    }
  }, [theme])

  function handleNavigate(
    route: PharmacyRoute,
    options?: { openAddForm?: boolean; settingsTab?: SettingsTab },
  ) {
    setOpenAddMedicineOnNav(Boolean(options?.openAddForm))
    setIsEditingProfile(false)
    setNotificationsOpen(false)
    setNotificationFeedback(null)
    if (route === 'location-hours') {
      setSettingsTab('location-hours')
      setActiveRoute('settings')
    } else {
      if (route === 'settings') {
        setSettingsTab(options?.settingsTab ?? 'account')
      }
      setActiveRoute(route)
    }
    setLogoutNotice(null)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function handleMarkNotificationRead(notificationId: string): {
    ok: boolean
    message: string
  } {
    if (isBackendConfigured()) {
      return {
        ok: false,
        message:
          'Notification read-status endpoint is not yet connected on the backend service.',
      }
    }

    setPayload((prev) => ({
      ...prev,
      notifications: prev.notifications.map((note) =>
        note.id === notificationId ? { ...note, read: true } : note,
      ),
    }))

    return {
      ok: true,
      message: 'Notification marked as read in demo session.',
    }
  }

  function handleMarkAllNotificationsRead() {
    if (isBackendConfigured()) {
      setNotificationFeedback({
        type: 'error',
        message:
          'Notification bulk mark-read endpoint is not yet connected on the backend service.',
      })
      return
    }

    setPayload((prev) => ({
      ...prev,
      notifications: prev.notifications.map((note) => ({ ...note, read: true })),
    }))
    setNotificationFeedback({
      type: 'success',
      message: 'All notifications marked as read in demo session.',
    })
  }

  async function handleSaveProfile(
    updates: PharmacyProfileUpdateValues,
  ): Promise<{ ok: boolean; message: string }> {
    if (isBackendConfigured()) {
      return {
        ok: false,
        message:
          'Profile update endpoint is not yet connected on the backend service. Server persistence is pending backend API implementation.',
      }
    }

    await new Promise((resolve) => setTimeout(resolve, 250))

    setPayload((prev) => {
      if (!prev.profile) return prev
      return {
        ...prev,
        lastUpdatedAt: new Date().toISOString(),
        profile: {
          ...prev.profile,
          ...updates,
        },
      }
    })

    return {
      ok: true,
      message: 'Pharmacy profile updated in local demo session.',
    }
  }

  async function handleSaveLocationHours(
    updates: LocationHoursUpdateValues,
  ): Promise<{ ok: boolean; message: string }> {
    if (isBackendConfigured()) {
      return {
        ok: false,
        message:
          'Location and operating hours endpoint is not yet connected on the backend service. Server persistence is pending backend API implementation.',
      }
    }

    await new Promise((resolve) => setTimeout(resolve, 250))

    setPayload((prev) => {
      if (!prev.profile) return prev
      return {
        ...prev,
        lastUpdatedAt: new Date().toISOString(),
        profile: {
          ...prev.profile,
          ...updates,
        },
      }
    })

    return {
      ok: true,
      message: 'Location and operating hours updated in local demo session.',
    }
  }

  function handleToggleStoreOpen(nextOpen: boolean) {
    if (isBackendConfigured()) {
      setNotificationFeedback({
        type: 'error',
        message:
          'Medical open/closed status sync endpoint is not yet connected on the backend service.',
      })
      return
    }

    setPayload((prev) => {
      if (!prev.profile) return prev
      return {
        ...prev,
        lastUpdatedAt: new Date().toISOString(),
        profile: {
          ...prev.profile,
          temporaryClosure: {
            isTemporarilyClosed: !nextOpen,
            reason: nextOpen ? '' : prev.profile.temporaryClosure?.reason || 'Marked closed via quick toggle',
            reopenDate: nextOpen ? '' : prev.profile.temporaryClosure?.reopenDate || '',
          },
        },
      }
    })
  }

  function handleRefresh() {
    setConnectionStatus('loading')
    void fetchPharmacyDashboardState(undefined, authSession)
      .then((result) => {
        applyFetchResult(result)
      })
      .catch(() => {
        setConnectionStatus('error')
        setErrorMessage('Unexpected error while refreshing pharmacy dashboard.')
      })
  }

  function handleSearchSubmit(query: string) {
    setSearchQuery(query)
    handleNavigate('medicines')
  }

  function handleAddMedicine(newMed: MedicineRecord) {
    setPayload((prev) => {
      const updatedList = [newMed, ...prev.medicines]
      const activeList = updatedList.filter((m) => !m.isArchived)
      const inStock = activeList.filter((m) => m.availabilityStatus === 'IN_STOCK').length
      const lowStock = activeList.filter((m) => m.availabilityStatus === 'LOW_STOCK').length
      const outOfStock = activeList.filter((m) => m.availabilityStatus === 'OUT_OF_STOCK').length
      const newUpdate: MedicineUpdateRecord = {
        id: `upd-${Date.now()}`,
        medicineName: newMed.medicineName,
        currentStatus: newMed.availabilityStatus,
        updatedOn: newMed.lastUpdated,
      }
      const syncResult = syncAutoRespondingInquiries(
        prev.recentInquiries,
        updatedList,
        newMed.lastUpdated,
      )
      const rxSyncResult = syncAutoRespondingPrescriptions(
        prev.prescriptions ?? [],
        updatedList,
        newMed.lastUpdated,
      )
      return {
        ...prev,
        medicines: updatedList,
        recentUpdates: [newUpdate, ...prev.recentUpdates],
        recentInquiries: syncResult.updatedInquiries,
        prescriptions: rxSyncResult.updatedPrescriptions,
        notifications: [
          ...syncResult.autoUpdatedNotifications,
          ...rxSyncResult.autoUpdatedNotifications,
          ...prev.notifications,
        ],
        summary: {
          ...prev.summary,
          totalMedicines: activeList.length,
          inStockCount: inStock,
          lowStockCount: lowStock,
          outOfStockCount: outOfStock,
        },
      }
    })
  }

  function handleEditMedicine(updatedMed: MedicineRecord) {
    setPayload((prev) => {
      const prevMed = prev.medicines.find((m) => m.id === updatedMed.id)
      const updatedList = prev.medicines.map((m) => (m.id === updatedMed.id ? updatedMed : m))
      const activeList = updatedList.filter((m) => !m.isArchived)
      const inStock = activeList.filter((m) => m.availabilityStatus === 'IN_STOCK').length
      const lowStock = activeList.filter((m) => m.availabilityStatus === 'LOW_STOCK').length
      const outOfStock = activeList.filter((m) => m.availabilityStatus === 'OUT_OF_STOCK').length
      const newUpdate: MedicineUpdateRecord = {
        id: `upd-${Date.now()}`,
        medicineName: updatedMed.medicineName,
        previousStatus: prevMed?.availabilityStatus,
        currentStatus: updatedMed.availabilityStatus,
        updatedOn: updatedMed.lastUpdated,
      }
      const syncResult = syncAutoRespondingInquiries(
        prev.recentInquiries,
        updatedList,
        updatedMed.lastUpdated,
      )
      const rxSyncResult = syncAutoRespondingPrescriptions(
        prev.prescriptions ?? [],
        updatedList,
        updatedMed.lastUpdated,
      )
      return {
        ...prev,
        medicines: updatedList,
        recentUpdates: [newUpdate, ...prev.recentUpdates],
        recentInquiries: syncResult.updatedInquiries,
        prescriptions: rxSyncResult.updatedPrescriptions,
        notifications: [
          ...syncResult.autoUpdatedNotifications,
          ...rxSyncResult.autoUpdatedNotifications,
          ...prev.notifications,
        ],
        summary: {
          ...prev.summary,
          totalMedicines: activeList.length,
          inStockCount: inStock,
          lowStockCount: lowStock,
          outOfStockCount: outOfStock,
        },
      }
    })
  }

  function handleArchiveMedicine(medicineId: string) {
    const nowFormatted = new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })

    setPayload((prev) => {
      const target = prev.medicines.find((m) => m.id === medicineId)
      if (!target || target.isArchived) return prev

      const updatedList = prev.medicines.map((m) =>
        m.id === medicineId ? { ...m, isArchived: true, archivedAt: nowFormatted } : m,
      )

      const activeList = updatedList.filter((m) => !m.isArchived)
      const inStock = activeList.filter((m) => m.availabilityStatus === 'IN_STOCK').length
      const lowStock = activeList.filter((m) => m.availabilityStatus === 'LOW_STOCK').length
      const outOfStock = activeList.filter((m) => m.availabilityStatus === 'OUT_OF_STOCK').length

      return {
        ...prev,
        medicines: updatedList,
        summary: {
          ...prev.summary,
          totalMedicines: activeList.length,
          inStockCount: inStock,
          lowStockCount: lowStock,
          outOfStockCount: outOfStock,
        },
      }
    })
  }

  function handleRestoreMedicine(medicineId: string) {
    setPayload((prev) => {
      const target = prev.medicines.find((m) => m.id === medicineId)
      if (!target || !target.isArchived) return prev

      const updatedList = prev.medicines.map((m) =>
        m.id === medicineId ? { ...m, isArchived: false, archivedAt: undefined } : m,
      )

      const activeList = updatedList.filter((m) => !m.isArchived)
      const inStock = activeList.filter((m) => m.availabilityStatus === 'IN_STOCK').length
      const lowStock = activeList.filter((m) => m.availabilityStatus === 'LOW_STOCK').length
      const outOfStock = activeList.filter((m) => m.availabilityStatus === 'OUT_OF_STOCK').length

      return {
        ...prev,
        medicines: updatedList,
        summary: {
          ...prev.summary,
          totalMedicines: activeList.length,
          inStockCount: inStock,
          lowStockCount: lowStock,
          outOfStockCount: outOfStock,
        },
      }
    })
  }

  function handleRespondToInquiry(
    inquiryId: string,
    nextStatus: InquiryStatus,
    pharmacyResponse?: string,
    fulfillment?: InquiryFulfillmentUpdate,
  ) {
    const nowFormatted = new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })

    setPayload((prev) => {
      const targetInquiry = prev.recentInquiries.find((i) => i.inquiryId === inquiryId)
      const existingSales = prev.sales ?? []
      const isSaleCompleted =
        nextStatus === 'RESOLVED' ||
        fulfillment?.deliveryStatus === 'DELIVERED' ||
        fulfillment?.deliveryStatus === 'PICKED_UP'

      let nextSales = existingSales
      if (
        isSaleCompleted &&
        targetInquiry &&
        !existingSales.some(
          (s) => s.source === 'FARMER_REQUEST' && s.sourceReferenceId === inquiryId,
        )
      ) {
        const inquiryItems = getInquiryItems(targetInquiry)
        const saleItems: SaleLineItem[] = inquiryItems
          .map((item) => {
            const matchedMed = findMatchingStoreMedicine(item.medicineName, prev.medicines)
            if (matchedMed?.availabilityStatus === 'OUT_OF_STOCK') {
              return null
            }
            const qtyMatch = item.requestedQuantity?.match(/\d+/)
            const quantity = qtyMatch ? Math.max(1, Number(qtyMatch[0])) : 1
            const pricing = getMedicinePricing(matchedMed?.price ?? 0, matchedMed?.discountPercent)
            const unitMrp = pricing.originalPrice ?? 0
            const unitFinalPrice = pricing.finalPrice ?? 0
            const lineMrpTotal = Math.round(unitMrp * quantity * 100) / 100
            const lineFinalTotal = Math.round(unitFinalPrice * quantity * 100) / 100
            const lineSavings = Math.round((lineMrpTotal - lineFinalTotal) * 100) / 100
            return {
              medicineId: matchedMed?.id,
              medicineName: item.medicineName,
              form: matchedMed?.form,
              quantity,
              unitLabel: matchedMed?.stockUnit || 'Units',
              unitMrp,
              discountPercent: pricing.discountPercent,
              unitFinalPrice,
              lineMrpTotal,
              lineFinalTotal,
              lineSavings,
              batchNumber: matchedMed?.batchNumber,
            }
          })
          .filter(Boolean) as SaleLineItem[]

        if (saleItems.length > 0) {
          const rawDelivery = fulfillment?.deliveryCharge ?? targetInquiry.deliveryCharge ?? ''
          const deliveryMatch = rawDelivery.replace(/,/g, '').match(/\d+(\.\d+)?/)
          const deliveryFee = deliveryMatch ? Number(deliveryMatch[0]) : 0
          const resolvedMethod = fulfillment?.fulfillmentMethod ?? targetInquiry.fulfillmentMethod
          const subtotalMrp =
            Math.round(saleItems.reduce((acc, it) => acc + it.lineMrpTotal, 0) * 100) / 100
          const discountTotal =
            Math.round(saleItems.reduce((acc, it) => acc + it.lineSavings, 0) * 100) / 100
          const totalFinal =
            Math.round(saleItems.reduce((acc, it) => acc + it.lineFinalTotal, 0) * 100) / 100

          const newSale: SaleRecord = {
            saleId: `SALE-${Date.now().toString(36).toUpperCase()}`,
            source: 'FARMER_REQUEST',
            sourceReferenceId: inquiryId,
            farmerName: targetInquiry.farmerName || 'Farmer Customer',
            farmerPhone: targetInquiry.farmerPhone,
            farmerLocation: targetInquiry.farmerLocation,
            soldAt: nowFormatted,
            soldAtIso: new Date().toISOString(),
            paymentMethod: resolvedMethod === 'DELIVERY' ? 'UPI' : 'CASH',
            paymentStatus: 'PAID',
            deliveryCharge: deliveryFee > 0 ? deliveryFee : undefined,
            subtotalMrp,
            discountTotal,
            grandTotal: Math.round((totalFinal + deliveryFee) * 100) / 100,
            items: saleItems,
            notes:
              fulfillment?.dispatchNote ||
              pharmacyResponse?.trim() ||
              `Recorded automatically from Farmer Request ${inquiryId}.`,
          }
          nextSales = [newSale, ...existingSales]
        }
      }

      return {
        ...prev,
        sales: nextSales,
        recentInquiries: prev.recentInquiries.map((inq) => {
          if (inq.inquiryId !== inquiryId) return inq
          const trimmedReply = pharmacyResponse?.trim()
          return {
            ...inq,
            status: nextStatus,
            pharmacyResponse: trimmedReply || inq.pharmacyResponse,
            respondedAt: trimmedReply ? nowFormatted : inq.respondedAt || nowFormatted,
            resolvedAt: nextStatus === 'RESOLVED' ? inq.resolvedAt || nowFormatted : undefined,
            requestedMedicines: fulfillment?.requestedMedicines ?? inq.requestedMedicines,
            autoSyncWithStock:
              fulfillment?.autoSyncWithStock !== undefined
                ? fulfillment.autoSyncWithStock
                : inq.autoSyncWithStock,
            fulfillmentMethod: fulfillment?.fulfillmentMethod ?? inq.fulfillmentMethod,
            deliveryStatus: fulfillment?.deliveryStatus ?? inq.deliveryStatus,
            deliveryAddress:
              fulfillment?.deliveryAddress !== undefined
                ? fulfillment.deliveryAddress
                : inq.deliveryAddress,
            scheduleWindow:
              fulfillment?.scheduleWindow !== undefined
                ? fulfillment.scheduleWindow
                : inq.scheduleWindow,
            deliveryCharge:
              fulfillment?.deliveryCharge !== undefined
                ? fulfillment.deliveryCharge
                : inq.deliveryCharge,
            dispatchNote:
              fulfillment?.dispatchNote !== undefined
                ? fulfillment.dispatchNote
                : inq.dispatchNote,
          }
        }),
      }
    })
  }

  function handleUpdateAvailability(
    medicineId: string,
    newStatus: AvailabilityStatus,
    _reason?: string,
  ) {
    const nowFormatted = new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })

    setPayload((prev) => {
      const target = prev.medicines.find((m) => m.id === medicineId)
      if (!target || target.isArchived) return prev

      const prevStatus = target.availabilityStatus
      const updatedMed = {
        ...target,
        availabilityStatus: newStatus,
        lastUpdated: nowFormatted,
      }

      const updatedList = prev.medicines.map((m) =>
        m.id === medicineId ? updatedMed : m,
      )

      const activeList = updatedList.filter((m) => !m.isArchived)
      const inStock = activeList.filter((m) => m.availabilityStatus === 'IN_STOCK').length
      const lowStock = activeList.filter((m) => m.availabilityStatus === 'LOW_STOCK').length
      const outOfStock = activeList.filter((m) => m.availabilityStatus === 'OUT_OF_STOCK').length

      const newUpdate: MedicineUpdateRecord = {
        id: `upd-${Date.now()}`,
        medicineName: target.medicineName,
        previousStatus: prevStatus,
        currentStatus: newStatus,
        updatedOn: nowFormatted,
      }

      const syncResult = syncAutoRespondingInquiries(
        prev.recentInquiries,
        updatedList,
        nowFormatted,
      )
      const rxSyncResult = syncAutoRespondingPrescriptions(
        prev.prescriptions ?? [],
        updatedList,
        nowFormatted,
      )

      return {
        ...prev,
        medicines: updatedList,
        recentUpdates: [newUpdate, ...prev.recentUpdates],
        recentInquiries: syncResult.updatedInquiries,
        prescriptions: rxSyncResult.updatedPrescriptions,
        notifications: [
          ...syncResult.autoUpdatedNotifications,
          ...rxSyncResult.autoUpdatedNotifications,
          ...prev.notifications,
        ],
        lastUpdatedAt: new Date().toISOString(),
        summary: {
          ...prev.summary,
          totalMedicines: activeList.length,
          inStockCount: inStock,
          lowStockCount: lowStock,
          outOfStockCount: outOfStock,
        },
      }
    })
  }

  function formatCurrentTimeLabel(): string {
    return new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })
  }

  function handleRespondToPrescription(
    prescriptionId: string,
    nextStatus: PrescriptionStatus,
    responseNote: string,
    itemsSnapshot: PrescribedMedicineItem[],
    autoSyncWithStock: boolean,
  ) {
    const nowLabel = formatCurrentTimeLabel()
    setPayload((prev) => {
      const list = prev.prescriptions ?? []
      return {
        ...prev,
        prescriptions: list.map((rx) =>
          rx.prescriptionId === prescriptionId
            ? {
                ...rx,
                status: nextStatus,
                prescribedMedicines: itemsSnapshot,
                pharmacistNotes: responseNote.trim(),
                autoSyncWithStock,
                respondedAt: nowLabel,
                dispensedAt: nextStatus === 'DISPENSED' ? rx.dispensedAt || nowLabel : undefined,
              }
            : rx,
        ),
      }
    })
  }

  async function handleConfirmLogout() {
    setLogoutModalOpen(false)
    await signOutPharmacyAccount()
    setAuthSession(null)
    setPayload(INITIAL_DATA)
    setActiveRoute('dashboard')
    setNotificationsOpen(false)
    setLogoutNotice('You have signed out cleanly. Sign in below to resume managing your pharmacy.')
  }

  async function handleReplaceProfileDoc(
    doc: VerifiedDocumentRecord,
  ): Promise<{ ok: boolean; message: string }> {
    if (!authSession) {
      return { ok: false, message: 'No active authenticated pharmacy session.' }
    }
    const result = await replaceVerifiedDocumentInSession(authSession, doc)
    if (result.ok && result.session) {
      setAuthSession(result.session)
    }
    return { ok: result.ok, message: result.message }
  }

  async function handleUpdateDemoCredentials(params: {
    currentPassword: string
    nextUsername?: string
    nextPassword?: string
  }): Promise<{ ok: boolean; message: string }> {
    if (!authSession) {
      return { ok: false, message: 'No active authenticated pharmacy session.' }
    }
    const result = await updateDemoAccountCredentials(authSession, params)
    if (result.ok && result.session) {
      setAuthSession(result.session)
    }
    return { ok: result.ok, message: result.message }
  }

  function handleAuthenticated(nextSession: PharmacyAuthSession) {
    setLogoutNotice(null)
    setActiveRoute('dashboard')
    setAuthSession(nextSession)
  }

  const toggleTheme = () => setTheme((prev) => (prev === 'dark' ? 'light' : 'dark'))

  if (authChecking) {
    return (
      <div className="auth-portal-shell" style={{ alignItems: 'center', justifyContent: 'center' }}>
        <div className="dash-card" style={{ padding: '24px 32px', textAlign: 'center' }} role="status">
          <div className="dash-card-title">Checking Pharmacy Session...</div>
        </div>
      </div>
    )
  }

  if (!authSession) {
    return (
      <PharmacyAuthPortal
        initialMode={initialAuthMode}
        theme={theme}
        onToggleTheme={toggleTheme}
        onAuthenticated={handleAuthenticated}
        initialNotice={logoutNotice}
      />
    )
  }

  if (!isAuthorizedPharmacyRole(authSession.role) || authSession.verificationStatus !== 'VERIFIED') {
    return (
      <VerificationGateView
        session={authSession}
        theme={theme}
        onToggleTheme={toggleTheme}
        onSessionUpdated={setAuthSession}
        onSignOut={() => void handleConfirmLogout()}
      />
    )
  }

  const verificationStatus: VerificationStatus =
    payload.profile?.verificationStatus ?? 'UNAVAILABLE'

  const unreadNotifications = payload.notifications.filter((n) => !n.read).length
  const pendingInquiriesCount = payload.recentInquiries.filter(
    (inq) => inq.status === 'PENDING',
  ).length
  const pendingPrescriptionsCount = (payload.prescriptions ?? []).filter(
    (rx) => rx.status === 'PENDING_REVIEW',
  ).length
  const meta = ROUTE_META[activeRoute]
  const isLoading = connectionStatus === 'loading'

  return (
    <div className="pharmacy-shell">
      <PharmacySidebar
        activeRoute={activeRoute}
        unreadNotifications={unreadNotifications}
        summary={payload.summary}
        profile={payload.profile}
        pendingInquiriesCount={pendingInquiriesCount}
        pendingPrescriptionsCount={pendingPrescriptionsCount}
        salesCount={(payload.sales ?? []).length}
        isOpen={sidebarOpen}
        onClose={() => setSidebarOpen(false)}
        onNavigate={(route) => handleNavigate(route)}
        onToggleStoreOpen={handleToggleStoreOpen}
        onRequestLogout={() => setLogoutModalOpen(true)}
      />

      <div className="pharmacy-main-wrapper">
        <PharmacyTopbar
          profile={payload.profile}
          activeRoute={activeRoute}
          theme={theme}
          onSetTheme={setTheme}
          notificationsOpen={notificationsOpen}
          unreadNotifications={unreadNotifications}
          searchQuery={searchQuery}
          onSearchChange={setSearchQuery}
          onSearchSubmit={handleSearchSubmit}
          onToggleSidebar={() => setSidebarOpen((prev) => !prev)}
          onToggleNotifications={() => setNotificationsOpen((prev) => !prev)}
          onNavigate={(route) => handleNavigate(route)}
          onRequestLogout={() => setLogoutModalOpen(true)}
        />

        <NotificationDrawerPanel
          isOpen={notificationsOpen}
          notifications={payload.notifications}
          unreadCount={unreadNotifications}
          onClose={() => setNotificationsOpen(false)}
          onMarkAsRead={handleMarkNotificationRead}
          onMarkAllRead={handleMarkAllNotificationsRead}
          onNavigate={(route) => handleNavigate(route)}
        />

        <main className="pharmacy-content">
          <DashboardHeader
            title={meta.title}
            profile={payload.profile}
            subtitle={
              activeRoute === 'farmer-requests'
                ? 'Manage medicine availability inquiries received from farmers.'
                : activeRoute === 'sales'
                  ? 'Track completed sales, discounts, and revenue from Farmer Requests and Vet Prescriptions.'
                  : activeRoute === 'pharmacy-profile'
                  ? 'Manage your pharmacy information and profile details.'
                  : activeRoute === 'location-hours'
                    ? 'Manage your pharmacy location and operating schedule.'
                    : activeRoute === 'notifications'
                      ? 'Stay updated with your pharmacy activities.'
                      : activeRoute === 'settings'
                        ? 'Manage your account security, preferences, and application settings.'
                        : activeRoute === 'help-support'
                          ? 'Find answers and get assistance with your pharmacy account.'
                          : undefined
            }
            action={
              activeRoute === 'pharmacy-profile' && payload.profile && !isEditingProfile ? (
                <button
                  type="button"
                  className="btn-primary"
                  onClick={() => setIsEditingProfile(true)}
                >
                  <EditIcon size={16} />
                  <span>Edit Profile</span>
                </button>
              ) : activeRoute === 'location-hours' && payload.profile ? (
                <button
                  type="submit"
                  form="location-hours-form"
                  className="btn-primary"
                >
                  <CheckCircleIcon size={16} />
                  <span>Save Changes</span>
                </button>
              ) : activeRoute === 'notifications' && unreadNotifications > 0 ? (
                <button
                  type="button"
                  className="btn-secondary"
                  onClick={handleMarkAllNotificationsRead}
                >
                  <CheckCircleIcon size={16} />
                  <span>Mark All as Read</span>
                </button>
              ) : undefined
            }
          />

          {logoutNotice && (
            <div className="connection-banner" role="status">
              <span>{logoutNotice}</span>
              <button
                type="button"
                className="connection-banner-btn"
                onClick={() => setLogoutNotice(null)}
              >
                Dismiss
              </button>
            </div>
          )}

          {(connectionStatus === 'backend_unavailable' ||
            connectionStatus === 'error') &&
            errorMessage && (
              <div
                className={`connection-banner ${connectionStatus === 'error' ? 'is-error' : ''
                  }`}
                role="status"
              >
                <div className="connection-banner-left">
                  <AlertTriangleIcon size={17} />
                  <span>{errorMessage}</span>
                </div>
                <button
                  type="button"
                  className="connection-banner-btn"
                  onClick={handleRefresh}
                >
                  Retry
                </button>
              </div>
            )}

          {activeRoute === 'dashboard' && (
            <>
              {/* 4 KPI Cards Row */}
              <section className="kpi-grid" aria-label="Pharmacy Key Metrics">
                <StatCard
                  title="Total Medicines"
                  value={payload.summary.totalMedicines}
                  description="Active medicine listings"
                  tone="total"
                  icon={<PillIcon size={23} />}
                  watermark={<LeafWatermarkIcon size={64} />}
                  trend={payload.summary.trends?.totalMedicines}
                  isLoading={isLoading}
                />
                <StatCard
                  title="In Stock"
                  value={payload.summary.inStockCount}
                  description="Available medicines"
                  tone="instock"
                  icon={<PackageCheckIcon size={23} />}
                  watermark={<CheckCircleIcon size={60} />}
                  trend={payload.summary.trends?.inStock}
                  isLoading={isLoading}
                />
                <StatCard
                  title="Low Stock"
                  value={payload.summary.lowStockCount}
                  description="Medicines requiring attention"
                  tone="lowstock"
                  icon={<AlertTriangleIcon size={23} />}
                  watermark={<AlertTriangleIcon size={60} />}
                  trend={payload.summary.trends?.lowStock}
                  isLoading={isLoading}
                />
                <StatCard
                  title="Farmer Inquiries"
                  value={payload.summary.farmerInquiriesCount}
                  description="Medicine availability inquiries"
                  tone="inquiry"
                  icon={<ChatRequestIcon size={22} />}
                  watermark={<UsersWatermarkIcon size={64} />}
                  trend={payload.summary.trends?.farmerInquiries}
                  isLoading={isLoading}
                />
              </section>

              {/* Hero Banner & Quick Actions */}
              <div className="dash-hero-grid">
                <PharmacyBanner
                  onBrowseMedicines={() => handleNavigate('medicines')}
                  onUpdateStock={() => handleNavigate('inventory')}
                />
                <QuickActions
                  onAddNewMedicine={() =>
                    handleNavigate('medicines', { openAddForm: true })
                  }
                  onUpdateAvailability={() => handleNavigate('inventory')}
                />
              </div>

              {/* Animated Graphs & Stock Donut Row */}
              <div className="dash-charts-grid">
                <StockOverview
                  summary={payload.summary}
                  connectionStatus={connectionStatus}
                  onViewDetails={() => handleNavigate('inventory')}
                />
                <DashboardAnalytics
                  medicines={payload.medicines}
                  inquiries={payload.recentInquiries}
                  updates={payload.recentUpdates}
                  sales={payload.sales ?? []}
                  onNavigateMedicines={() => handleNavigate('medicines')}
                  onNavigateRequests={() => handleNavigate('farmer-requests')}
                  onNavigateSales={() => handleNavigate('sales')}
                />
              </div>

              {/* Bottom 2-Column Activity Tables */}
              <div className="bottom-grid">
                <RecentMedicineUpdates
                  updates={payload.recentUpdates}
                  medicines={payload.medicines}
                  connectionStatus={connectionStatus}
                  onViewAll={() => handleNavigate('inventory')}
                />
                <RecentFarmerInquiries
                  inquiries={payload.recentInquiries}
                  medicines={payload.medicines}
                  connectionStatus={connectionStatus}
                  onViewAll={() => handleNavigate('farmer-requests')}
                />
              </div>
            </>
          )}

          {activeRoute === 'medicines' && (
            <MedicinesView
              key={openAddMedicineOnNav ? 'add-open' : 'browse'}
              medicines={payload.medicines}
              searchQuery={searchQuery}
              onSearchChange={setSearchQuery}
              verificationStatus={verificationStatus}
              connectionStatus={connectionStatus}
              initialShowAddForm={openAddMedicineOnNav}
              onAddMedicine={handleAddMedicine}
              onEditMedicine={handleEditMedicine}
              onArchiveMedicine={handleArchiveMedicine}
              onRestoreMedicine={handleRestoreMedicine}
            />
          )}

          {activeRoute === 'inventory' && (
            <InventoryView
              medicines={payload.medicines}
              recentUpdates={payload.recentUpdates}
              verificationStatus={verificationStatus}
              connectionStatus={connectionStatus}
              onUpdateAvailability={handleUpdateAvailability}
            />
          )}

          {activeRoute === 'farmer-requests' && (
            <FarmerRequestsView
              inquiries={payload.recentInquiries}
              medicines={payload.medicines}
              connectionStatus={connectionStatus}
              errorMessage={errorMessage}
              onRefresh={handleRefresh}
              onRespondInquiry={handleRespondToInquiry}
            />
          )}

          {activeRoute === 'prescriptions' && (
            <PrescriptionsView
              prescriptions={payload.prescriptions ?? []}
              medicines={payload.medicines}
              onRespondPrescription={handleRespondToPrescription}
            />
          )}

          {activeRoute === 'sales' && (
            <SalesView
              sales={payload.sales ?? []}
              medicines={payload.medicines}
            />
          )}

          {activeRoute === 'pharmacy-profile' && (
            <PharmacyProfileView
              profile={payload.profile}
              verificationStatus={verificationStatus}
              connectionStatus={connectionStatus}
              documents={authSession.documents}
              drugLicenseNumber={authSession.drugLicenseNumber}
              licenseExpiryDate={authSession.licenseExpiryDate}
              onReplaceDocument={handleReplaceProfileDoc}
              isEditing={isEditingProfile}
              onCancelEdit={() => setIsEditingProfile(false)}
              onSaveProfile={handleSaveProfile}
              onRefresh={handleRefresh}
            />
          )}

          {activeRoute === 'notifications' && (
            <NotificationsView
              notifications={payload.notifications}
              connectionStatus={connectionStatus}
              errorMessage={errorMessage}
              onRefresh={handleRefresh}
              onMarkAsRead={handleMarkNotificationRead}
              onNavigate={(route) => handleNavigate(route)}
              actionFeedback={notificationFeedback}
              onDismissFeedback={() => setNotificationFeedback(null)}
            />
          )}

          {activeRoute === 'settings' && (
            <SettingsView
              profile={payload.profile}
              authMode={authSession.authMode}
              username={authSession.username}
              verificationStatus={verificationStatus}
              connectionStatus={connectionStatus}
              activeTab={settingsTab}
              onTabChange={setSettingsTab}
              onSaveLocationHours={handleSaveLocationHours}
              onUpdateDemoCredentials={handleUpdateDemoCredentials}
              onRefresh={handleRefresh}
              onNavigate={(route) => handleNavigate(route)}
              onRequestLogout={() => setLogoutModalOpen(true)}
            />
          )}

          {activeRoute === 'help-support' && (
            <HelpSupportView
              connectionStatus={connectionStatus}
              onNavigate={(route) => handleNavigate(route)}
            />
          )}
        </main>
      </div>

      <LogoutConfirmModal
        isOpen={logoutModalOpen}
        onCancel={() => setLogoutModalOpen(false)}
        onConfirm={() => void handleConfirmLogout()}
      />
    </div>
  )
}
