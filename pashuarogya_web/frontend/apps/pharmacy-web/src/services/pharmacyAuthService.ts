import { MOCK_PHARMACY_DASHBOARD_DATA } from '../data/mockDashboardData'
import type {
  AuthActionResult,
  PharmacyAccountRole,
  PharmacyAuthSession,
  PharmacyRegistrationPayload,
  VerifiedDocumentRecord,
} from '../types/auth'
import type { VerificationStatus } from '../types/pharmacy'
import {
  isValidEmailAddress,
  isValidIndianPhone,
  isValidPinCode,
  normalizePhoneDigits,
  REGISTRATION_DOCUMENT_SLOTS,
  validateBusinessRegFormat,
  validateCouncilRegFormat,
  validateDrugLicenseFormat,
  validateLicenseDateRange,
  validatePasswordRules,
} from '../utils/documentVerification'
import { isBackendConfigured } from './pharmacyApi'

const SESSION_STORAGE_KEY = 'pashuarogya_pharmacy_auth_session_v1'
const DEMO_REGISTRY_KEY = 'pashuarogya_pharmacy_demo_accounts_v1'

interface StoredDemoAccount {
  userId: string
  username: string
  hasCustomPassword?: boolean
  email: string
  phoneDigits: string
  passwordHash: string
  role: PharmacyAccountRole
  verificationStatus: VerificationStatus
  rejectionReason?: string
  profile: PharmacyAuthSession['profile']
  drugLicenseNumber: string
  licenseIssueDate: string
  licenseExpiryDate: string
  issuingAuthority: string
  businessRegNumber: string
  pharmacistName: string
  pharmacistCouncilRegNo: string
  ownerIdType: string
  ownerIdMasked: string
  documents: VerifiedDocumentRecord[]
  registeredAtIso: string
  lastLoginAtIso: string
}

async function hashDemoCredential(email: string, secret: string): Promise<string> {
  const input = `${email.trim().toLowerCase()}::${secret}::pa-demo-salt-v1`
  try {
    if (typeof window !== 'undefined' && window.crypto?.subtle) {
      const encoded = new TextEncoder().encode(input)
      const digest = await window.crypto.subtle.digest('SHA-256', encoded)
      return Array.from(new Uint8Array(digest))
        .map((b) => b.toString(16).padStart(2, '0'))
        .join('')
    }
  } catch {
    // Fallback deterministic non-plaintext hash when SubtleCrypto is unavailable
  }
  let hash = 2166136261
  for (let i = 0; i < input.length; i += 1) {
    hash ^= input.charCodeAt(i)
    hash = Math.imul(hash, 16777619)
  }
  return `fnv1a-${(hash >>> 0).toString(16)}`
}

