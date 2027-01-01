import type { DocumentSlotId, VerifiedDocumentRecord } from '../types/auth'

export const MIN_DOC_SIZE_BYTES = 4 * 1024 // 4 KB minimum to prevent empty/corrupt stubs
export const MAX_DOC_SIZE_BYTES = 5 * 1024 * 1024 // 5 MB max limit

export interface DocumentSlotSpec {
  id: DocumentSlotId
  title: string
  required: boolean
  helper: string
  acceptedHint: string
}

export const REGISTRATION_DOCUMENT_SLOTS: readonly DocumentSlotSpec[] = [
  {
    id: 'drug-licence',
    title: 'Retail / Veterinary Drug Licence (Form 20B / 21B / 21)',
    required: true,
    helper: 'Valid state-issued retail or veterinary drug licence matching the license number above.',
    acceptedHint: 'PDF, JPG, or PNG (4 KB – 5 MB)',
  },
  {
    id: 'pharmacist-reg',
    title: 'State Pharmacy Council Registration Certificate',
    required: true,
    helper: 'Active certificate of the registered pharmacist supervising dispensing.',
    acceptedHint: 'PDF, JPG, or PNG (4 KB – 5 MB)',
  },
  {
    id: 'business-reg',
    title: 'Business Registration / GST / Shop Act Certificate',
    required: true,
    helper: 'Legal establishment proof linking the medical store to the registered owner.',
    acceptedHint: 'PDF, JPG, or PNG (4 KB – 5 MB)',
  },
  {
    id: 'storefront-photo',
    title: 'Pharmacy Storefront Photo (with Signboard)',
    required: false,
    helper: 'Optional storefront photograph for physical verification.',
    acceptedHint: 'JPG or PNG image (4 KB – 5 MB)',
  },
]

export function getPublicWebsiteUrl(): string {
  const configured = import.meta.env.VITE_PUBLIC_SITE_URL?.trim()
  return configured ? configured.replace(/\/+$/, '') : 'http://localhost:5173'
}

export function isValidEmailAddress(email: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(email.trim())
}

export function isValidIndianPhone(phone: string): boolean {
  const digits = phone.replace(/\D/g, '')
  if (digits.length === 10) {
    return /^[6-9]\d{9}$/.test(digits)
  }
  if (digits.length === 12 && digits.startsWith('91')) {
    return /^91[6-9]\d{9}$/.test(digits)
  }
  return false
}

export function normalizePhoneDigits(phone: string): string {
  const digits = phone.replace(/\D/g, '')
  if (digits.length === 12 && digits.startsWith('91')) {
    return digits.slice(2)
  }
  return digits
}

export function isValidPinCode(pinCode: string): boolean {
  return /^[1-9][0-9]{5}$/.test(pinCode.trim())
}

export function validatePasswordRules(password: string): {
  valid: boolean
  minLength: boolean
  hasUpper: boolean
  hasLower: boolean
  hasDigit: boolean
  hasSpecial: boolean
  score: number
} {
  const minLength = password.length >= 8
  const hasUpper = /[A-Z]/.test(password)
  const hasLower = /[a-z]/.test(password)
  const hasDigit = /\d/.test(password)
  const hasSpecial = /[^A-Za-z0-9]/.test(password)
  const score = [minLength, hasUpper, hasLower, hasDigit, hasSpecial].filter(Boolean).length

  return {
    valid: minLength && hasUpper && hasLower && hasDigit,
    minLength,
    hasUpper,
    hasLower,
    hasDigit,
    hasSpecial,
    score,
  }
}

export function validateDrugLicenseFormat(value: string): boolean {
  const clean = value.trim().toUpperCase()
  return clean.length >= 6 && clean.length <= 28 && /^(?=.*\d)[A-Z0-9][A-Z0-9/-]{5,27}$/.test(clean)
}

export function validateCouncilRegFormat(value: string): boolean {
  const clean = value.trim().toUpperCase()
  return clean.length >= 5 && clean.length <= 24 && /^(?=.*\d)[A-Z0-9][A-Z0-9/-]{4,23}$/.test(clean)
}

