import type {
  AvailabilityStatus,
  FarmerInquiryRecord,
  InquiryRequestedMedicine,
  MedicineRecord,
  PharmacyNotification,
} from '../types/pharmacy'
import { getMedicinePricing } from './medicineFormat'

export interface ResolvedInquiryMedicineItem {
  medicineName: string
  requestedQuantity?: string
  previousSnapshot?: AvailabilityStatus
  liveStatus: AvailabilityStatus
  matchedMedicine?: MedicineRecord
  stockChangedSinceReply: boolean
}

export interface InquiryStockSummary {
  items: ResolvedInquiryMedicineItem[]
  totalCount: number
  isMultiItem: boolean
  availableItems: ResolvedInquiryMedicineItem[]
  lowStockItems: ResolvedInquiryMedicineItem[]
  outOfStockItems: ResolvedInquiryMedicineItem[]
  unknownItems: ResolvedInquiryMedicineItem[]
  hasStockChangedSinceReply: boolean
}

export interface AvailabilityReplyEntry {
  medicineName: string
  status: AvailabilityStatus
  matchedMedicine?: MedicineRecord
}

export function getInquiryItems(inquiry: FarmerInquiryRecord): InquiryRequestedMedicine[] {
  if (inquiry.requestedMedicines && inquiry.requestedMedicines.length > 0) {
    return inquiry.requestedMedicines
  }
  return [
    {
      medicineName: inquiry.medicineName,
      requestedQuantity: inquiry.requestedQuantity,
    },
  ]
}

export function findMatchingStoreMedicine(
  medicineName: string,
  medicines: MedicineRecord[],
): MedicineRecord | undefined {
  const normalized = medicineName.trim().toLowerCase()
  return medicines.find(
    (med) => !med.isArchived && med.medicineName.trim().toLowerCase() === normalized,
  )
}

export function formatReadableAvailabilityGroups(
  entries: AvailabilityReplyEntry[],
): string {
  const available = entries.filter((e) => e.status === 'IN_STOCK')
  const lowStock = entries.filter((e) => e.status === 'LOW_STOCK')
  const outOfStock = entries.filter(
    (e) => e.status === 'OUT_OF_STOCK' || e.status === 'UNKNOWN',
  )

  const blocks: string[] = []

  if (available.length > 0) {
    const lines = available.map((e) => `• ${e.medicineName}`)
    blocks.push(`Available (${available.length}):\n${lines.join('\n')}`)
  }

  if (lowStock.length > 0) {
    const lines = lowStock.map((e) =>
      e.matchedMedicine?.stockQuantity !== undefined
        ? `• ${e.medicineName} (${e.matchedMedicine.stockQuantity} ${e.matchedMedicine.stockUnit || 'units'} left)`
        : `• ${e.medicineName}`,
    )
    blocks.push(`Low Stock (${lowStock.length}):\n${lines.join('\n')}`)
  }

  if (outOfStock.length > 0) {
    const lines = outOfStock.map((e) => `• ${e.medicineName}`)
    blocks.push(`Out of Stock (${outOfStock.length}):\n${lines.join('\n')}`)
  }

  return blocks.join('\n\n')
}

export function resolveInquiryStockSummary(
  inquiry: FarmerInquiryRecord,
  medicines: MedicineRecord[],
): InquiryStockSummary {
  const rawItems = getInquiryItems(inquiry)
  const items: ResolvedInquiryMedicineItem[] = rawItems.map((entry) => {
    const matchedMedicine = findMatchingStoreMedicine(entry.medicineName, medicines)
    const liveStatus: AvailabilityStatus = matchedMedicine
      ? matchedMedicine.availabilityStatus
      : 'UNKNOWN'
    const stockChangedSinceReply =
      entry.availabilitySnapshot !== undefined && entry.availabilitySnapshot !== liveStatus

    return {
      medicineName: entry.medicineName,
      requestedQuantity: entry.requestedQuantity,
      previousSnapshot: entry.availabilitySnapshot,
      liveStatus,
      matchedMedicine,
      stockChangedSinceReply,
    }
  })

  return {
    items,
    totalCount: items.length,
    isMultiItem: items.length > 1,
    availableItems: items.filter((i) => i.liveStatus === 'IN_STOCK'),
    lowStockItems: items.filter((i) => i.liveStatus === 'LOW_STOCK'),
    outOfStockItems: items.filter((i) => i.liveStatus === 'OUT_OF_STOCK'),
    unknownItems: items.filter((i) => i.liveStatus === 'UNKNOWN'),
    hasStockChangedSinceReply: items.some((i) => i.stockChangedSinceReply),
  }
}