async function getSeededDemoAccounts(): Promise<StoredDemoAccount[]> {
  const verifiedHash = await hashDemoCredential(
    'demo.pharmacy@pashuarogya.example',
    'Pashu@2026',
  )
  const pendingHash = await hashDemoCredential(
    'pending.pharmacy@pashuarogya.example',
    'Pashu@2026',
  )

  const verifiedProfile = MOCK_PHARMACY_DASHBOARD_DATA.profile ?? {
    id: 'demo-pharmacy-001',
    pharmacyName: 'Rural Vet Pharmacy',
    ownerName: 'Rajesh Deshmukh (Demo Contact)',
    accountRole: 'Pharmacy Owner',
    phone: '+91 98000 00000',
    email: 'demo.pharmacy@pashuarogya.example',
    address: 'Market Yard Road, Baramati, Pune, Maharashtra - 413102',
    operatingHours: 'Mon–Sat: 08:30 AM – 08:30 PM | Sun: 09:00 AM – 02:00 PM',
    emergencyAvailable: true,
    pharmacyType: 'Rural Veterinary Medical Store',
    verificationStatus: 'VERIFIED' as VerificationStatus,
    streetAddress: 'Market Yard Road, Near Krishi Bhavan',
    villageOrTown: 'Baramati',
    taluka: 'Baramati',
    district: 'Pune',
    state: 'Maharashtra',
    pinCode: '413102',
    latitude: 18.1517,
    longitude: 74.5777,
  }

  return [
    {
      userId: 'demo-pharmacy-001',
      username: 'ruralvet',
      hasCustomPassword: false,
      email: 'demo.pharmacy@pashuarogya.example',
      phoneDigits: '9800000000',
      passwordHash: verifiedHash,
      role: 'PHARMACY_OWNER',
      verificationStatus: 'VERIFIED',
      profile: verifiedProfile,
      drugLicenseNumber: 'MH-PZ1-2024-88120',
      licenseIssueDate: '2024-04-01',
      licenseExpiryDate: '2029-03-31',
      issuingAuthority: 'Food & Drug Administration, Maharashtra',
      businessRegNumber: '27AAACR5055K1Z5',
      pharmacistName: 'Dr. Swapnil Kulkarni',
      pharmacistCouncilRegNo: 'MH-PCI-48219',
      ownerIdType: 'PAN',
      ownerIdMasked: 'AB•••••12K',
      documents: [
        {
          slotId: 'drug-licence',
          title: 'Retail / Veterinary Drug Licence (Form 20B / 21B / 21)',
          required: true,
          fileName: 'FDA_Form_20B_RuralVet_Baramati.pdf',
          mimeType: 'application/pdf',
          detectedFormat: 'PDF',
          fileSizeBytes: 248320,
          sha256Short: 'sha256:94b21e8c...a71c04',
          referenceNumber: 'MH-PZ1-2024-88120',
          expiryDate: '2029-03-31',
          verificationState: 'VERIFIED',
          checks: {
            magicByteValid: true,
            sizeValid: true,
            resolutionValid: true,
            metadataValid: true,
          },
          checkedAtIso: '2026-10-02T09:15:00.000Z',
        },
        {
          slotId: 'pharmacist-reg',
          title: 'State Pharmacy Council Registration Certificate',
          required: true,
          fileName: 'MSPC_Pharmacist_Certificate.pdf',
          mimeType: 'application/pdf',
          detectedFormat: 'PDF',
          fileSizeBytes: 184900,
          sha256Short: 'sha256:41f0c82a...3d99b1',
          referenceNumber: 'MH-PCI-48219',
          verificationState: 'VERIFIED',
          checks: {
            magicByteValid: true,
            sizeValid: true,
            resolutionValid: true,
            metadataValid: true,
          },
          checkedAtIso: '2026-10-02T09:15:00.000Z',
        },
        {
          slotId: 'business-reg',
          title: 'Business Registration / GST / Shop Act Certificate',
          required: true,
          fileName: 'GST_Registration_RuralVet.pdf',
          mimeType: 'application/pdf',
          detectedFormat: 'PDF',
          fileSizeBytes: 152100,
          sha256Short: 'sha256:7c812e9b...e50a22',
          referenceNumber: '27AAACR5055K1Z5',
          verificationState: 'VERIFIED',
          checks: {
            magicByteValid: true,
            sizeValid: true,
            resolutionValid: true,
            metadataValid: true,
          },
          checkedAtIso: '2026-10-02T09:15:00.000Z',
        },
      ],
      registeredAtIso: '2026-10-01T10:00:00.000Z',
      lastLoginAtIso: '2026-12-10T09:00:00.000Z',
    },
    {
      userId: 'demo-pharmacy-pending-002',
      username: 'sahyadrivet',
      hasCustomPassword: false,
      email: 'pending.pharmacy@pashuarogya.example',
      phoneDigits: '9822011223',
      passwordHash: pendingHash,
      role: 'PHARMACY_OWNER',
      verificationStatus: 'UNDER_REVIEW',
      profile: {
        id: 'demo-pharmacy-pending-002',
        pharmacyName: 'Sahyadri Vet Dispensary',
        ownerName: 'Mahesh Pawar (Demo Applicant)',
        accountRole: 'Pharmacy Owner',
        phone: '+91 98220 11223',
        email: 'pending.pharmacy@pashuarogya.example',
        address: 'Station Road, Sangli, Maharashtra - 416416',
        operatingHours: 'Mon–Sat: 09:00 AM – 08:00 PM | Sun: Closed',
        emergencyAvailable: false,
        pharmacyType: 'District Veterinary Chemist',
        verificationStatus: 'UNDER_REVIEW',
        streetAddress: 'Station Road, Near APMC Gate',
        villageOrTown: 'Sangli',
        taluka: 'Miraj',
        district: 'Sangli',
        state: 'Maharashtra',
        pinCode: '416416',
        latitude: 16.8524,
        longitude: 74.5815,
      },
      drugLicenseNumber: 'MH-SNG-2025-11904',
      licenseIssueDate: '2025-01-15',
      licenseExpiryDate: '2030-01-14',
      issuingAuthority: 'Food & Drug Administration, Sangli Division',
      businessRegNumber: '27AABCS1429B1Z2',
      pharmacistName: 'Sunita Patil',
      pharmacistCouncilRegNo: 'MH-PCI-55104',
      ownerIdType: 'PAN',
      ownerIdMasked: 'BF•••••90P',
      documents: [
        {
          slotId: 'drug-licence',
          title: 'Retail / Veterinary Drug Licence (Form 20B / 21B / 21)',
          required: true,
          fileName: 'Sahyadri_Drug_License_20B.pdf',
          mimeType: 'application/pdf',
          detectedFormat: 'PDF',
          fileSizeBytes: 215400,
          sha256Short: 'sha256:6b12f90e...19c4ab',
          referenceNumber: 'MH-SNG-2025-11904',
          expiryDate: '2030-01-14',
          verificationState: 'FORMAT_VERIFIED',
          checks: {
            magicByteValid: true,
            sizeValid: true,
            resolutionValid: true,
            metadataValid: true,
          },
          checkedAtIso: '2026-12-12T11:30:00.000Z',
        },
        {
          slotId: 'pharmacist-reg',
          title: 'State Pharmacy Council Registration Certificate',
          required: true,
          fileName: 'Sunita_Patil_Council_Reg.pdf',
          mimeType: 'application/pdf',
          detectedFormat: 'PDF',
          fileSizeBytes: 173200,
          sha256Short: 'sha256:2e09d441...81b3cf',
          referenceNumber: 'MH-PCI-55104',
          verificationState: 'FORMAT_VERIFIED',
          checks: {
            magicByteValid: true,
            sizeValid: true,
            resolutionValid: true,
            metadataValid: true,
          },
          checkedAtIso: '2026-12-12T11:30:00.000Z',
        },
        {
          slotId: 'business-reg',
          title: 'Business Registration / GST / Shop Act Certificate',
          required: true,
          fileName: 'Sahyadri_GST_Certificate.pdf',
          mimeType: 'application/pdf',
          detectedFormat: 'PDF',
          fileSizeBytes: 141800,
          sha256Short: 'sha256:58a3110d...f0921a',
          referenceNumber: '27AABCS1429B1Z2',
          verificationState: 'FORMAT_VERIFIED',
          checks: {
            magicByteValid: true,
            sizeValid: true,
            resolutionValid: true,
            metadataValid: true,
          },
          checkedAtIso: '2026-12-12T11:30:00.000Z',
        },
      ],
      registeredAtIso: '2026-12-12T11:30:00.000Z',
      lastLoginAtIso: '2026-12-12T11:30:00.000Z',
    },
  ]
}

