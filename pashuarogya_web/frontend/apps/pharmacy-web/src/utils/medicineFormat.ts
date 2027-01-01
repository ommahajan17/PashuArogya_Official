import type { MedicineRecord } from '../types/pharmacy'

export type MedicineExpiryStatus = 'EXPIRED' | 'EXPIRING_SOON' | 'VALID' | 'UNKNOWN'

export interface MedicineExpiryInfo {
  status: MedicineExpiryStatus
  label: string
  shortLabel: string
  formattedDate: string
  daysLeft: number | null
}

export interface MedicineExpirySummary {
  totalActive: number
  availableValidCount: number
  validCount: number
  expiringSoonCount: number
  expiredCount: number
  unknownCount: number
}

export interface MedicinePricingInfo {
  hasPrice: boolean
  originalPrice: number | null
  finalPrice: number | null
  discountPercent: number
  hasDiscount: boolean
  savingsAmount: number | null
  formattedOriginal: string | null
  formattedFinal: string | null
  formattedSavings: string | null
}

export function formatInrPrice(price?: number): string | null {
  if (price == null || Number.isNaN(price)) return null
  return `₹${price.toLocaleString('en-IN', {
    minimumFractionDigits: Number.isInteger(price) ? 0 : 2,
    maximumFractionDigits: 2,
  })}`
}

export function getMedicinePricing(
  price?: number,
  discountPercent?: number,
): MedicinePricingInfo {
  const validDiscount =
    discountPercent != null && !Number.isNaN(discountPercent) && discountPercent > 0
      ? Math.min(90, Math.round(discountPercent * 100) / 100)
      : 0

  if (price == null || Number.isNaN(price) || price < 0) {
    return {
      hasPrice: false,
      originalPrice: null,
      finalPrice: null,
      discountPercent: validDiscount,
      hasDiscount: validDiscount > 0,
      savingsAmount: null,
      formattedOriginal: null,
      formattedFinal: null,
      formattedSavings: null,
    }
  }

  const originalPrice = Math.round(price * 100) / 100
  const hasDiscount = validDiscount > 0
  const finalPrice = hasDiscount
    ? Math.round(originalPrice * (1 - validDiscount / 100) * 100) / 100
    : originalPrice
  const savingsAmount = hasDiscount
    ? Math.round((originalPrice - finalPrice) * 100) / 100
    : null

  return {
    hasPrice: true,
    originalPrice,
    finalPrice,
    discountPercent: validDiscount,
    hasDiscount,
    savingsAmount,
    formattedOriginal: formatInrPrice(originalPrice),
    formattedFinal: formatInrPrice(finalPrice),
    formattedSavings: savingsAmount != null ? formatInrPrice(savingsAmount) : null,
  }
}

export function formatPackagingDate(rawDate?: string): string {
  if (!rawDate) return '—'
  const parsed = new Date(`${rawDate}T00:00:00`)
  if (Number.isNaN(parsed.getTime())) return rawDate
  return parsed.toLocaleDateString('en-IN', {
    day: '2-digit',
    month: 'short',
    year: 'numeric',
  })
}

export function getMedicineExpiryInfo(
  expiryDate?: string,
  referenceDate: Date = new Date(),
): MedicineExpiryInfo {
  if (!expiryDate || !expiryDate.trim()) {
    return {
      status: 'UNKNOWN',
      label: 'Not Set',
      shortLabel: 'No Expiry',
      formattedDate: '—',
      daysLeft: null,
    }
  }

  const parsed = new Date(`${expiryDate.trim()}T00:00:00`)
  if (Number.isNaN(parsed.getTime())) {
    return {
      status: 'UNKNOWN',
      label: expiryDate,
      shortLabel: expiryDate,
      formattedDate: expiryDate,
      daysLeft: null,
    }
  }

  const todayStart = new Date(
    referenceDate.getFullYear(),
    referenceDate.getMonth(),
    referenceDate.getDate(),
  )
  const diffMs = parsed.getTime() - todayStart.getTime()
  const daysLeft = Math.round(diffMs / (1000 * 60 * 60 * 24))
  const formattedDate = formatPackagingDate(expiryDate.trim())

  if (daysLeft < 0) {
    const overdue = Math.abs(daysLeft)
    return {
      status: 'EXPIRED',
      label: overdue === 1 ? 'Expired 1 day ago' : `Expired ${overdue} days ago`,
      shortLabel: 'Expired',
      formattedDate,
      daysLeft,
    }
  }

  if (daysLeft <= 30) {
    const shortLabel = daysLeft === 0 ? 'Expires Today' : `Exp in ${daysLeft}d`
    const label =
      daysLeft === 0
        ? 'Expires today'
        : daysLeft === 1
        ? 'Expiring in 1 day'
        : `Expiring in ${daysLeft} days`
    return {
      status: 'EXPIRING_SOON',
      label,
      shortLabel,
      formattedDate,
      daysLeft,
    }
  }

  return {
    status: 'VALID',
    label: 'Valid',
    shortLabel: 'Valid',
    formattedDate,
    daysLeft,
  }
}

export function summarizeMedicineExpiry(
  medicines: MedicineRecord[],
  referenceDate: Date = new Date(),
): MedicineExpirySummary {
  const active = medicines.filter((m) => !m.isArchived)
  let availableValidCount = 0
  let validCount = 0
  let expiringSoonCount = 0
  let expiredCount = 0
  let unknownCount = 0

  active.forEach((med) => {
    const info = getMedicineExpiryInfo(med.expiryDate, referenceDate)
    if (info.status === 'EXPIRED') {
      expiredCount += 1
    } else if (info.status === 'EXPIRING_SOON') {
      expiringSoonCount += 1
      if (med.availabilityStatus === 'IN_STOCK' || med.availabilityStatus === 'LOW_STOCK') {
        availableValidCount += 1
      }
    } else if (info.status === 'VALID') {
      validCount += 1
      if (med.availabilityStatus === 'IN_STOCK' || med.availabilityStatus === 'LOW_STOCK') {
        availableValidCount += 1
      }
    } else {
      unknownCount += 1
      if (med.availabilityStatus === 'IN_STOCK' || med.availabilityStatus === 'LOW_STOCK') {
        availableValidCount += 1
      }
    }
  })

  return {
    totalActive: active.length,
    availableValidCount,
    validCount,
    expiringSoonCount,
    expiredCount,
    unknownCount,
  }
}

export function getAnimalEmoji(species: string): string {
  const lower = species.toLowerCase()
  if (lower.includes('buffalo')) return '🐃'
  if (lower.includes('cow') || lower.includes('cattle') || lower.includes('calf')) return '🐄'
  if (lower.includes('goat')) return '🐐'
  if (lower.includes('sheep')) return '🐑'
  if (lower.includes('poultry') || lower.includes('hen') || lower.includes('chicken')) return '🐓'
  if (lower.includes('horse') || lower.includes('equine')) return '🐎'
  return '🐾'
}