export function buildSnapshotRequestedMedicines(
  inquiry: FarmerInquiryRecord,
  medicines: MedicineRecord[],
  statusOverrides?: Record<string, AvailabilityStatus>,
): InquiryRequestedMedicine[] {
  return resolveInquiryStockSummary(inquiry, medicines).items.map((item) => ({
    medicineName: item.medicineName,
    requestedQuantity: item.requestedQuantity,
    availabilitySnapshot: statusOverrides?.[item.medicineName] ?? item.liveStatus,
  }))
}

export function buildSingleItemReplyText(
  choice: 'AVAILABLE' | 'LIMITED' | 'NOT_AVAILABLE',
  medicineName: string,
  requestedQuantity?: string,
  matchedMedicine?: MedicineRecord,
): string {
  const qtyNote = requestedQuantity ? ` (${requestedQuantity})` : ''
  const pricing = getMedicinePricing(matchedMedicine?.price, matchedMedicine?.discountPercent)
  const priceNote = pricing.hasPrice ? ` — ${pricing.formattedFinal}` : ''

  if (choice === 'AVAILABLE') {
    return `Available:\n• ${medicineName}${qtyNote} is in stock at the pharmacy${priceNote}.`
  }
  if (choice === 'LIMITED') {
    const stockHint =
      matchedMedicine?.stockQuantity !== undefined
        ? ` (${matchedMedicine.stockQuantity} ${matchedMedicine.stockUnit || 'units'} left)`
        : ''
    return `Low Stock:\n• ${medicineName}${qtyNote} has limited stock${stockHint}${priceNote}. Please visit soon.`
  }
  return `Out of Stock:\n• ${medicineName} is currently not available at the pharmacy.`
}

export function buildLiveStockAutoReply(
  inquiry: FarmerInquiryRecord,
  medicines: MedicineRecord[],
  statusOverrides?: Record<string, AvailabilityStatus>,
): string {
  const summary = resolveInquiryStockSummary(inquiry, medicines)

  if (summary.items.length === 1) {
    const single = summary.items[0]
    const resolvedStatus = statusOverrides?.[single.medicineName] ?? single.liveStatus
    if (resolvedStatus === 'IN_STOCK') {
      return buildSingleItemReplyText(
        'AVAILABLE',
        single.medicineName,
        single.requestedQuantity,
        single.matchedMedicine,
      )
    }
    if (resolvedStatus === 'LOW_STOCK') {
      return buildSingleItemReplyText(
        'LIMITED',
        single.medicineName,
        single.requestedQuantity,
        single.matchedMedicine,
      )
    }
    if (resolvedStatus === 'OUT_OF_STOCK') {
      return buildSingleItemReplyText(
        'NOT_AVAILABLE',
        single.medicineName,
        single.requestedQuantity,
        single.matchedMedicine,
      )
    }
    return `Pending Check:\n• ${single.medicineName} availability will be confirmed by the pharmacy.`
  }

  return formatReadableAvailabilityGroups(
    summary.items.map((item) => ({
      medicineName: item.medicineName,
      status: statusOverrides?.[item.medicineName] ?? item.liveStatus,
      matchedMedicine: item.matchedMedicine,
    })),
  )
}

export function syncAutoRespondingInquiries(
  inquiries: FarmerInquiryRecord[],
  medicines: MedicineRecord[],
  nowFormatted: string,
): {
  updatedInquiries: FarmerInquiryRecord[]
  autoUpdatedNotifications: PharmacyNotification[]
} {
  const autoUpdatedNotifications: PharmacyNotification[] = []

  const updatedInquiries = inquiries.map((inq) => {
    if (!inq.autoSyncWithStock || inq.status !== 'RESPONDED') {
      return inq
    }

    const summary = resolveInquiryStockSummary(inq, medicines)
    if (!summary.hasStockChangedSinceReply) {
      return inq
    }

    const changedParts = summary.items
      .filter((item) => item.stockChangedSinceReply)
      .map(
        (item) =>
          `${item.medicineName} → ${item.liveStatus.replace(/_/g, ' ')}`,
      )

    const nextSnapshots = buildSnapshotRequestedMedicines(inq, medicines)
    const nextResponse = buildLiveStockAutoReply(inq, medicines)

    autoUpdatedNotifications.push({
      id: `notif-inq-sync-${inq.inquiryId.replace(/[^a-zA-Z0-9]/g, '')}-${Date.now()}`,
      title: `Request ${inq.inquiryId} Auto-Updated`,
      message: `Live stock changed (${changedParts.join(', ')}). Farmer availability reply refreshed.`,
      createdAt: nowFormatted,
      read: false,
      category: 'inquiry',
      targetRoute: 'farmer-requests',
    })

    return {
      ...inq,
      requestedMedicines: nextSnapshots,
      pharmacyResponse: nextResponse,
      respondedAt: nowFormatted,
    }
  })

  return { updatedInquiries, autoUpdatedNotifications }
}