async function loadDemoAccounts(): Promise<StoredDemoAccount[]> {
  const seeded = await getSeededDemoAccounts()
  try {
    const raw = window.localStorage.getItem(DEMO_REGISTRY_KEY)
    if (!raw) {
      window.localStorage.setItem(DEMO_REGISTRY_KEY, JSON.stringify(seeded))
      return seeded
    }
    const parsed = JSON.parse(raw) as StoredDemoAccount[]
    if (!Array.isArray(parsed) || parsed.length === 0) {
      window.localStorage.setItem(DEMO_REGISTRY_KEY, JSON.stringify(seeded))
      return seeded
    }
    let changed = false
    const merged = parsed.map((item) => {
      const seed = seeded.find((s) => s.userId === item.userId)
      if (!seed) {
        if (item.username) return item
        changed = true
        return {
          ...item,
          username: buildFallbackUsername(item.email),
        }
      }
      const nextUsername = item.username?.trim() ? item.username : seed.username
      const nextHash = item.hasCustomPassword ? item.passwordHash : seed.passwordHash
      if (nextUsername !== item.username || nextHash !== item.passwordHash) {
        changed = true
        return {
          ...item,
          username: nextUsername,
          passwordHash: nextHash,
        }
      }
      return item
    })
    for (const seed of seeded) {
      if (!merged.some((item) => item.userId === seed.userId)) {
        merged.push(seed)
        changed = true
      }
    }
    if (changed) {
      saveDemoAccounts(merged)
    }
    return merged
  } catch {
    return seeded
  }
}

