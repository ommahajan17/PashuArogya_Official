import type {
  AvailabilityStatus,
  MedicineRecord,
  PharmacyNotification,
  PrescribedMedicineItem,
  PrescriptionRequestRecord,
} from '../types/pharmacy'
import {
  findMatchingStoreMedicine,
  formatReadableAvailabilityGroups,
} from './inquiryAvailability'
import { getMedicinePricing } from './medicineFormat'

export interface ResolvedPrescribedMedicineItem {
  item: PrescribedMedicineItem
  matchedMedicine?: MedicineRecord
  liveStatus: AvailabilityStatus
  stockChangedSinceReply: boolean
}

export interface PrescriptionStockSummary {
  items: ResolvedPrescribedMedicineItem[]
  totalCount: number
  availableItems: ResolvedPrescribedMedicineItem[]
  lowStockItems: ResolvedPrescribedMedicineItem[]
  outOfStockItems: ResolvedPrescribedMedicineItem[]
  unknownItems: ResolvedPrescribedMedicineItem[]
  hasStockChangedSinceReply: boolean
}

export function resolvePrescriptionStockSummary(
  rx: PrescriptionRequestRecord,
  medicines: MedicineRecord[],
): PrescriptionStockSummary {
  const items: ResolvedPrescribedMedicineItem[] = rx.prescribedMedicines.map((item) => {
    const matchedMedicine = findMatchingStoreMedicine(item.medicineName, medicines)
    const liveStatus: AvailabilityStatus = matchedMedicine
      ? matchedMedicine.availabilityStatus
      : 'UNKNOWN'

    const stockChangedSinceReply =
      item.availabilitySnapshot !== undefined && item.availabilitySnapshot !== liveStatus

    return {
      item,
      matchedMedicine,
      liveStatus,
      stockChangedSinceReply,
    }
  })

  return {
    items,
    totalCount: items.length,
    availableItems: items.filter((i) => i.liveStatus === 'IN_STOCK'),
    lowStockItems: items.filter((i) => i.liveStatus === 'LOW_STOCK'),
    outOfStockItems: items.filter((i) => i.liveStatus === 'OUT_OF_STOCK'),
    unknownItems: items.filter((i) => i.liveStatus === 'UNKNOWN'),
    hasStockChangedSinceReply: items.some((i) => i.stockChangedSinceReply),
  }
}

export function buildSnapshotPrescribedMedicines(
  rx: PrescriptionRequestRecord,
  medicines: MedicineRecord[],
  statusOverrides?: Record<string, AvailabilityStatus>,
): PrescribedMedicineItem[] {
  return resolvePrescriptionStockSummary(rx, medicines).items.map((resolved) => {
    const chosenStatus = statusOverrides?.[resolved.item.itemId] ?? resolved.liveStatus
    return {
      ...resolved.item,
      availabilitySnapshot: chosenStatus,
      fulfillmentStatus:
        chosenStatus === 'IN_STOCK'
          ? 'AVAILABLE'
          : chosenStatus === 'LOW_STOCK'
            ? 'PARTIAL'
            : 'UNAVAILABLE',
    }
  })
}

export function buildPrescriptionAutoReply(
  rx: PrescriptionRequestRecord,
  medicines: MedicineRecord[],
  statusOverrides?: Record<string, AvailabilityStatus>,
): string {
  const summary = resolvePrescriptionStockSummary(rx, medicines)

  if (summary.totalCount === 1) {
    const single = summary.items[0]
    const medName = single.item.medicineName
    const qtyText = `${single.item.prescribedQuantity} ${single.item.quantityUnit}`
    const pricing = getMedicinePricing(
      single.matchedMedicine?.price,
      single.matchedMedicine?.discountPercent,
    )
    const priceSuffix = pricing.hasPrice ? ` — ${pricing.formattedFinal}` : ''
    const resolvedStatus = statusOverrides?.[single.item.itemId] ?? single.liveStatus

    if (resolvedStatus === 'IN_STOCK') {
      return `Available:\n• ${medName} (${qtyText}) is in stock at the pharmacy${priceSuffix}.`
    }
    if (resolvedStatus === 'LOW_STOCK') {
      const leftHint =
        single.matchedMedicine?.stockQuantity !== undefined
          ? ` (${single.matchedMedicine.stockQuantity} ${single.matchedMedicine.stockUnit || 'units'} left)`
          : ''
      return `Low Stock:\n• ${medName} (${qtyText}) has low stock${leftHint}${priceSuffix}.`
    }
    if (resolvedStatus === 'OUT_OF_STOCK') {
      return `Out of Stock:\n• ${medName} is currently not available at the pharmacy.`
    }
    return `Pending Check:\n• ${medName} availability will be confirmed by the pharmacy.`
  }

  return formatReadableAvailabilityGroups(
    summary.items.map((resolved) => ({
      medicineName: resolved.item.medicineName,
      status: statusOverrides?.[resolved.item.itemId] ?? resolved.liveStatus,
      matchedMedicine: resolved.matchedMedicine,
    })),
  )
}

export function isRxRespondedStatus(status: PrescriptionRequestRecord['status']): boolean {
  return (
    status === 'ACCEPTED' ||
    status === 'PARTIALLY_AVAILABLE' ||
    status === 'READY_FOR_PICKUP' ||
    status === 'REJECTED'
  )
}

export function syncAutoRespondingPrescriptions(
  prescriptions: PrescriptionRequestRecord[],
  medicines: MedicineRecord[],
  nowFormatted: string,
): {
  updatedPrescriptions: PrescriptionRequestRecord[]
  autoUpdatedNotifications: PharmacyNotification[]
} {
  const autoUpdatedNotifications: PharmacyNotification[] = []

  const updatedPrescriptions = prescriptions.map((rx) => {
    if (!rx.autoSyncWithStock || !isRxRespondedStatus(rx.status)) {
      return rx
    }

    const summary = resolvePrescriptionStockSummary(rx, medicines)
    if (!summary.hasStockChangedSinceReply) {
      return rx
    }

    const changedParts = summary.items
      .filter((i) => i.stockChangedSinceReply)
      .map(
        (i) =>
          `${i.item.medicineName} → ${i.liveStatus.replace(/_/g, ' ')}`,
      )

    const nextItems = buildSnapshotPrescribedMedicines(rx, medicines)
    const nextNote = buildPrescriptionAutoReply(rx, medicines)
    const nextStatus: PrescriptionRequestRecord['status'] =
      summary.availableItems.length === 0 && summary.lowStockItems.length === 0
        ? 'REJECTED'
        : summary.lowStockItems.length > 0 || summary.outOfStockItems.length > 0
          ? 'PARTIALLY_AVAILABLE'
          : 'ACCEPTED'

    autoUpdatedNotifications.push({
      id: `notif-rx-sync-${rx.prescriptionId.replace(/[^a-zA-Z0-9]/g, '')}-${Date.now()}`,
      title: `Prescription #${rx.prescriptionId} Auto-Updated`,
      message: `Live stock changed (${changedParts.join(', ')}). Prescription availability reply refreshed.`,
      createdAt: nowFormatted,
      read: false,
      category: 'prescription',
      targetRoute: 'prescriptions',
    })

    return {
      ...rx,
      status: nextStatus,
      prescribedMedicines: nextItems,
      pharmacistNotes: nextNote,
      respondedAt: nowFormatted,
    }
  })

  return { updatedPrescriptions, autoUpdatedNotifications }
}
