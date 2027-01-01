import { useMemo, useRef, useState, type ChangeEvent, type FormEvent, type KeyboardEvent } from 'react'
import type {
  AvailabilityStatus,
  DataConnectionStatus,
  MedicineRecord,
  VerificationStatus,
} from '../types/pharmacy'
import {
  ArchiveIcon,
  CalendarClockIcon,
  CheckCircleIcon,
  ClockIcon,
  CloseIcon,
  DropletIcon,
  EditIcon,
  FileTextIcon,
  FilterIcon,
  FlaskIcon,
  GlobeIcon,
  InventoryBoxIcon,
  LeafWatermarkIcon,
  PackageCheckIcon,
  PillIcon,
  PlusIcon,
  RefreshIcon,
  RestoreIcon,
  RupeeIcon,
  SearchIcon,
  ShieldCheckIcon,
  StoreIcon,
  TagIcon,
  UploadIcon,
} from './icons/PharmacyIcons'
import { MedicineArtwork } from './MedicineArtwork'
import { MedicineFullDetailView } from './MedicineFullDetailView'
import {
  getMedicineExpiryInfo,
  getMedicinePricing,
  type MedicineExpiryStatus,
} from '../utils/medicineFormat'
import { StatCard } from './StatCard'
import { ThemedCombobox, ThemedSelect } from './ThemedSelect'

interface MedicinesViewProps {
  medicines: MedicineRecord[]
  searchQuery: string
  onSearchChange: (q: string) => void
  verificationStatus: VerificationStatus
  connectionStatus: DataConnectionStatus
  initialShowAddForm?: boolean
  onAddMedicine?: (newMed: MedicineRecord) => void
  onEditMedicine?: (updatedMed: MedicineRecord) => void
  onArchiveMedicine?: (medicineId: string) => void
  onRestoreMedicine?: (medicineId: string) => void
}

type SortOption =
  | 'recently_updated'
  | 'name_asc'
  | 'name_desc'
  | 'category_asc'

type ExpiryFilterOption = 'ALL' | 'DISCOUNTED' | 'VALID' | 'EXPIRING_SOON'

interface MedicineFormData {
  medicineName: string
  genericName: string
  category: string
  form: string
  strength: string
  price: string
  discountPercent: string
  priceUnit: string
  brandName: string
  packSize: string
  packagingType: string
  targetSpecies: string
  prescriptionType: 'Prescription' | 'OTC'
  shelfLife: string
  packagingDate: string
  expiryDate: string
  countryOfOrigin: string
  storageInstructions: string
  availabilityStatus: AvailabilityStatus
  imageUrl: string
  description: string
}

const EMPTY_FORM: MedicineFormData = {
  medicineName: '',
  genericName: '',
  category: '',
  form: '',
  strength: '',
  price: '',
  discountPercent: '',
  priceUnit: 'Per Strip',
  brandName: '',
  packSize: '',
  packagingType: '',
  targetSpecies: '',
  prescriptionType: 'Prescription',
  shelfLife: '24 Months',
  packagingDate: '',
  expiryDate: '',
  countryOfOrigin: 'Made in India',
  storageInstructions: '',
  availabilityStatus: 'IN_STOCK',
  imageUrl: '',
  description: '',
}

const PRICE_UNIT_OPTIONS = [
  { value: 'Per Strip', icon: <RupeeIcon size={14} /> },
  { value: 'Per Bottle', icon: <RupeeIcon size={14} /> },
  { value: 'Per Vial', icon: <RupeeIcon size={14} /> },
  { value: 'Per Jar', icon: <RupeeIcon size={14} /> },
  { value: 'Per Pack', icon: <RupeeIcon size={14} /> },
  { value: 'Per Tablet', icon: <RupeeIcon size={14} /> },
  { value: 'Per Bolus', icon: <RupeeIcon size={14} /> },
]

const PACKAGING_TYPE_OPTIONS = [
  { value: 'Blister Strip', icon: <InventoryBoxIcon size={14} /> },
  { value: 'HDPE Bottle', icon: <InventoryBoxIcon size={14} /> },
  { value: 'Glass Vial', icon: <FlaskIcon size={14} /> },
  { value: 'Amber Glass Vial', icon: <FlaskIcon size={14} /> },
  { value: 'HDPE Jar', icon: <InventoryBoxIcon size={14} /> },
  { value: 'Alu-Alu Pack', icon: <InventoryBoxIcon size={14} /> },
  { value: 'Sachet', icon: <InventoryBoxIcon size={14} /> },
  { value: 'Tube', icon: <InventoryBoxIcon size={14} /> },
]

const TARGET_SPECIES_OPTIONS = [
  { value: 'Cattle, Buffalo, Goat & Sheep', icon: <ShieldCheckIcon size={14} /> },
  { value: 'Dairy Cattle & Buffalo', icon: <ShieldCheckIcon size={14} /> },
  { value: 'Cattle & Buffalo', icon: <ShieldCheckIcon size={14} /> },
  { value: 'Poultry & Livestock', icon: <ShieldCheckIcon size={14} /> },
  { value: 'All Livestock', icon: <ShieldCheckIcon size={14} /> },
]

const PRESCRIPTION_OPTIONS: Array<{
  value: 'Prescription' | 'OTC'
  label: string
  dotColor: string
}> = [
  { value: 'Prescription', label: 'Prescription Required', dotColor: '#1b4332' },
  { value: 'OTC', label: 'OTC / General', dotColor: '#0f766e' },
]

const COMMON_CATEGORIES = [
  'Antibacterial',
  'Anthelmintic',
  'Nutritional Supplement',
  'Antiparasitic',
  'Mineral Supplement',
  'Broad-Spectrum',
  'Anti-inflammatory',
  'Antiseptic',
  'Electrolytes & Fluid',
]

const COMMON_FORM_OPTIONS = [
  { value: 'Bolus', icon: <PillIcon size={14} /> },
  { value: 'Tablet', icon: <PillIcon size={14} /> },
  { value: 'Injection', icon: <FlaskIcon size={14} /> },
  { value: 'Oral Suspension', icon: <DropletIcon size={14} /> },
  { value: 'Oral Solution', icon: <DropletIcon size={14} /> },
  { value: 'Liquid', icon: <DropletIcon size={14} /> },
  { value: 'Powder', icon: <InventoryBoxIcon size={14} /> },
  { value: 'Topical Solution', icon: <DropletIcon size={14} /> },
  { value: 'Spray', icon: <DropletIcon size={14} /> },
  { value: 'Ointment', icon: <ShieldCheckIcon size={14} /> },
]

function getCategoryIcon(category: string) {
  const lower = category.toLowerCase()
  if (lower.includes('anti') || lower.includes('broad')) return <ShieldCheckIcon size={14} />
  if (lower.includes('vitamin') || lower.includes('nutri') || lower.includes('mineral')) {
    return <FlaskIcon size={14} />
  }
  return <TagIcon size={14} />
}