function buildFallbackUsername(email: string): string {
  const prefix = email.split('@')[0] || 'pharmacy'
  const cleaned = prefix.toLowerCase().replace(/[^a-z0-9._-]/g, '')
  return cleaned.length >= 3 ? cleaned : `pharm${cleaned || 'user'}`
}

function buildUniqueDemoUsername(
  preferred: string | undefined,
  email: string,
  existingAccounts: StoredDemoAccount[],
): string {
  const rawBase = (preferred?.trim() || buildFallbackUsername(email))
    .toLowerCase()
    .replace(/[^a-z0-9._-]/g, '')
  const base = rawBase.length >= 3 ? rawBase.slice(0, 24) : `pharm${rawBase || 'store'}`
  let candidate = base
  let suffix = 1
  while (
    existingAccounts.some(
      (acc) => acc.username?.toLowerCase() === candidate.toLowerCase(),
    )
  ) {
    suffix += 1
    candidate = `${base}${suffix}`
  }
  return candidate
}

function saveDemoAccounts(accounts: StoredDemoAccount[]) {
  try {
    window.localStorage.setItem(DEMO_REGISTRY_KEY, JSON.stringify(accounts))
  } catch {
    // Ignore storage quota errors
  }
}

function toSession(
  account: StoredDemoAccount,
  authMode: 'backend' | 'demo_local',
): PharmacyAuthSession {
  return {
    sessionId: `sess-${Date.now().toString(36)}`,
    authMode,
    userId: account.userId,
    username: account.username,
    email: account.email,
    phone: account.profile.phone,
    role: account.role,
    verificationStatus: account.verificationStatus,
    rejectionReason: account.rejectionReason,
    profile: {
      ...account.profile,
      verificationStatus: account.verificationStatus,
    },
    drugLicenseNumber: account.drugLicenseNumber,
    licenseIssueDate: account.licenseIssueDate,
    licenseExpiryDate: account.licenseExpiryDate,
    issuingAuthority: account.issuingAuthority,
    businessRegNumber: account.businessRegNumber,
    pharmacistName: account.pharmacistName,
    pharmacistCouncilRegNo: account.pharmacistCouncilRegNo,
    ownerIdType: account.ownerIdType,
    ownerIdMasked: account.ownerIdMasked,
    documents: account.documents,
    registeredAtIso: account.registeredAtIso,
    lastLoginAtIso: new Date().toISOString(),
  }
}

function persistActiveSession(session: PharmacyAuthSession | null) {
  try {
    if (!session) {
      window.sessionStorage.removeItem(SESSION_STORAGE_KEY)
    } else {
      window.sessionStorage.setItem(SESSION_STORAGE_KEY, JSON.stringify(session))
    }
  } catch {
    // Ignore storage errors
  }
}

export function isAuthorizedPharmacyRole(role: PharmacyAccountRole | string): boolean {
  return role === 'PHARMACY_OWNER' || role === 'PHARMACIST'
}

export async function restorePharmacySession(): Promise<PharmacyAuthSession | null> {
  if (isBackendConfigured()) {
    try {
      const base = import.meta.env.VITE_API_BASE_URL!.trim().replace(/\/+$/, '')
      const response = await fetch(`${base}/api/pharmacy/auth/me`, {
        method: 'GET',
        headers: { Accept: 'application/json' },
        credentials: 'include',
      })
      if (!response.ok) {
        return null
      }
      return (await response.json()) as PharmacyAuthSession
    } catch {
      return null
    }
  }

  try {
    const raw = window.sessionStorage.getItem(SESSION_STORAGE_KEY)
    if (!raw) return null
    const parsed = JSON.parse(raw) as PharmacyAuthSession
    if (!parsed || !parsed.userId || !parsed.profile) {
      return null
    }
    const accounts = await loadDemoAccounts()
    const latest = accounts.find((acc) => acc.userId === parsed.userId)
    if (latest) {
      const synced = toSession(latest, 'demo_local')
      persistActiveSession(synced)
      return synced
    }
    return parsed
  } catch {
    return null
  }
}

