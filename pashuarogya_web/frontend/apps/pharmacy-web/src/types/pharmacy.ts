export type PharmacyRoute =
  | 'dashboard'
  | 'medicines'
  | 'inventory'
  | 'farmer-requests'
  | 'prescriptions'
  | 'sales'
  | 'pharmacy-profile'
  | 'location-hours'
  | 'notifications'
  | 'settings'
  | 'help-support'

export type VerificationStatus =
  | 'PENDING'
  | 'UNDER_REVIEW'
  | 'VERIFIED'
  | 'REJECTED'
  | 'SUSPENDED'
  | 'UNAVAILABLE'

export type AvailabilityStatus = 'IN_STOCK' | 'LOW_STOCK' | 'OUT_OF_STOCK' | 'UNKNOWN'

export type InquiryStatus = 'PENDING' | 'RESPONDED' | 'RESOLVED'

export type DataConnectionStatus = 'loading' | 'ready' | 'demo' | 'backend_unavailable' | 'error'

export interface TrendMetric {
  deltaPercent: number
  label: string
}

export type DayOfWeek =
  | 'Monday'
  | 'Tuesday'
  | 'Wednesday'
  | 'Thursday'
  | 'Friday'
  | 'Saturday'
  | 'Sunday'

export interface WeeklyOperatingDay {
  day: DayOfWeek
  isClosed: boolean
  openTime: string
  closeTime: string
}

export interface PharmacyTemporaryClosure {
  isTemporarilyClosed: boolean
  reason?: string
  reopenDate?: string
}

export interface PharmacyProfile {
  id: string
  pharmacyName: string
  ownerName: string
  accountRole: string
  phone: string
  email: string
  address: string
  operatingHours: string
  emergencyAvailable: boolean
  pharmacyType: string
  verificationStatus: VerificationStatus
  streetAddress?: string
  villageOrTown?: string
  taluka?: string
  district?: string
  state?: string
  pinCode?: string
  latitude?: number | null
  longitude?: number | null
  weeklySchedule?: WeeklyOperatingDay[]
  temporaryClosure?: PharmacyTemporaryClosure
}

export interface MedicineRecord {
  id: string
  medicineName: string
  genericName: string
  category: string
  form: string
  strength: string
  availabilityStatus: AvailabilityStatus
  lastUpdated: string
  pharmacyId: string
  price?: number
  discountPercent?: number
  priceUnit?: string
  brandName?: string
  packSize?: string
  packagingType?: string
  targetSpecies?: string
  prescriptionRequired?: boolean
  shelfLife?: string
  packagingDate?: string
  expiryDate?: string
  countryOfOrigin?: string
  storageInstructions?: string
  stockQuantity?: number
  stockUnit?: string
  batchNumber?: string
  description?: string
  imageUrl?: string
  isArchived?: boolean
  archivedAt?: string
}

export interface MedicineUpdateRecord {
  id: string
  medicineName: string
  previousStatus?: AvailabilityStatus
  currentStatus: AvailabilityStatus
  updatedOn: string
}

export type InquiryFulfillmentMethod = 'PICKUP' | 'DELIVERY' | 'INFO_ONLY'

export type InquiryDeliveryStatus =
  | 'NOT_SCHEDULED'
  | 'READY_FOR_PICKUP'
  | 'PICKED_UP'
  | 'SCHEDULED'
  | 'OUT_FOR_DELIVERY'
  | 'DELIVERED'

export interface InquiryRequestedMedicine {
  medicineName: string
  requestedQuantity?: string
  availabilitySnapshot?: AvailabilityStatus
}

export interface InquiryFulfillmentUpdate {
  fulfillmentMethod?: InquiryFulfillmentMethod
  deliveryStatus?: InquiryDeliveryStatus
  deliveryAddress?: string
  scheduleWindow?: string
  deliveryCharge?: string
  dispatchNote?: string
  requestedMedicines?: InquiryRequestedMedicine[]
  autoSyncWithStock?: boolean
}

export interface FarmerInquiryRecord {
  inquiryId: string
  medicineName: string
  requestedMedicines?: InquiryRequestedMedicine[]
  receivedOn: string
  status?: InquiryStatus
  autoSyncWithStock?: boolean
  farmerName?: string
  farmerPhone?: string
  farmerLocation?: string
  requestedQuantity?: string
  message?: string
  receivedAtIso?: string
  pharmacyResponse?: string
  respondedAt?: string
  resolvedAt?: string
  fulfillmentMethod?: InquiryFulfillmentMethod
  deliveryStatus?: InquiryDeliveryStatus
  deliveryAddress?: string
  scheduleWindow?: string
  deliveryCharge?: string
  dispatchNote?: string
}