export function MedicinesView({
  medicines,
  searchQuery,
  onSearchChange,
  initialShowAddForm = false,
  onAddMedicine,
  onEditMedicine,
  onArchiveMedicine,
  onRestoreMedicine,
}: MedicinesViewProps) {
  const [activeTab, setActiveTab] = useState<'active' | 'archived'>('active')
  const [archiveCandidate, setArchiveCandidate] = useState<MedicineRecord | null>(null)

  // Filters & Sorting state
  const [categoryFilter, setCategoryFilter] = useState<string>('ALL')
  const [expiryFilter, setExpiryFilter] = useState<ExpiryFilterOption>('ALL')
  const [sortBy, setSortBy] = useState<SortOption>('recently_updated')
  const [today] = useState(() => new Date())

  // Modals & Full-Page Detail state
  const [modalMode, setModalMode] = useState<'closed' | 'add' | 'edit'>(
    initialShowAddForm ? 'add' : 'closed',
  )
  const [viewingMedicineId, setViewingMedicineId] = useState<string | null>(null)
  const [editingMedicineId, setEditingMedicineId] = useState<string | null>(null)
  const [formData, setFormData] = useState<MedicineFormData>(EMPTY_FORM)
  const [initialFormSnapshot, setInitialFormSnapshot] = useState<MedicineFormData>(EMPTY_FORM)
  const [formErrors, setFormErrors] = useState<Partial<Record<keyof MedicineFormData, string>>>({})
  const [confirmDiscardOpen, setConfirmDiscardOpen] = useState(false)
  const [feedbackToast, setFeedbackToast] = useState<{ message: string; type: 'success' | 'info' } | null>(null)
  const imageInputRef = useRef<HTMLInputElement | null>(null)

  const viewingMedicine = useMemo(
    () => (viewingMedicineId ? medicines.find((m) => m.id === viewingMedicineId) ?? null : null),
    [medicines, viewingMedicineId],
  )

  // Active Medicines: strictly available (In Stock / Low Stock) & valid (non-expired) inventory items
  const activeMedicines = useMemo(
    () =>
      medicines.filter((m) => {
        if (m.isArchived) return false
        const isAvailable =
          m.availabilityStatus === 'IN_STOCK' || m.availabilityStatus === 'LOW_STOCK'
        const expStatus = getMedicineExpiryInfo(m.expiryDate, today).status
        return isAvailable && expStatus !== 'EXPIRED'
      }),
    [medicines, today],
  )
  const archivedMedicines = useMemo(() => medicines.filter((m) => Boolean(m.isArchived)), [medicines])

  const expiryStats = useMemo(() => {
    let validCount = 0
    let expiringSoonCount = 0
    let discountedCount = 0
    activeMedicines.forEach((m) => {
      const st = getMedicineExpiryInfo(m.expiryDate, today).status
      if (st === 'VALID') validCount += 1
      else if (st === 'EXPIRING_SOON') expiringSoonCount += 1
      if (getMedicinePricing(m.price, m.discountPercent).hasDiscount) {
        discountedCount += 1
      }
    })
    return {
      totalActive: activeMedicines.length,
      discountedCount,
      validCount,
      expiringSoonCount,
    }
  }, [activeMedicines, today])

  // Extract categories dynamically from current data
  const availableCategories = useMemo(() => {
    const set = new Set<string>()
    const source = activeTab === 'active' ? activeMedicines : archivedMedicines
    source.forEach((m) => {
      if (m.category?.trim()) set.add(m.category.trim())
    })
    COMMON_CATEGORIES.forEach((c) => set.add(c))
    return Array.from(set).sort()
  }, [activeTab, activeMedicines, archivedMedicines])

  // 2. Filter & Sort Medicines
  const currentList = activeTab === 'active' ? activeMedicines : archivedMedicines

  const filteredAndSortedMedicines = useMemo(() => {
    const trimmedQuery = searchQuery.trim().toLowerCase()

    const result = currentList.filter((med) => {
      const matchSearch =
        !trimmedQuery ||
        med.medicineName.toLowerCase().includes(trimmedQuery) ||
        med.genericName.toLowerCase().includes(trimmedQuery) ||
        med.category.toLowerCase().includes(trimmedQuery)

      const matchCategory =
        categoryFilter === 'ALL' || med.category.toLowerCase() === categoryFilter.toLowerCase()

      let matchExpiry = true
      if (expiryFilter === 'DISCOUNTED') {
        matchExpiry = getMedicinePricing(med.price, med.discountPercent).hasDiscount
      } else if (expiryFilter !== 'ALL') {
        const expInfo = getMedicineExpiryInfo(med.expiryDate, today)
        if (expiryFilter === 'EXPIRING_SOON') {
          matchExpiry = expInfo.status === 'EXPIRING_SOON'
        } else if (expiryFilter === 'VALID') {
          matchExpiry = expInfo.status === 'VALID'
        }
      }

      return matchSearch && matchCategory && matchExpiry
    })

    result.sort((a, b) => {
      switch (sortBy) {
        case 'name_asc':
          return a.medicineName.localeCompare(b.medicineName)
        case 'name_desc':
          return b.medicineName.localeCompare(a.medicineName)
        case 'category_asc':
          return a.category.localeCompare(b.category)
        case 'recently_updated':
        default:
          return b.id.localeCompare(a.id)
      }
    })

    return result
  }, [currentList, searchQuery, categoryFilter, expiryFilter, sortBy, today])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    categoryFilter !== 'ALL' ||
    expiryFilter !== 'ALL' ||
    sortBy !== 'recently_updated'

  function handleClearFilters() {
    onSearchChange('')
    setCategoryFilter('ALL')
    setExpiryFilter('ALL')
    setSortBy('recently_updated')
  }

  // Open Add modal
  function handleOpenAdd() {
    setFormData(EMPTY_FORM)
    setInitialFormSnapshot(EMPTY_FORM)
    setFormErrors({})
    setEditingMedicineId(null)
    setModalMode('add')
  }

  // Open Edit modal
  function handleOpenEdit(med: MedicineRecord) {
    const editData: MedicineFormData = {
      medicineName: med.medicineName,
      genericName: med.genericName,
      category: med.category,
      form: med.form,
      strength: med.strength,
      price: med.price != null ? String(med.price) : '',
      discountPercent:
        med.discountPercent != null && med.discountPercent > 0 ? String(med.discountPercent) : '',
      priceUnit: med.priceUnit || 'Per Strip',
      brandName: med.brandName || '',
      packSize: med.packSize || '',
      packagingType: med.packagingType || '',
      targetSpecies: med.targetSpecies || '',
      prescriptionType: med.prescriptionRequired === false ? 'OTC' : 'Prescription',
      shelfLife: med.shelfLife || '',
      packagingDate: med.packagingDate || '',
      expiryDate: med.expiryDate || '',
      countryOfOrigin: med.countryOfOrigin || 'Made in India',
      storageInstructions: med.storageInstructions || '',
      availabilityStatus: med.availabilityStatus,
      imageUrl: med.imageUrl || '',
      description: med.description || '',
    }
    setFormData(editData)
    setInitialFormSnapshot(editData)
    setFormErrors({})
    setEditingMedicineId(med.id)
    setModalMode('edit')
  }

  // Open Full-Page View details
  function handleOpenView(med: MedicineRecord) {
    setViewingMedicineId(med.id)
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  function handleCardKeyDown(e: KeyboardEvent<HTMLElement>, med: MedicineRecord) {
    if (e.key === 'Enter' || e.key === ' ') {
      e.preventDefault()
      handleOpenView(med)
    }
  }

  // Check if form is dirty
  const isFormDirty = useMemo(() => {
    return (
      formData.medicineName !== initialFormSnapshot.medicineName ||
      formData.genericName !== initialFormSnapshot.genericName ||
      formData.category !== initialFormSnapshot.category ||
      formData.form !== initialFormSnapshot.form ||
      formData.strength !== initialFormSnapshot.strength ||
      formData.price !== initialFormSnapshot.price ||
      formData.discountPercent !== initialFormSnapshot.discountPercent ||
      formData.priceUnit !== initialFormSnapshot.priceUnit ||
      formData.brandName !== initialFormSnapshot.brandName ||
      formData.packSize !== initialFormSnapshot.packSize ||
      formData.packagingType !== initialFormSnapshot.packagingType ||
      formData.targetSpecies !== initialFormSnapshot.targetSpecies ||
      formData.prescriptionType !== initialFormSnapshot.prescriptionType ||
      formData.shelfLife !== initialFormSnapshot.shelfLife ||
      formData.packagingDate !== initialFormSnapshot.packagingDate ||
      formData.expiryDate !== initialFormSnapshot.expiryDate ||
      formData.countryOfOrigin !== initialFormSnapshot.countryOfOrigin ||
      formData.storageInstructions !== initialFormSnapshot.storageInstructions ||
      formData.availabilityStatus !== initialFormSnapshot.availabilityStatus ||
      formData.imageUrl !== initialFormSnapshot.imageUrl ||
      formData.description !== initialFormSnapshot.description
    )
  }, [formData, initialFormSnapshot])

  function handleImageFileChange(e: ChangeEvent<HTMLInputElement>) {
    const file = e.target.files?.[0]
    e.target.value = ''
    if (!file) return

    if (!file.type.startsWith('image/')) {
      setFormErrors((p) => ({
        ...p,
        imageUrl: 'Please choose a valid image file (PNG, JPG, or WEBP).',
      }))
      return
    }

    if (file.size > 5 * 1024 * 1024) {
      setFormErrors((p) => ({
        ...p,
        imageUrl: 'Image size must be 5 MB or smaller.',
      }))
      return
    }

    const reader = new FileReader()
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        const result = reader.result
        setFormData((p) => ({ ...p, imageUrl: result }))
        setFormErrors((p) => ({ ...p, imageUrl: undefined }))
      }
    }
    reader.onerror = () => {
      setFormErrors((p) => ({
        ...p,
        imageUrl: 'Unable to read the selected image file.',
      }))
    }
    reader.readAsDataURL(file)
  }

  // Attempt to close modal with discard check
  function attemptCloseModal() {
    if (isFormDirty) {
      setConfirmDiscardOpen(true)
    } else {
      setModalMode('closed')
      setFormErrors({})
    }
  }

  function handleConfirmDiscard() {
    setConfirmDiscardOpen(false)
    setModalMode('closed')
    setFormErrors({})
  }

  // Archive and Restore handlers
  function handleRequestArchive(med: MedicineRecord) {
    if (med.isArchived) return
    setArchiveCandidate(med)
  }

  function handleConfirmArchive() {
    if (!archiveCandidate || archiveCandidate.isArchived) return
    onArchiveMedicine?.(archiveCandidate.id)
    if (viewingMedicineId === archiveCandidate.id) {
      setViewingMedicineId(null)
    }
    setFeedbackToast({
      message: `"${archiveCandidate.medicineName}" archived. Historical records preserved.`,
      type: 'info',
    })
    setArchiveCandidate(null)
  }

  function handleRestore(med: MedicineRecord) {
    onRestoreMedicine?.(med.id)
    setFeedbackToast({
      message: `"${med.medicineName}" restored to active catalogue.`,
      type: 'success',
    })
  }

  // Save form
  function handleSave(e: FormEvent) {
    e.preventDefault()

    const errors: Partial<Record<keyof MedicineFormData, string>> = {}
    if (!formData.medicineName.trim()) {
      errors.medicineName = 'Medicine name is required.'
    }
    if (!formData.genericName.trim()) {
      errors.genericName = 'Generic / active ingredient name is required.'
    }
    if (!formData.category.trim()) {
      errors.category = 'Category is required.'
    }
    if (!formData.form.trim()) {
      errors.form = 'Dosage form is required.'
    }
    const rawPrice = formData.price.trim()
    let parsedPrice: number | undefined
    if (rawPrice) {
      const numeric = Number(rawPrice)
      if (Number.isNaN(numeric) || numeric < 0) {
        errors.price = 'Enter a valid non-negative price in INR.'
      } else {
        parsedPrice = Math.round(numeric * 100) / 100
      }
    }
    const rawDiscount = formData.discountPercent.trim()
    let parsedDiscount: number | undefined
    if (rawDiscount) {
      const numericDiscount = Number(rawDiscount)
      if (Number.isNaN(numericDiscount) || numericDiscount < 0 || numericDiscount > 90) {
        errors.discountPercent = 'Enter a discount between 0% and 90%.'
      } else if (numericDiscount > 0) {
        parsedDiscount = Math.round(numericDiscount * 100) / 100
      }
    }
    const trimmedImage = formData.imageUrl.trim()
    if (
      trimmedImage &&
      !trimmedImage.startsWith('data:image/') &&
      !trimmedImage.startsWith('https://') &&
      !trimmedImage.startsWith('http://') &&
      !trimmedImage.startsWith('/')
    ) {
      errors.imageUrl = 'Enter a valid image URL (https://...) or upload a photo from your device.'
    }

    setFormErrors(errors)
    if (Object.keys(errors).length > 0) {
      return
    }

    const nowFormatted = new Date().toLocaleString('en-IN', {
      day: '2-digit',
      month: 'short',
      year: 'numeric',
      hour: '2-digit',
      minute: '2-digit',
      hour12: true,
    })

    const detailFields: Partial<MedicineRecord> = {
      price: parsedPrice,
      discountPercent: parsedDiscount,
      priceUnit: formData.priceUnit.trim() || undefined,
      brandName: formData.brandName.trim() || undefined,
      packSize: formData.packSize.trim() || undefined,
      packagingType: formData.packagingType.trim() || undefined,
      targetSpecies: formData.targetSpecies.trim() || undefined,
      prescriptionRequired: formData.prescriptionType === 'Prescription',
      shelfLife: formData.shelfLife.trim() || undefined,
      packagingDate: formData.packagingDate.trim() || undefined,
      expiryDate: formData.expiryDate.trim() || undefined,
      countryOfOrigin: formData.countryOfOrigin.trim() || undefined,
      storageInstructions: formData.storageInstructions.trim() || undefined,
    }

    if (modalMode === 'add') {
      const newMed: MedicineRecord = {
        id: `med-${Date.now().toString(36)}`,
        medicineName: formData.medicineName.trim(),
        genericName: formData.genericName.trim(),
        category: formData.category.trim(),
        form: formData.form.trim(),
        strength: formData.strength.trim(),
        ...detailFields,
        availabilityStatus: 'IN_STOCK',
        lastUpdated: nowFormatted,
        pharmacyId: 'demo-pharmacy-001',
        imageUrl: trimmedImage || undefined,
        description: formData.description.trim() || undefined,
      }

      if (onAddMedicine) {
        onAddMedicine(newMed)
      }
      setFeedbackToast({
        message: `"${newMed.medicineName}" added to veterinary catalogue.`,
        type: 'success',
      })
    } else if (modalMode === 'edit' && editingMedicineId) {
      const existingMed = medicines.find((m) => m.id === editingMedicineId)
      const updatedMed: MedicineRecord = {
        ...existingMed,
        id: editingMedicineId,
        medicineName: formData.medicineName.trim(),
        genericName: formData.genericName.trim(),
        category: formData.category.trim(),
        form: formData.form.trim(),
        strength: formData.strength.trim(),
        ...detailFields,
        availabilityStatus: existingMed?.availabilityStatus ?? 'IN_STOCK',
        lastUpdated: nowFormatted,
        pharmacyId: existingMed?.pharmacyId ?? 'demo-pharmacy-001',
        imageUrl: trimmedImage || undefined,
        description: formData.description.trim() || undefined,
      }

      if (onEditMedicine) {
        onEditMedicine(updatedMed)
      }
      setFeedbackToast({
        message: `"${updatedMed.medicineName}" updated successfully.`,
        type: 'success',
      })
    }

    setModalMode('closed')
    setFormErrors({})
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {/* Toast Feedback */}
      {feedbackToast && (
        <div className="toast-feedback" role="status">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CheckCircleIcon size={18} />
            <span>{feedbackToast.message}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedbackToast(null)}
            aria-label="Dismiss feedback"
            style={{ color: 'inherit', padding: '2px 6px', borderRadius: '4px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      {viewingMedicine ? (
        <MedicineFullDetailView
          medicine={viewingMedicine}
          sectionLabel="Medicines"
          backLabel="Back to Medicines"
          showStockStatus={false}
          onBack={() => {
            setViewingMedicineId(null)
            window.scrollTo({ top: 0, behavior: 'smooth' })
          }}
          actions={
            !viewingMedicine.isArchived ? (
              <>
                <button
                  type="button"
                  className="btn-primary"
                  onClick={() => handleOpenEdit(viewingMedicine)}
                >
                  <EditIcon size={15} />
                  <span>Edit Medicine</span>
                </button>
                <button
                  type="button"
                  className="btn-archive-modal"
                  onClick={() => handleRequestArchive(viewingMedicine)}
                >
                  <ArchiveIcon size={15} />
                  <span>Archive</span>
                </button>
              </>
            ) : (
              <button
                type="button"
                className="btn-primary"
                onClick={() => handleRestore(viewingMedicine)}
              >
                <RestoreIcon size={15} />
                <span>Restore Medicine</span>
              </button>
            )
          }
        />
      ) : (
        <>
          {/* 1. Four Catalogue Summary Cards (Strictly Available & Valid Medicines) */}
          <section className="kpi-grid" aria-label="Medicines Catalogue Summary">
        <StatCard
          title="Total Medicines"
          value={activeMedicines.length}
          description="Available & valid items"
          tone="total"
          icon={<PillIcon size={23} />}
          watermark={<LeafWatermarkIcon size={64} />}
        />
        <StatCard
          title="On Discount"
          value={expiryStats.discountedCount}
          description="Active farmer offers"
          tone="instock"
          icon={<TagIcon size={23} />}
          watermark={<TagIcon size={60} />}
        />
        <StatCard
          title="Valid Expiry"
          value={expiryStats.validCount}
          description="More than 30 days left"
          tone="inquiry"
          icon={<ShieldCheckIcon size={23} />}
          watermark={<ShieldCheckIcon size={60} />}
        />
        <StatCard
          title="Expiring Soon"
          value={expiryStats.expiringSoonCount}
          description="Within 30 days"
          tone="lowstock"
          icon={<ClockIcon size={23} />}
          watermark={<ClockIcon size={60} />}
        />
      </section>

      {/* 2. Search and Filter Toolbar */}
      <section className="medicines-toolbar-card" aria-label="Medicines Search and Filter Toolbar">
        <div className="medicines-toolbar-row">
          <div className="medicines-filters-group">
            {/* Search Input */}
            <div style={{ position: 'relative', flex: '1 1 240px', maxWidth: '360px' }}>
              <span
                style={{
                  position: 'absolute',
                  left: '12px',
                  top: '50%',
                  transform: 'translateY(-50%)',
                  color: 'var(--pa-text-muted)',
                  display: 'inline-flex',
                  pointerEvents: 'none',
                }}
              >
                <SearchIcon size={16} />
              </span>
              <input
                type="search"
                className="form-input"
                style={{ width: '100%', paddingLeft: '36px', paddingRight: searchQuery ? '32px' : '12px' }}
                placeholder="Search medicine or generic name..."
                aria-label="Search medicines"
                value={searchQuery}
                onChange={(e) => onSearchChange(e.target.value)}
              />
              {searchQuery && (
                <button
                  type="button"
                  onClick={() => onSearchChange('')}
                  aria-label="Clear search"
                  style={{
                    position: 'absolute',
                    right: '10px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    color: 'var(--pa-text-muted)',
                    padding: '2px',
                  }}
                >
                  <CloseIcon size={13} />
                </button>
              )}
            </div>

            {/* Category Filter */}
            <div style={{ minWidth: '175px' }}>
              <ThemedSelect
                ariaLabel="Filter by Category"
                value={categoryFilter}
                onChange={setCategoryFilter}
                leadingIcon={<TagIcon size={14} />}
                options={[
                  { value: 'ALL', label: 'All Categories', icon: <FilterIcon size={14} /> },
                  ...availableCategories.map((cat) => ({
                    value: cat,
                    label: cat,
                    icon: getCategoryIcon(cat),
                  })),
                ]}
              />
            </div>

            {/* Sorting Option */}
            <div style={{ minWidth: '170px' }}>
              <ThemedSelect<SortOption>
                ariaLabel="Sort medicines"
                value={sortBy}
                onChange={setSortBy}
                options={[
                  { value: 'recently_updated', label: 'Recently Updated' },
                  { value: 'name_asc', label: 'Name (A → Z)' },
                  { value: 'name_desc', label: 'Name (Z → A)' },
                  { value: 'category_asc', label: 'Category (A → Z)' },
                ]}
              />
            </div>

            {/* Clear Filters Button */}
            {hasActiveFilters && (
              <button
                type="button"
                className="btn-secondary"
                onClick={handleClearFilters}
                style={{ padding: '8px 12px', fontSize: '0.82rem' }}
                title="Reset all filters and search"
              >
                <RefreshIcon size={13} />
                <span>Reset</span>
              </button>
            )}
          </div>

          {/* Add Medicine Primary Action */}
          <button
            type="button"
            className="btn-primary"
            onClick={handleOpenAdd}
            style={{ flexShrink: 0 }}
          >
            <PlusIcon size={18} />
            <span>Add Medicine</span>
          </button>
        </div>

        {/* Expiry Overview Filter Pills */}
        <div className="expiry-filter-strip" role="group" aria-label="Filter by medicine expiry">
          {(
            [
              {
                key: 'ALL' as const,
                label: 'All Medicines',
                count: expiryStats.totalActive,
                tone: 'neutral',
              },
              {
                key: 'DISCOUNTED' as const,
                label: 'On Discount',
                count: expiryStats.discountedCount,
                tone: 'discount',
              },
              {
                key: 'VALID' as const,
                label: 'Valid Expiry',
                count: expiryStats.validCount,
                tone: 'valid',
              },
              {
                key: 'EXPIRING_SOON' as const,
                label: 'Expiring Soon',
                count: expiryStats.expiringSoonCount,
                tone: 'soon',
              },
            ] satisfies Array<{ key: ExpiryFilterOption; label: string; count: number; tone: string }>
          ).map((pill) => (
            <button
              key={pill.key}
              type="button"
              className={`expiry-filter-pill tone-${pill.tone} ${
                expiryFilter === pill.key ? 'is-active' : ''
              }`}
              onClick={() => setExpiryFilter(pill.key)}
              aria-pressed={expiryFilter === pill.key}
            >
              <span>{pill.label}</span>
              <span className="expiry-filter-count">{pill.count}</span>
            </button>
          ))}
        </div>

        {/* Toolbar Sub-bar / Results Counter */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            fontSize: '0.8rem',
            color: 'var(--pa-text-secondary)',
            paddingTop: '4px',
            borderTop: '1px solid var(--pa-border-subtle)',
          }}
        >
          <span>
            Showing <strong>{filteredAndSortedMedicines.length}</strong> of{' '}
            <strong>{currentList.length}</strong>{' '}
            {activeTab === 'archived' ? 'archived' : 'available & valid'} items
            {categoryFilter !== 'ALL' && ` in "${categoryFilter}"`}
          </span>
          {hasActiveFilters && (
            <span style={{ color: 'var(--pa-secondary-ink)', fontWeight: 600 }}>Filtered view active</span>
          )}
        </div>
      </section>

      {/* 3. Medicine Catalogue (Cards Only — Click any card to view/edit full details) */}
      <section className="dash-card" aria-labelledby="medicines-table-heading">
        <div className="dash-card-header">
          <div className="dash-card-title-group">
            <span className="dash-card-icon">
              <PillIcon size={18} />
            </span>
            <h2 id="medicines-table-heading" className="dash-card-title">
              {activeTab === 'active' ? 'Active Veterinary Catalogue' : 'Archived Medicines Catalogue'}
            </h2>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
            {/* Catalogue Segmented Control: Active vs Archived */}
            <div className="catalogue-tabs" role="tablist" aria-label="Catalogue views">
              <button
                type="button"
                role="tab"
                aria-selected={activeTab === 'active'}
                className={`catalogue-tab-btn ${activeTab === 'active' ? 'is-active' : ''}`}
                onClick={() => setActiveTab('active')}
              >
                <span>Active Catalogue</span>
                <span className="catalogue-tab-badge">{activeMedicines.length}</span>
              </button>
              <button
                type="button"
                role="tab"
                aria-selected={activeTab === 'archived'}
                className={`catalogue-tab-btn ${activeTab === 'archived' ? 'is-active' : ''}`}
                onClick={() => setActiveTab('archived')}
              >
                <ArchiveIcon size={13} />
                <span>Archived</span>
                <span className="catalogue-tab-badge">{archivedMedicines.length}</span>
              </button>
            </div>
          </div>
        </div>

        {filteredAndSortedMedicines.length === 0 ? (
          <div className="table-empty-state">
            <div className="table-empty-title">
              {activeTab === 'archived'
                ? 'No archived medicines'
                : activeMedicines.length === 0
                ? 'No medicines in active catalogue'
                : 'No medicines match your filter criteria'}
            </div>
            <div style={{ marginTop: '4px' }}>
              {activeTab === 'archived'
                ? 'Medicines removed from the active catalogue will appear here and can be safely restored anytime.'
                : activeMedicines.length === 0
                ? 'Your active pharmacy catalogue is empty. Click "Add Medicine" to list your first veterinary medicine.'
                : 'Try adjusting your search terms, changing the category, or clearing active filters.'}
            </div>
            {hasActiveFilters && (
              <div style={{ marginTop: '14px' }}>
                <button type="button" className="btn-secondary" onClick={handleClearFilters}>
                  <FilterIcon size={14} />
                  <span>Clear All Filters</span>
                </button>
              </div>
            )}
          </div>
        ) : (
          <div className="medicines-card-grid">
            {filteredAndSortedMedicines.map((med) => {
              const expInfo = getMedicineExpiryInfo(med.expiryDate, today)
              const pricing = getMedicinePricing(med.price, med.discountPercent)
              const expiryToneClass: Record<MedicineExpiryStatus, string> = {
                EXPIRED: 'is-expired',
                EXPIRING_SOON: 'is-soon',
                VALID: 'is-valid',
                UNKNOWN: '',
              }
              return (
              <article
                key={med.id}
                className="medicine-card medicine-card--interactive"
                role="button"
                tabIndex={0}
                onClick={() => handleOpenView(med)}
                onKeyDown={(e) => handleCardKeyDown(e, med)}
                aria-label={`View and manage ${med.medicineName}`}
              >
                <div className="medicine-card-media" style={{ width: '100%' }}>
                  <div className="medicine-card-media-top">
                    <span className="medicine-card-form-pill">{med.form}</span>
                    {pricing.hasDiscount && (
                      <span className="medicine-card-discount-pill">
                        {pricing.discountPercent}% OFF
                      </span>
                    )}
                  </div>
                  <MedicineArtwork
                    form={med.form}
                    medicineName={med.medicineName}
                    imageUrl={med.imageUrl}
                    fill
                  />
                </div>

                <div className="medicine-card-body">
                  <h3 className="medicine-card-title">{med.medicineName}</h3>
                  <p className="medicine-card-generic" title={med.genericName}>
                    {med.genericName}
                  </p>
                  <div className="medicine-card-specs">
                    <span className="medicine-card-spec-pill">{med.category}</span>
                    {med.strength ? (
                      <span className="medicine-card-strength-pill">{med.strength}</span>
                    ) : null}
                    {expInfo.status !== 'UNKNOWN' && (
                      <span className={`expiry-status-pill ${expiryToneClass[expInfo.status]}`}>
                        {expInfo.status === 'VALID'
                          ? `Exp: ${expInfo.formattedDate}`
                          : expInfo.shortLabel}
                      </span>
                    )}
                  </div>
                </div>

                <div className="medicine-card-footer">
                  <div className="medicine-card-price">
                    {pricing.hasPrice ? (
                      <>
                        <span className="medicine-card-price-val">
                          {pricing.formattedFinal}
                        </span>
                        {pricing.hasDiscount && pricing.formattedOriginal && (
                          <span className="medicine-card-mrp-strike">
                            {pricing.formattedOriginal}
                          </span>
                        )}
                        {med.priceUnit ? (
                          <span className="medicine-card-price-unit">/{med.priceUnit.replace(/^Per\s+/i, '')}</span>
                        ) : null}
                      </>
                    ) : (
                      <span className="medicine-card-price-empty">—</span>
                    )}
                  </div>
                  {activeTab === 'archived' && (
                    <div className="medicine-card-footer-actions">
                      <button
                        type="button"
                        className="btn-action btn-action-restore"
                        onClick={(e) => {
                          e.stopPropagation()
                          handleRestore(med)
                        }}
                        aria-label={`Restore ${med.medicineName}`}
                        title="Restore Medicine to Active Catalogue"
                      >
                        <RestoreIcon size={14} />
                        <span>Restore</span>
                      </button>
                    </div>
                  )}
                </div>
              </article>
              )
            })}
          </div>
        )}
      </section>
        </>
      )}

      {/* 4. Add / Edit Medicine Modal */}
      {modalMode !== 'closed' && (
        <div
          className="modal-overlay"
          role="dialog"
          aria-modal="true"
          aria-labelledby="medicine-modal-title"
        >
          <div className="modal-card-lg">
            <button
              type="button"
              className="modal-close-corner"
              onClick={attemptCloseModal}
              aria-label="Close modal"
            >
              <CloseIcon size={18} />
            </button>

            <div
              style={{
                borderBottom: '1px solid #e2ebe4',
                paddingBottom: '12px',
                paddingRight: '36px',
                marginBottom: '14px',
              }}
            >
              <div className="modal-title-row">
                <span className="modal-title-badge" aria-hidden="true">
                  <PillIcon size={20} />
                </span>
                <h2 id="medicine-modal-title" style={{ fontSize: '1.2rem', fontWeight: 800, color: 'var(--pa-forest-ink)' }}>
                  {modalMode === 'add' ? 'Add New Medicine' : 'Edit Medicine Listing'}
                </h2>
              </div>
            </div>

            <form onSubmit={handleSave} autoComplete="off" noValidate>
              <div className="form-grid" style={{ gap: '12px 14px' }}>
                {/* Medicine Name */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-name-input">
                    Medicine Name *
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <PillIcon size={15} />
                    </span>
                    <input
                      id="med-name-input"
                      name="med-name-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., Amoxicillin 500mg"
                      value={formData.medicineName}
                      onChange={(e) => {
                        setFormData((p) => ({ ...p, medicineName: e.target.value }))
                        if (formErrors.medicineName) setFormErrors((p) => ({ ...p, medicineName: undefined }))
                      }}
                    />
                  </div>
                  {formErrors.medicineName && (
                    <span className="form-error">{formErrors.medicineName}</span>
                  )}
                </div>

                {/* Generic Name */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-generic-input">
                    Generic / Active Ingredient *
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <FlaskIcon size={15} />
                    </span>
                    <input
                      id="med-generic-input"
                      name="med-generic-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., Amoxicillin Trihydrate"
                      value={formData.genericName}
                      onChange={(e) => {
                        setFormData((p) => ({ ...p, genericName: e.target.value }))
                        if (formErrors.genericName) setFormErrors((p) => ({ ...p, genericName: undefined }))
                      }}
                    />
                  </div>
                  {formErrors.genericName && (
                    <span className="form-error">{formErrors.genericName}</span>
                  )}
                </div>

                {/* Category */}
                <div className="form-field">
                  <label className="form-label" htmlFor="field-category">
                    Category *
                  </label>
                  <ThemedCombobox
                    id="field-category"
                    placeholder="Select or enter category"
                    ariaLabel="Category"
                    leadingIcon={<TagIcon size={15} />}
                    value={formData.category}
                    options={availableCategories.map((c) => ({
                      value: c,
                      icon: getCategoryIcon(c),
                    }))}
                    onChange={(nextVal) => {
                      setFormData((p) => ({ ...p, category: nextVal }))
                      if (formErrors.category) setFormErrors((p) => ({ ...p, category: undefined }))
                    }}
                  />
                  {formErrors.category && (
                    <span className="form-error">{formErrors.category}</span>
                  )}
                </div>

                {/* Form */}
                <div className="form-field">
                  <label className="form-label" htmlFor="field-form">
                    Dosage Form *
                  </label>
                  <ThemedCombobox
                    id="field-form"
                    placeholder="e.g., Bolus, Tablet, Injection"
                    ariaLabel="Dosage Form"
                    leadingIcon={<InventoryBoxIcon size={15} />}
                    value={formData.form}
                    options={COMMON_FORM_OPTIONS}
                    onChange={(nextVal) => {
                      setFormData((p) => ({ ...p, form: nextVal }))
                      if (formErrors.form) setFormErrors((p) => ({ ...p, form: undefined }))
                    }}
                  />
                  {formErrors.form && <span className="form-error">{formErrors.form}</span>}
                </div>

                {/* Strength */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-strength-input">
                    Strength
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <PackageCheckIcon size={15} />
                    </span>
                    <input
                      id="med-strength-input"
                      name="med-strength-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., 500mg, 100ml, 1kg"
                      value={formData.strength}
                      onChange={(e) => setFormData((p) => ({ ...p, strength: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Price */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-price-input">
                    Selling Price (₹)
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <RupeeIcon size={15} />
                    </span>
                    <input
                      id="med-price-input"
                      name="med-price-entry"
                      type="number"
                      min="0"
                      step="0.5"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., 165"
                      value={formData.price}
                      onChange={(e) => {
                        setFormData((p) => ({ ...p, price: e.target.value }))
                        if (formErrors.price) setFormErrors((p) => ({ ...p, price: undefined }))
                      }}
                    />
                  </div>
                  {formErrors.price && <span className="form-error">{formErrors.price}</span>}
                </div>

                    {/* Price Unit */}
                    <div className="form-field">
                      <label className="form-label" htmlFor="field-price-unit">
                        Price Unit
                      </label>
                      <ThemedCombobox
                        id="field-price-unit"
                        placeholder="e.g., Per Strip, Per Bottle"
                        ariaLabel="Price Unit"
                        leadingIcon={<RupeeIcon size={14} />}
                        value={formData.priceUnit}
                        options={PRICE_UNIT_OPTIONS}
                        onChange={(nextVal) => setFormData((p) => ({ ...p, priceUnit: nextVal }))}
                      />
                    </div>

                    {/* Farmer Discount (%) */}
                    <div className="form-field">
                      <label className="form-label" htmlFor="med-discount-input">
                        Farmer Discount (%)
                      </label>
                      <div className="input-icon-wrap">
                        <span className="input-leading-icon">
                          <TagIcon size={15} />
                        </span>
                        <input
                          id="med-discount-input"
                          name="med-discount-entry"
                          type="number"
                          min="0"
                          max="90"
                          step="1"
                          autoComplete="off"
                          className="form-input has-leading-icon"
                          placeholder="e.g., 15"
                          value={formData.discountPercent}
                          onChange={(e) => {
                            setFormData((p) => ({ ...p, discountPercent: e.target.value }))
                            if (formErrors.discountPercent) {
                              setFormErrors((p) => ({ ...p, discountPercent: undefined }))
                            }
                          }}
                        />
                      </div>
                      {formErrors.discountPercent ? (
                        <span className="form-error">{formErrors.discountPercent}</span>
                      ) : (() => {
                        const rawP = Number(formData.price.trim())
                        const rawD = Number(formData.discountPercent.trim())
                        const preview = getMedicinePricing(
                          formData.price.trim() && !Number.isNaN(rawP) ? rawP : undefined,
                          formData.discountPercent.trim() && !Number.isNaN(rawD) ? rawD : undefined,
                        )
                        if (preview.hasPrice && preview.hasDiscount) {
                          return (
                            <span className="med-form-discount-preview">
                              Farmer pays {preview.formattedFinal} ({preview.discountPercent}% OFF • Save {preview.formattedSavings})
                            </span>
                          )
                        }
                        return null
                      })()}
                    </div>

                {/* Brand / Manufacturer */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-brand-input">
                    Brand / Manufacturer
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <StoreIcon size={15} />
                    </span>
                    <input
                      id="med-brand-input"
                      name="med-brand-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., Intas Animal Health"
                      value={formData.brandName}
                      onChange={(e) => setFormData((p) => ({ ...p, brandName: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Pack Size */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-pack-size-input">
                    Pack Size
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <InventoryBoxIcon size={15} />
                    </span>
                    <input
                      id="med-pack-size-input"
                      name="med-pack-size-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., 1 × 4 Bolus Strip"
                      value={formData.packSize}
                      onChange={(e) => setFormData((p) => ({ ...p, packSize: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Packaging Type */}
                <div className="form-field">
                  <label className="form-label" htmlFor="field-packaging-type">
                    Packaging Type
                  </label>
                  <ThemedCombobox
                    id="field-packaging-type"
                    placeholder="e.g., Blister Strip, Glass Vial"
                    ariaLabel="Packaging Type"
                    leadingIcon={<InventoryBoxIcon size={14} />}
                    value={formData.packagingType}
                    options={PACKAGING_TYPE_OPTIONS}
                    onChange={(nextVal) => setFormData((p) => ({ ...p, packagingType: nextVal }))}
                  />
                </div>

                {/* Target Animals / Usage */}
                <div className="form-field">
                  <label className="form-label" htmlFor="field-target-species">
                    Target Animals / Usage
                  </label>
                  <ThemedCombobox
                    id="field-target-species"
                    placeholder="e.g., Cattle, Buffalo, Goat & Sheep"
                    ariaLabel="Target Animals"
                    leadingIcon={<ShieldCheckIcon size={14} />}
                    value={formData.targetSpecies}
                    options={TARGET_SPECIES_OPTIONS}
                    onChange={(nextVal) => setFormData((p) => ({ ...p, targetSpecies: nextVal }))}
                  />
                </div>

                {/* Prescription Type */}
                <div className="form-field">
                  <label className="form-label" htmlFor="field-prescription-type">
                    Prescription Type
                  </label>
                  <ThemedSelect<'Prescription' | 'OTC'>
                    id="field-prescription-type"
                    ariaLabel="Prescription Type"
                    value={formData.prescriptionType}
                    options={PRESCRIPTION_OPTIONS}
                    onChange={(nextVal) =>
                      setFormData((p) => ({
                        ...p,
                        prescriptionType: nextVal,
                      }))
                    }
                  />
                </div>

                {/* Shelf Life */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-shelf-life-input">
                    Shelf Life
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <ClockIcon size={15} />
                    </span>
                    <input
                      id="med-shelf-life-input"
                      name="med-shelf-life-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., 24 Months"
                      value={formData.shelfLife}
                      onChange={(e) => setFormData((p) => ({ ...p, shelfLife: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Packaging / Made Date */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-packaging-date-input">
                    Packaging / Made Date
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <CalendarClockIcon size={15} />
                    </span>
                    <input
                      id="med-packaging-date-input"
                      name="med-packaging-date-entry"
                      type="date"
                      className="form-input has-leading-icon"
                      value={formData.packagingDate}
                      onChange={(e) => setFormData((p) => ({ ...p, packagingDate: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Expiry Date */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-expiry-date-input">
                    Expiry Date
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <CalendarClockIcon size={15} />
                    </span>
                    <input
                      id="med-expiry-date-input"
                      name="med-expiry-date-entry"
                      type="date"
                      className="form-input has-leading-icon"
                      value={formData.expiryDate}
                      onChange={(e) => setFormData((p) => ({ ...p, expiryDate: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Country of Origin */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-origin-input">
                    Country of Origin
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <GlobeIcon size={15} />
                    </span>
                    <input
                      id="med-origin-input"
                      name="med-origin-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., Made in India"
                      value={formData.countryOfOrigin}
                      onChange={(e) => setFormData((p) => ({ ...p, countryOfOrigin: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Storage Instructions */}
                <div className="form-field">
                  <label className="form-label" htmlFor="med-storage-input">
                    Storage Instructions
                  </label>
                  <div className="input-icon-wrap">
                    <span className="input-leading-icon">
                      <ShieldCheckIcon size={15} />
                    </span>
                    <input
                      id="med-storage-input"
                      name="med-storage-entry"
                      type="text"
                      autoComplete="off"
                      className="form-input has-leading-icon"
                      placeholder="e.g., Store below 25°C in a cool, dry place away from sunlight"
                      value={formData.storageInstructions}
                      onChange={(e) => setFormData((p) => ({ ...p, storageInstructions: e.target.value }))}
                    />
                  </div>
                </div>

                {/* Medicine Image */}
                <div className="form-field is-full">
                  <span className="form-label form-label-row">
                    <span className="form-label-icon">
                      <UploadIcon size={14} />
                    </span>
                    <span>Upload Photo</span>
                  </span>
                  <div className="medicine-image-picker">
                    <div className="medicine-image-preview">
                      <MedicineArtwork
                        form={formData.form}
                        medicineName={formData.medicineName.trim() || 'Medicine preview'}
                        imageUrl={formData.imageUrl.trim() || undefined}
                        size={54}
                      />
                    </div>
                    <div className="medicine-image-actions">
                      <input
                        ref={imageInputRef}
                        type="file"
                        accept="image/png,image/jpeg,image/webp,image/*"
                        onChange={handleImageFileChange}
                        style={{ display: 'none' }}
                        aria-label="Upload photo"
                      />
                      <button
                        type="button"
                        className="btn-secondary"
                        onClick={() => imageInputRef.current?.click()}
                        style={{ padding: '8px 14px', fontSize: '0.84rem' }}
                      >
                        <UploadIcon size={14} />
                        <span>{formData.imageUrl ? 'Change Photo' : 'Upload Photo'}</span>
                      </button>
                      {formData.imageUrl ? (
                        <button
                          type="button"
                          className="btn-action btn-action-archive"
                          onClick={() => {
                            setFormData((p) => ({ ...p, imageUrl: '' }))
                            setFormErrors((p) => ({ ...p, imageUrl: undefined }))
                          }}
                        >
                          Remove
                        </button>
                      ) : null}
                    </div>
                  </div>
                  {formErrors.imageUrl && <span className="form-error">{formErrors.imageUrl}</span>}
                </div>

                {/* Description */}
                <div className="form-field is-full">
                  <label className="form-label form-label-row" htmlFor="field-desc">
                    <span className="form-label-icon">
                      <FileTextIcon size={14} />
                    </span>
                    <span>Description</span>
                  </label>
                  <textarea
                    id="field-desc"
                    className="form-input"
                    style={{ height: '58px', padding: '8px 12px', resize: 'none' }}
                    placeholder="Enter description"
                    value={formData.description}
                    onChange={(e) => setFormData((p) => ({ ...p, description: e.target.value }))}
                  />
                </div>
              </div>

              {/* Form Buttons */}
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'flex-end',
                  gap: '12px',
                  marginTop: '14px',
                  paddingTop: '12px',
                  borderTop: '1px solid #e2ebe4',
                }}
              >
                <button type="button" className="btn-secondary" onClick={attemptCloseModal}>
                  Cancel
                </button>
                <button type="submit" className="btn-primary">
                  {modalMode === 'add' ? 'Save Medicine' : 'Update Medicine'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* 5. Discard Changes Confirmation Modal */}
      {confirmDiscardOpen && (
        <div
          className="modal-overlay"
          role="dialog"
          aria-modal="true"
          aria-labelledby="discard-modal-title"
        >
          <div className="modal-card">
            <h2 id="discard-modal-title" style={{ fontSize: '1.1rem', fontWeight: 700, color: 'var(--pa-text-main)' }}>
              Discard Unsaved Changes?
            </h2>
            <p style={{ marginTop: '8px', fontSize: '0.88rem', color: 'var(--pa-text-secondary)' }}>
              You have modified this medicine form. Closing now will discard your changes.
            </p>
            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px', marginTop: '18px' }}>
              <button
                type="button"
                className="btn-secondary"
                onClick={() => setConfirmDiscardOpen(false)}
              >
                Keep Editing
              </button>
              <button
                type="button"
                className="btn-primary"
                onClick={handleConfirmDiscard}
                style={{ backgroundColor: '#b91c1c' }}
              >
                Discard Changes
              </button>
            </div>
          </div>
        </div>
      )}
      {/* 7. Archive Medicine Confirmation Modal */}
      {archiveCandidate && (
        <div
          className="modal-overlay"
          role="dialog"
          aria-modal="true"
          aria-labelledby="archive-dialog-title"
        >
          <div className="modal-card">
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px', marginBottom: '14px' }}>
              <div
                style={{
                  width: 44,
                  height: 44,
                  borderRadius: '50%',
                  backgroundColor: '#fee2e2',
                  color: '#dc2626',
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  flexShrink: 0,
                }}
              >
                <ArchiveIcon size={22} />
              </div>
              <div>
                <h2
                  id="archive-dialog-title"
                  style={{ fontSize: '1.2rem', fontWeight: 800, color: 'var(--pa-forest-ink)', margin: 0 }}
                >
                  Archive this medicine?
                </h2>
                <span style={{ fontSize: '0.8rem', color: 'var(--pa-text-muted)' }}>
                  Preserves historical inquiries and reports
                </span>
              </div>
            </div>

            <p style={{ fontSize: '0.9rem', color: 'var(--pa-text-secondary)', lineHeight: 1.5, marginBottom: '16px' }}>
              This medicine will be removed from your active medicine catalogue. Historical records will be preserved.
            </p>

            <div
              style={{
                backgroundColor: 'var(--pa-surface-soft)',
                padding: '12px 16px',
                borderRadius: '8px',
                border: '1px solid var(--pa-border)',
                marginBottom: '20px',
              }}
            >
              <div style={{ fontWeight: 700, color: 'var(--pa-text-main)', fontSize: '0.95rem' }}>
                {archiveCandidate.medicineName}
              </div>
              <div style={{ fontSize: '0.82rem', color: 'var(--pa-text-secondary)', marginTop: '2px' }}>
                {archiveCandidate.genericName} • {archiveCandidate.category} • {archiveCandidate.form}
              </div>
            </div>

            <div style={{ display: 'flex', justifyContent: 'flex-end', gap: '10px' }}>
              <button
                type="button"
                className="btn-secondary"
                onClick={() => setArchiveCandidate(null)}
              >
                Cancel
              </button>
              <button
                type="button"
                className="btn-danger"
                onClick={handleConfirmArchive}
              >
                <ArchiveIcon size={16} />
                <span>Archive Medicine</span>
              </button>
            </div>
          </div>
        </div>
      )}
    </div>
  )
}

