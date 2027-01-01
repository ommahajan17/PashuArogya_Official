import type { PharmacyProfile, VerificationStatus } from './pharmacy'

export type PharmacyAccountRole = 'PHARMACY_OWNER' | 'PHARMACIST'

export type DocumentSlotId =
  | 'drug-licence'
  | 'pharmacist-reg'
  | 'business-reg'
  | 'storefront-photo'

export type DocumentVerificationState =
  | 'FORMAT_VERIFIED'
  | 'VERIFIED'
  | 'REJECTED'

export interface DocumentCheckFlags {
  magicByteValid: boolean
  sizeValid: boolean
  resolutionValid: boolean
  metadataValid: boolean
}

export interface VerifiedDocumentRecord {
  slotId: DocumentSlotId
  title: string
  required: boolean
  fileName: string
  mimeType: string
  detectedFormat: 'PDF' | 'JPEG' | 'PNG'
  fileSizeBytes: number
  imageWidth?: number
  imageHeight?: number
  sha256Short: string
  referenceNumber?: string
  expiryDate?: string
  verificationState: DocumentVerificationState
  checks: DocumentCheckFlags
  checkedAtIso: string
}

export interface PharmacyRegistrationPayload {
  // Account Credentials
  username?: string
  email: string
  phone: string
  password: string
  accountRole: PharmacyAccountRole
  acceptedPolicy: boolean

  // Pharmacy Details
  pharmacyName: string
  pharmacyType: string
  emergencyAvailable: boolean
  establishmentYear?: string
  streetAddress: string
  villageOrTown: string
  taluka?: string
  district: string
  state: string
  pinCode: string
  operatingHours?: string

  // Owner & Qualified Pharmacist Details
  ownerName: string
  designation: string
  pharmacistName: string
  pharmacistCouncilRegNo: string
  ownerIdType: 'PAN' | 'PHARMACY_COUNCIL_ID' | 'UDYAM_ID'
  ownerIdMasked: string

  // Regulatory Licences & Verified Documents
  drugLicenseNumber: string
  licenseIssueDate?: string
  licenseExpiryDate: string
  issuingAuthority?: string
  businessRegNumber: string
  documents: VerifiedDocumentRecord[]
}

export interface PharmacyAuthSession {
  sessionId: string
  authMode: 'backend' | 'demo_local'
  userId: string
  username?: string
  email: string
  phone: string
  role: PharmacyAccountRole
  verificationStatus: VerificationStatus
  rejectionReason?: string
  profile: PharmacyProfile
  drugLicenseNumber?: string
  licenseIssueDate?: string
  licenseExpiryDate?: string
  issuingAuthority?: string
  businessRegNumber?: string
  pharmacistName?: string
  pharmacistCouncilRegNo?: string
  ownerIdType?: string
  ownerIdMasked?: string
  documents: VerifiedDocumentRecord[]
  registeredAtIso: string
  lastLoginAtIso: string
}

export interface AuthActionResult {
  ok: boolean
  message: string
  session?: PharmacyAuthSession
}