export async function signInPharmacyAccount(params: {
  identifier: string
  password: string
}): Promise<AuthActionResult> {
  const identifier = params.identifier.trim()
  const password = params.password

  if (!identifier) {
    return { ok: false, message: 'Enter your username, email address, or mobile number.' }
  }
  if (!password) {
    return { ok: false, message: 'Enter your password.' }
  }

  if (isBackendConfigured()) {
    try {
      const base = import.meta.env.VITE_API_BASE_URL!.trim().replace(/\/+$/, '')
      const response = await fetch(`${base}/api/pharmacy/auth/login`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Accept: 'application/json',
        },
        credentials: 'include',
        body: JSON.stringify({ identifier, password }),
      })

      if (response.status === 401) {
        return { ok: false, message: 'Invalid email/mobile number or password.' }
      }
      if (response.status === 403) {
        return {
          ok: false,
          message: 'This account does not have Veterinary Pharmacy authorization.',
        }
      }
      if (!response.ok) {
        return {
          ok: false,
          message: `Sign-in failed (HTTP ${response.status}). Please retry.`,
        }
      }

      const session = (await response.json()) as PharmacyAuthSession
      return { ok: true, message: 'Signed in successfully.', session }
    } catch {
      return {
        ok: false,
        message: 'Could not reach the authentication server. Verify backend availability.',
      }
    }
  }

  const normalizedIdentifier = identifier.toLowerCase()
  const normalizedPhone = normalizePhoneDigits(identifier)
  const accounts = await loadDemoAccounts()

  const account = accounts.find(
    (item) =>
      item.username?.toLowerCase() === normalizedIdentifier ||
      item.email.toLowerCase() === normalizedIdentifier ||
      (normalizedPhone.length >= 10 && item.phoneDigits === normalizedPhone),
  )

  if (!account) {
    return {
      ok: false,
      message:
        'No pharmacy account found for those credentials. Register your store if you are new.',
    }
  }

  const candidateHash = await hashDemoCredential(account.email, password)
  if (candidateHash !== account.passwordHash) {
    return { ok: false, message: 'Incorrect password. Please verify and try again.' }
  }

  if (!isAuthorizedPharmacyRole(account.role)) {
    return {
      ok: false,
      message: 'Access denied: only authorized Pharmacy Owners or Pharmacists can sign in.',
    }
  }

  const updatedAccounts = accounts.map((acc) =>
    acc.userId === account.userId
      ? { ...acc, lastLoginAtIso: new Date().toISOString() }
      : acc,
  )
  saveDemoAccounts(updatedAccounts)

  const session = toSession(account, 'demo_local')
  persistActiveSession(session)

  return {
    ok: true,
    message: `Signed in as ${account.profile.pharmacyName}.`,
    session,
  }
}

