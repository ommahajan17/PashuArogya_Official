/**
 * Shared TypeScript contracts aligned with the currently supplied Spring Boot API.
 * Keep these types synchronized with backend DTOs/OpenAPI; they never replace server authorization.
 */

export type AccountRole =
  | 'FARMER'
  | 'VETERINARIAN'
  | 'GOSHALA'
  | 'PHARMACY'
  | 'ADMIN'

export type AccountStatus = 'ACTIVE' | 'PENDING' | 'SUSPENDED' | 'DEACTIVATED'

export type VerificationStatus =
  | 'NOT_REQUIRED'
  | 'PENDING'
  | 'UNDER_REVIEW'
  | 'VERIFIED'
  | 'REJECTED'
  | 'SUSPENDED'

export interface ApiResponse<T> {
  success: boolean
  message: string
  data: T
  timestamp: string
  requestId: string
}

export interface FieldErrorDetail {
  field: string
  code: string
  message: string
}

export interface ApiErrorResponse {
  timestamp: string
  status: number
  code: string
  message: string
  path: string
  requestId: string
  fieldErrors: FieldErrorDetail[]
}

/** Spring Data Page response used by paginated backend endpoints. */
export interface PageResponse<T> {
  content: T[]
  totalElements: number
  totalPages: number
  size: number
  number: number
  first: boolean
  last: boolean
  numberOfElements: number
  empty: boolean
}

export interface HealthPayload {
  status: 'UP'
  applicationName: string
}

export interface IdentityUserResponse {
  id: string
  fullName: string
  email: string | null
  mobile: string | null
  language: string | null
  role: AccountRole
  accountStatus: AccountStatus
  verificationStatus: VerificationStatus
  createdAt: string
}

export interface AdminUserResponse {
  id: string
  fullName: string
  email: string | null
  mobile: string | null
  role: AccountRole
  accountStatus: AccountStatus
  verificationStatus: VerificationStatus
  createdAt: string
}

/** Exact request fields from ProfileDtos.PharmacyProfileRequest. */
export interface PharmacyProfileRequest {
  name: string
  ownerName?: string | null
  phone?: string | null
  email?: string | null
  address?: string | null
  licenseNumber: string
  openingTime?: string | null
  closingTime?: string | null
  emergencyAvailable: boolean
  latitude?: number | null
  longitude?: number | null
}

export interface PharmacyInventoryItem {
  id: string
  medicine_id: string
  name: string
  generic_name: string | null
  strength: string | null
  stock_quantity: number
  availability_status: 'IN_STOCK' | 'LOW_STOCK' | 'OUT_OF_STOCK'
  last_updated: string
}