export type PrescriptionStatus =
  | 'PENDING_REVIEW'
  | 'ACCEPTED'
  | 'PARTIALLY_AVAILABLE'
  | 'READY_FOR_PICKUP'
  | 'DISPENSED'
  | 'REJECTED'

export type PrescriptionFulfillmentOption = 'AVAILABLE' | 'PARTIAL' | 'UNAVAILABLE'

export interface PrescribedMedicineItem {
  itemId: string
  medicineName: string
  genericName?: string
  dosage: string
  frequency: string
  duration: string
  prescribedQuantity: number
  quantityUnit: string
  fulfillmentStatus: PrescriptionFulfillmentOption
  dispenseQuantity: number
  batchNumber?: string
  expiryDate?: string
  notes?: string
  availabilitySnapshot?: AvailabilityStatus
}

export interface PrescriptionHistoryEntry {
  id: string
  action: string
  status: PrescriptionStatus
  timestamp: string
  actor: string
  note?: string
}

export interface FarmerNotificationEntry {
  id: string
  eventType: Exclude<PrescriptionStatus, 'PENDING_REVIEW'>
  message: string
  sentAt: string
  deliveryState: 'QUEUED_DEMO' | 'PENDING_BACKEND' | 'SENT'
}

export interface PrescriptionRequestRecord {
  prescriptionId: string
  farmerName: string
  farmerPhone: string
  farmerLocation: string
  animalDetails: {
    species: string
    breed?: string
    age?: string
    weight?: string
    tagNumber?: string
    diagnosis?: string
  }
  veterinarian: {
    name: string
    licenseNo: string
    clinicName: string
    phone?: string
  }
  prescribedDate: string
  prescribedAtIso: string
  validUntil?: string
  status: PrescriptionStatus
  autoSyncWithStock?: boolean
  respondedAt?: string
  attachment: {
    kind: 'image' | 'pdf'
    title: string
    fileName: string
    url?: string
    issuedNotes?: string
  }
  prescribedMedicines: PrescribedMedicineItem[]
  rejectionReason?: string
  pharmacistNotes?: string
  dispensedAt?: string
  history: PrescriptionHistoryEntry[]
  farmerNotifications: FarmerNotificationEntry[]
}

export interface DispensingHistoryItem {
  medicineName: string
  quantityDispensed: number
  quantityUnit: string
  batchNumber: string
  expiryDate: string
  remainingStock: number | null
}

export interface DispensingHistoryRecord {
  id: string
  prescriptionId: string
  farmerName: string
  animalSummary: string
  dispensedAt: string
  items: DispensingHistoryItem[]
  pharmacistNote?: string
}

export type SaleSource = 'PRESCRIPTION' | 'FARMER_REQUEST' | 'COUNTER'

export type SalePaymentMethod = 'CASH' | 'UPI' | 'CARD'

export type SalePaymentStatus = 'PAID' | 'PENDING'

export interface SaleLineItem {
  medicineId?: string
  medicineName: string
  form?: string
  quantity: number
  unitLabel?: string
  unitMrp: number
  discountPercent: number
  unitFinalPrice: number
  lineMrpTotal: number
  lineFinalTotal: number
  lineSavings: number
  batchNumber?: string
}

export interface SaleRecord {
  saleId: string
  source: SaleSource
  sourceReferenceId?: string
  farmerName: string
  farmerPhone?: string
  farmerLocation?: string
  soldAt: string
  soldAtIso: string
  paymentMethod: SalePaymentMethod
  paymentStatus: SalePaymentStatus
  deliveryCharge?: number
  subtotalMrp: number
  discountTotal: number
  grandTotal: number
  items: SaleLineItem[]
  notes?: string
}

export interface PharmacyNotification {
  id: string
  title: string
  message: string
  createdAt: string
  read: boolean
  category: 'verification' | 'inventory' | 'inquiry' | 'prescription' | 'system'
  targetRoute?: PharmacyRoute
}

export interface DashboardSummary {
  totalMedicines: number | null
  inStockCount: number | null
  lowStockCount: number | null
  outOfStockCount: number | null
  unknownStockCount: number | null
  farmerInquiriesCount: number | null
  trends?: {
    totalMedicines?: TrendMetric
    inStock?: TrendMetric
    lowStock?: TrendMetric
    farmerInquiries?: TrendMetric
  }
}

export interface PharmacyDashboardPayload {
  profile: PharmacyProfile | null
  summary: DashboardSummary
  recentUpdates: MedicineUpdateRecord[]
  recentInquiries: FarmerInquiryRecord[]
  prescriptions?: PrescriptionRequestRecord[]
  dispensingHistory?: DispensingHistoryRecord[]
  sales?: SaleRecord[]
  medicines: MedicineRecord[]
  notifications: PharmacyNotification[]
  lastUpdatedAt: string | null
}