export async function registerPharmacyAccount(
  payload: PharmacyRegistrationPayload,
): Promise<AuthActionResult> {
  if (!isValidEmailAddress(payload.email)) {
    return { ok: false, message: 'Enter a valid email address.' }
  }
  if (!isValidIndianPhone(payload.phone)) {
    return { ok: false, message: 'Enter a valid 10-digit Indian mobile number.' }
  }
  if (!validatePasswordRules(payload.password).valid) {
    return {
      ok: false,
      message: 'Password must be at least 8 characters with uppercase, lowercase, and a number.',
    }
  }
  if (!payload.acceptedPolicy) {
    return {
      ok: false,
      message: 'Please accept the Veterinary Medicine Availability & Stewardship policy.',
    }
  }
  if (!payload.pharmacyName.trim() || !payload.district.trim() || !payload.state.trim()) {
    return { ok: false, message: 'Complete all required pharmacy name and location fields.' }
  }
  if (!isValidPinCode(payload.pinCode)) {
    return { ok: false, message: 'Enter a valid 6-digit Indian PIN code.' }
  }
  if (
    !payload.ownerName.trim() ||
    !payload.pharmacistName.trim() ||
    !validateCouncilRegFormat(payload.pharmacistCouncilRegNo)
  ) {
    return { ok: false, message: 'Complete valid owner and registered pharmacist details.' }
  }
  if (!validateDrugLicenseFormat(payload.drugLicenseNumber)) {
    return { ok: false, message: 'Enter a valid Drug Licence number (e.g. MH-PZ1-2024-88120).' }
  }
  if (!validateBusinessRegFormat(payload.businessRegNumber)) {
    return { ok: false, message: 'Enter a valid GSTIN or Business Registration number.' }
  }

  const dateValidation = validateLicenseDateRange(
    payload.licenseIssueDate,
    payload.licenseExpiryDate,
  )
  if (dateValidation.issueError || dateValidation.expiryError) {
    return {
      ok: false,
      message: dateValidation.expiryError || dateValidation.issueError || 'Invalid licence dates.',
    }
  }

  const requiredSlots = REGISTRATION_DOCUMENT_SLOTS.filter((slot) => slot.required)
  for (const slot of requiredSlots) {
    const matchedDoc = payload.documents.find((d) => d.slotId === slot.id)
    if (
      !matchedDoc ||
      !matchedDoc.checks.magicByteValid ||
      !matchedDoc.checks.sizeValid ||
      !matchedDoc.checks.resolutionValid
    ) {
      return {
        ok: false,
        message: `Verified upload missing for required document: ${slot.title}.`,
      }
    }
  }

  if (isBackendConfigured()) {
    try {
      const base = import.meta.env.VITE_API_BASE_URL!.trim().replace(/\/+$/, '')
      const response = await fetch(`${base}/api/pharmacy/auth/register`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Accept: 'application/json',
        },
        credentials: 'include',
        body: JSON.stringify(payload),
      })
      if (!response.ok) {
        return {
          ok: false,
          message: `Registration failed (HTTP ${response.status}). Check inputs and retry.`,
        }
      }
      const session = (await response.json()) as PharmacyAuthSession
      return {
        ok: true,
        message: 'Pharmacy registered and submitted for admin verification.',
        session,
      }
    } catch {
      return {
        ok: false,
        message: 'Could not reach the registration service. Verify server connectivity.',
      }
    }
  }

  const accounts = await loadDemoAccounts()
  const emailLower = payload.email.trim().toLowerCase()
  const phoneDigits = normalizePhoneDigits(payload.phone)
  const licenseUpper = payload.drugLicenseNumber.trim().toUpperCase()

  if (accounts.some((acc) => acc.email.toLowerCase() === emailLower)) {
    return {
      ok: false,
      message: 'An account with this email address already exists. Please sign in instead.',
    }
  }
  if (accounts.some((acc) => acc.phoneDigits === phoneDigits)) {
    return {
      ok: false,
      message: 'A pharmacy account with this mobile number already exists.',
    }
  }
  if (accounts.some((acc) => acc.drugLicenseNumber.toUpperCase() === licenseUpper)) {
    return {
      ok: false,
      message: 'This Drug Licence number is already registered with PashuArogya.',
    }
  }

  const passwordHash = await hashDemoCredential(emailLower, payload.password)
  const nowIso = new Date().toISOString()
  const newUserId = `pharm-${Date.now().toString(36)}`
  const username = buildUniqueDemoUsername(payload.username, emailLower, accounts)
  const fullAddress = [
    payload.streetAddress.trim(),
    payload.villageOrTown.trim(),
    payload.district.trim(),
    `${payload.state.trim()} - ${payload.pinCode.trim()}`,
  ]
    .filter(Boolean)
    .join(', ')

  const newAccount: StoredDemoAccount = {
    userId: newUserId,
    username,
    hasCustomPassword: true,
    email: emailLower,
    phoneDigits,
    passwordHash,
    role: payload.accountRole,
    verificationStatus: 'UNDER_REVIEW',
    profile: {
      id: newUserId,
      pharmacyName: payload.pharmacyName.trim(),
      ownerName: payload.ownerName.trim(),
      accountRole:
        payload.accountRole === 'PHARMACY_OWNER'
          ? 'Pharmacy Owner'
          : 'Managing Pharmacist',
      phone: `+91 ${phoneDigits.slice(0, 5)} ${phoneDigits.slice(5)}`,
      email: emailLower,
      address: fullAddress,
      operatingHours:
        payload.operatingHours?.trim() ||
        'Mon–Sat: 09:00 AM – 08:30 PM | Sun: 09:30 AM – 01:30 PM',
      emergencyAvailable: payload.emergencyAvailable,
      pharmacyType: payload.pharmacyType.trim(),
      verificationStatus: 'UNDER_REVIEW',
      streetAddress: payload.streetAddress.trim(),
      villageOrTown: payload.villageOrTown.trim(),
      taluka: payload.taluka?.trim() || '',
      district: payload.district.trim(),
      state: payload.state.trim(),
      pinCode: payload.pinCode.trim(),
      latitude: null,
      longitude: null,
      weeklySchedule: [
        { day: 'Monday', isClosed: false, openTime: '09:00', closeTime: '20:30' },
        { day: 'Tuesday', isClosed: false, openTime: '09:00', closeTime: '20:30' },
        { day: 'Wednesday', isClosed: false, openTime: '09:00', closeTime: '20:30' },
        { day: 'Thursday', isClosed: false, openTime: '09:00', closeTime: '20:30' },
        { day: 'Friday', isClosed: false, openTime: '09:00', closeTime: '20:30' },
        { day: 'Saturday', isClosed: false, openTime: '09:00', closeTime: '20:30' },
        { day: 'Sunday', isClosed: false, openTime: '09:30', closeTime: '13:30' },
      ],
      temporaryClosure: {
        isTemporarilyClosed: false,
        reason: '',
        reopenDate: '',
      },
    },
    drugLicenseNumber: licenseUpper,
    licenseIssueDate: payload.licenseIssueDate?.trim() || '',
    licenseExpiryDate: payload.licenseExpiryDate,
    issuingAuthority:
      payload.issuingAuthority?.trim() || 'State Food & Drug Administration',
    businessRegNumber: payload.businessRegNumber.trim().toUpperCase(),
    pharmacistName: payload.pharmacistName.trim(),
    pharmacistCouncilRegNo: payload.pharmacistCouncilRegNo.trim().toUpperCase(),
    ownerIdType: payload.ownerIdType,
    ownerIdMasked: payload.ownerIdMasked,
    documents: payload.documents.map((doc) => ({
      ...doc,
      verificationState: 'FORMAT_VERIFIED',
    })),
    registeredAtIso: nowIso,
    lastLoginAtIso: nowIso,
  }

  saveDemoAccounts([newAccount, ...accounts])
  const session = toSession(newAccount, 'demo_local')
  persistActiveSession(session)

  return {
    ok: true,
    message:
      'Registration submitted! Documents passed format and integrity verification and are queued for admin review.',
    session,
  }
}