export function validateBusinessRegFormat(value: string): boolean {
  const clean = value.trim().toUpperCase()
  if (clean.length === 15) {
    // Standard 15-character Indian GSTIN check
    return /^[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}$/.test(clean)
  }
  return clean.length >= 6 && clean.length <= 28 && /^(?=.*\d)[A-Z0-9][A-Z0-9/-]{5,27}$/.test(clean)
}

export function validateGovernmentIdFormat(
  idType: 'PAN' | 'PHARMACY_COUNCIL_ID' | 'UDYAM_ID',
  rawValue: string,
): boolean {
  const clean = rawValue.trim().toUpperCase().replace(/\s+/g, '')
  if (idType === 'PAN') {
    return /^[A-Z]{5}[0-9]{4}[A-Z]{1}$/.test(clean)
  }
  if (idType === 'UDYAM_ID') {
    return /^UDYAM-[A-Z]{2}-[0-9]{2}-[0-9]{7}$/.test(clean)
  }
  return validateCouncilRegFormat(clean)
}

export function maskSensitiveId(rawValue: string): string {
  const clean = rawValue.trim().toUpperCase().replace(/\s+/g, '')
  if (clean.length <= 4) return '••••'
  const tail = clean.slice(-4)
  const prefix = clean.length >= 8 ? clean.slice(0, 2) : ''
  const hiddenCount = Math.max(4, clean.length - prefix.length - tail.length)
  return `${prefix}${'•'.repeat(hiddenCount)}${tail}`
}

export function validateLicenseDateRange(
  issueDate: string | undefined,
  expiryDate: string,
): { issueError?: string; expiryError?: string } {
  const today = new Date()
  today.setHours(0, 0, 0, 0)

  const trimmedIssue = issueDate?.trim()
  const issue = trimmedIssue ? new Date(`${trimmedIssue}T00:00:00`) : null
  const expiry = expiryDate ? new Date(`${expiryDate}T00:00:00`) : null
  const errors: { issueError?: string; expiryError?: string } = {}

  if (trimmedIssue) {
    if (!issue || Number.isNaN(issue.getTime())) {
      errors.issueError = 'Enter a valid licence issue date.'
    } else if (issue.getTime() > today.getTime()) {
      errors.issueError = 'Licence issue date cannot be in the future.'
    }
  }

  if (!expiryDate || !expiry || Number.isNaN(expiry.getTime())) {
    errors.expiryError = 'Licence expiry date is required.'
  } else if (expiry.getTime() <= today.getTime()) {
    errors.expiryError = 'Expired licences cannot be onboarded. Upload a renewed valid licence.'
  } else if (issue && !Number.isNaN(issue.getTime()) && expiry.getTime() <= issue.getTime()) {
    errors.expiryError = 'Expiry date must be later than the issue date.'
  }

  return errors
}