export async function replaceVerifiedDocumentInSession(
  session: PharmacyAuthSession,
  updatedDoc: VerifiedDocumentRecord,
): Promise<AuthActionResult> {
  if (session.authMode !== 'demo_local') {
    return {
      ok: false,
      message: 'Document replacement API endpoint is not yet connected on the backend service.',
    }
  }

  const accounts = await loadDemoAccounts()
  const target = accounts.find((acc) => acc.userId === session.userId)
  if (!target) {
    return { ok: false, message: 'Active session account could not be located.' }
  }

  const existingIndex = target.documents.findIndex(
    (d) => d.slotId === updatedDoc.slotId,
  )
  const nextDocs =
    existingIndex >= 0
      ? target.documents.map((d, idx) => (idx === existingIndex ? updatedDoc : d))
      : [...target.documents, updatedDoc]

  const nextStatus: VerificationStatus =
    target.verificationStatus === 'REJECTED'
      ? 'UNDER_REVIEW'
      : target.verificationStatus

  const updatedAccount: StoredDemoAccount = {
    ...target,
    verificationStatus: nextStatus,
    rejectionReason: nextStatus === 'UNDER_REVIEW' ? undefined : target.rejectionReason,
    documents: nextDocs,
  }

  saveDemoAccounts(
    accounts.map((acc) => (acc.userId === session.userId ? updatedAccount : acc)),
  )

  const nextSession = toSession(updatedAccount, 'demo_local')
  persistActiveSession(nextSession)

  return {
    ok: true,
    message: `${updatedDoc.title} verified and updated.`,
    session: nextSession,
  }
}

export async function simulateDemoVerificationTransition(
  session: PharmacyAuthSession,
  nextStatus: VerificationStatus,
  rejectionReason?: string,
): Promise<AuthActionResult> {
  if (isBackendConfigured() || session.authMode !== 'demo_local') {
    return {
      ok: false,
      message: 'Verification status can only be changed by platform administrators on the backend.',
    }
  }

  const accounts = await loadDemoAccounts()
  const target = accounts.find((acc) => acc.userId === session.userId)
  if (!target) {
    return { ok: false, message: 'Demo pharmacy account not found.' }
  }

  const updatedDocs: VerifiedDocumentRecord[] = target.documents.map((doc) => ({
    ...doc,
    verificationState:
      nextStatus === 'VERIFIED'
        ? 'VERIFIED'
        : nextStatus === 'REJECTED'
          ? 'REJECTED'
          : 'FORMAT_VERIFIED',
  }))

  const updatedAccount: StoredDemoAccount = {
    ...target,
    verificationStatus: nextStatus,
    rejectionReason: nextStatus === 'REJECTED' ? rejectionReason : undefined,
    profile: {
      ...target.profile,
      verificationStatus: nextStatus,
    },
    documents: updatedDocs,
  }

  saveDemoAccounts(
    accounts.map((acc) => (acc.userId === session.userId ? updatedAccount : acc)),
  )

  const nextSession = toSession(updatedAccount, 'demo_local')
  persistActiveSession(nextSession)

  return {
    ok: true,
    message:
      nextStatus === 'VERIFIED'
        ? 'Demo verification completed. Full Pharmacy Portal access unlocked.'
        : `Demo status set to ${nextStatus}.`,
    session: nextSession,
  }
}

export async function updateDemoAccountCredentials(
  session: PharmacyAuthSession,
  params: {
    currentPassword: string
    nextUsername?: string
    nextPassword?: string
  },
): Promise<AuthActionResult> {
  if (isBackendConfigured() || session.authMode !== 'demo_local') {
    return {
      ok: false,
      message:
        'Username and password updates require an active Firebase Authentication backend session.',
    }
  }

  const currentPassword = params.currentPassword
  if (!currentPassword) {
    return { ok: false, message: 'Enter your current password to confirm this change.' }
  }

  const accounts = await loadDemoAccounts()
  const target = accounts.find((acc) => acc.userId === session.userId)
  if (!target) {
    return { ok: false, message: 'Active pharmacy account was not found in local demo registry.' }
  }

  const currentHash = await hashDemoCredential(target.email, currentPassword)
  if (currentHash !== target.passwordHash) {
    return { ok: false, message: 'Current password is incorrect.' }
  }

  const requestedUsername = params.nextUsername?.trim()
  let nextUsername = target.username
  if (requestedUsername && requestedUsername !== target.username) {
    if (!/^[a-zA-Z0-9._-]{3,30}$/.test(requestedUsername)) {
      return {
        ok: false,
        message: 'Username must be 3–30 characters using letters, numbers, dots, underscores, or hyphens.',
      }
    }
    const duplicate = accounts.some(
      (acc) =>
        acc.userId !== target.userId &&
        (acc.username?.toLowerCase() === requestedUsername.toLowerCase() ||
          acc.email.toLowerCase() === requestedUsername.toLowerCase()),
    )
    if (duplicate) {
      return { ok: false, message: 'That username is already used by another pharmacy account.' }
    }
    nextUsername = requestedUsername
  }

  const requestedPassword = params.nextPassword || ''
  let nextPasswordHash = target.passwordHash
  let hasCustomPassword = target.hasCustomPassword
  if (requestedPassword) {
    if (!validatePasswordRules(requestedPassword).valid) {
      return {
        ok: false,
        message: 'New password must be at least 8 characters with uppercase, lowercase, and a number.',
      }
    }
    if (requestedPassword === currentPassword) {
      return { ok: false, message: 'New password must be different from the current password.' }
    }
    nextPasswordHash = await hashDemoCredential(target.email, requestedPassword)
    hasCustomPassword = true
  }

  if (nextUsername === target.username && nextPasswordHash === target.passwordHash) {
    return { ok: false, message: 'No username or password changes were entered.' }
  }

  const updatedAccount: StoredDemoAccount = {
    ...target,
    username: nextUsername,
    passwordHash: nextPasswordHash,
    hasCustomPassword,
  }

  saveDemoAccounts(
    accounts.map((acc) => (acc.userId === session.userId ? updatedAccount : acc)),
  )

  const nextSession = toSession(updatedAccount, 'demo_local')
  persistActiveSession(nextSession)

  return {
    ok: true,
    message: 'Login credentials updated cleanly in your local demo session.',
    session: nextSession,
  }
}

export async function signOutPharmacyAccount(): Promise<void> {
  if (isBackendConfigured()) {
    try {
      const base = import.meta.env.VITE_API_BASE_URL!.trim().replace(/\/+$/, '')
      await fetch(`${base}/api/pharmacy/auth/logout`, {
        method: 'POST',
        credentials: 'include',
      })
    } catch {
      // Proceed with local cleanup even if logout network call fails
    }
  }
  persistActiveSession(null)
}