export function formatFileSize(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1)} KB`
  return `${(bytes / (1024 * 1024)).toFixed(2)} MB`
}

function detectBinaryFormat(bytes: Uint8Array): 'PDF' | 'JPEG' | 'PNG' | null {
  if (bytes.length < 5) return null
  // %PDF-
  if (
    bytes[0] === 0x25 &&
    bytes[1] === 0x50 &&
    bytes[2] === 0x44 &&
    bytes[3] === 0x46 &&
    bytes[4] === 0x2d
  ) {
    return 'PDF'
  }
  // PNG signature: 89 50 4E 47 0D 0A 1A 0A
  if (
    bytes.length >= 8 &&
    bytes[0] === 0x89 &&
    bytes[1] === 0x50 &&
    bytes[2] === 0x4e &&
    bytes[3] === 0x47 &&
    bytes[4] === 0x0d &&
    bytes[5] === 0x0a &&
    bytes[6] === 0x1a &&
    bytes[7] === 0x0a
  ) {
    return 'PNG'
  }
  // JPEG signature: FF D8 FF
  if (bytes[0] === 0xff && bytes[1] === 0xd8 && bytes[2] === 0xff) {
    return 'JPEG'
  }
  return null
}

async function computeSha256Short(buffer: ArrayBuffer): Promise<string> {
  try {
    if (typeof window !== 'undefined' && window.crypto?.subtle) {
      const hashBuffer = await window.crypto.subtle.digest('SHA-256', buffer)
      const hex = Array.from(new Uint8Array(hashBuffer))
        .map((b) => b.toString(16).padStart(2, '0'))
        .join('')
      return `sha256:${hex.slice(0, 8)}...${hex.slice(-6)}`
    }
  } catch {
    // Fallback digest only when Web Crypto is unavailable
  }
  return `size:${buffer.byteLength}-verified`
}

function readImageDimensions(file: File): Promise<{ width: number; height: number } | null> {
  return new Promise((resolve) => {
    const objectUrl = URL.createObjectURL(file)
    const img = new Image()
    img.onload = () => {
      const dims = { width: img.naturalWidth, height: img.naturalHeight }
      URL.revokeObjectURL(objectUrl)
      resolve(dims)
    }
    img.onerror = () => {
      URL.revokeObjectURL(objectUrl)
      resolve(null)
    }
    img.src = objectUrl
  })
}

export async function verifyUploadedDocument(params: {
  file: File
  slotId: DocumentSlotId
  title: string
  required: boolean
  allowPdf?: boolean
  referenceNumber?: string
  expiryDate?: string
}): Promise<{ ok: true; document: VerifiedDocumentRecord } | { ok: false; error: string }> {
  const {
    file,
    slotId,
    title,
    required,
    allowPdf = true,
    referenceNumber,
    expiryDate,
  } = params

  if (file.size < MIN_DOC_SIZE_BYTES) {
    return {
      ok: false,
      error: `"${file.name}" is too small (${formatFileSize(file.size)}). Upload a clear, non-empty document at least 4 KB.`,
    }
  }

  if (file.size > MAX_DOC_SIZE_BYTES) {
    return {
      ok: false,
      error: `"${file.name}" exceeds the 5 MB limit (${formatFileSize(file.size)}). Please compress the file and retry.`,
    }
  }

  const buffer = await file.arrayBuffer()
  const headerBytes = new Uint8Array(buffer.slice(0, 16))
  const detectedFormat = detectBinaryFileHeader(headerBytes)

  if (!detectedFormat) {
    return {
      ok: false,
      error: `Verification failed for "${file.name}": file header signature is not a valid PDF, JPEG, or PNG document.`,
    }
  }

  if (!allowPdf && detectedFormat === 'PDF') {
    return {
      ok: false,
      error: `"${file.name}" is a PDF. Please upload a JPEG or PNG storefront photograph.`,
    }
  }

  let imageWidth: number | undefined
  let imageHeight: number | undefined
  let resolutionValid = true

  if (detectedFormat === 'JPEG' || detectedFormat === 'PNG') {
    const dims = await readImageDimensions(file)
    if (!dims || dims.width < 200 || dims.height < 200) {
      return {
        ok: false,
        error: `Image "${file.name}" is unreadable or too low-resolution (${dims ? `${dims.width}×${dims.height}px` : 'corrupted'}). Minimum resolution is 200×200px.`,
      }
    }
    imageWidth = dims.width
    imageHeight = dims.height
    resolutionValid = dims.width >= 200 && dims.height >= 200
  }

  const sha256Short = await computeSha256Short(buffer)

  return {
    ok: true,
    document: {
      slotId,
      title,
      required,
      fileName: file.name,
      mimeType: file.type || (detectedFormat === 'PDF' ? 'application/pdf' : `image/${detectedFormat.toLowerCase()}`),
      detectedFormat,
      fileSizeBytes: file.size,
      imageWidth,
      imageHeight,
      sha256Short,
      referenceNumber: referenceNumber?.trim().toUpperCase() || undefined,
      expiryDate: expiryDate || undefined,
      verificationState: 'FORMAT_VERIFIED',
      checks: {
        magicByteValid: true,
        sizeValid: true,
        resolutionValid,
        metadataValid: Boolean(!referenceNumber || referenceNumber.trim().length >= 5),
      },
      checkedAtIso: new Date().toISOString(),
    },
  }
}

function detectBinaryFileHeader(bytes: Uint8Array): 'PDF' | 'JPEG' | 'PNG' | null {
  return detectBinaryFormat(bytes)
}
