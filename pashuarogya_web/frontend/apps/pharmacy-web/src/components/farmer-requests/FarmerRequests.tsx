import { useMemo, useState } from 'react'
import type {
  DataConnectionStatus,
  FarmerInquiryRecord,
  InquiryFulfillmentUpdate,
  InquiryStatus,
  MedicineRecord,
} from '../../types/pharmacy'
import { CheckCircleIcon, CloseIcon } from '../icons/PharmacyIcons'
import { RequestDetailsPage } from './RequestDetailsPage'
import {
  RequestFilters,
  type InquiryStatusCounts,
  type RequestDateRange,
  type RequestSortOrder,
} from './RequestFilters'
import { RequestOverview } from './RequestOverview'
import { RequestTable } from './RequestTable'

interface FarmerRequestsViewProps {
  inquiries: FarmerInquiryRecord[]
  medicines: MedicineRecord[]
  connectionStatus: DataConnectionStatus
  errorMessage?: string | null
  onRefresh?: () => void
  onRespondInquiry?: (
    inquiryId: string,
    nextStatus: InquiryStatus,
    pharmacyResponse?: string,
    fulfillment?: InquiryFulfillmentUpdate,
  ) => void
}

const PAGE_SIZE = 12

function isWithinDateRange(isoString: string | undefined, range: RequestDateRange): boolean {
  if (range === 'ALL' || !isoString) return true
  const itemDate = new Date(isoString)
  if (Number.isNaN(itemDate.getTime())) return true

  const now = new Date()
  if (range === 'TODAY') {
    return (
      itemDate.getFullYear() === now.getFullYear() &&
      itemDate.getMonth() === now.getMonth() &&
      itemDate.getDate() === now.getDate()
    )
  }

  const diffDays = (now.getTime() - itemDate.getTime()) / (1000 * 60 * 60 * 24)
  if (range === 'LAST_7_DAYS') return diffDays <= 7
  if (range === 'LAST_30_DAYS') return diffDays <= 30
  return true
}

function getInquiryTimestamp(item: FarmerInquiryRecord): number {
  const source = item.receivedAtIso || item.receivedOn
  const time = new Date(source).getTime()
  return Number.isNaN(time) ? 0 : time
}

function scrollPageToTop() {
  window.scrollTo({ top: 0, behavior: 'smooth' })
}

export function FarmerRequestsView({
  inquiries,
  medicines,
  connectionStatus,
  errorMessage = null,
  onRefresh,
  onRespondInquiry,
}: FarmerRequestsViewProps) {
  const [searchQuery, setSearchQuery] = useState('')
  const [statusFilter, setStatusFilter] = useState<'ALL' | InquiryStatus>('ALL')
  const [dateRange, setDateRange] = useState<RequestDateRange>('ALL')
  const [sortOrder, setSortOrder] = useState<RequestSortOrder>('newest')
  const [currentPage, setCurrentPage] = useState(1)
  const [selectedInquiryId, setSelectedInquiryId] = useState<string | null>(null)
  const [feedbackToast, setFeedbackToast] = useState<string | null>(null)

  const hasDateSupport = useMemo(
    () => inquiries.some((item) => Boolean(item.receivedAtIso)),
    [inquiries],
  )

  const statusCounts = useMemo<InquiryStatusCounts>(
    () => ({
      ALL: inquiries.length,
      PENDING: inquiries.filter((item) => item.status === 'PENDING' || !item.status).length,
      RESPONDED: inquiries.filter((item) => item.status === 'RESPONDED').length,
      RESOLVED: inquiries.filter((item) => item.status === 'RESOLVED').length,
    }),
    [inquiries],
  )

  const filteredAndSortedInquiries = useMemo(() => {
    const query = searchQuery.trim().toLowerCase()

    const filtered = inquiries.filter((item) => {
      const matchesMultiMed =
        item.requestedMedicines?.some((m) =>
          m.medicineName.toLowerCase().includes(query),
        ) ?? false
      const matchesSearch =
        !query ||
        item.medicineName.toLowerCase().includes(query) ||
        matchesMultiMed ||
        item.inquiryId.toLowerCase().includes(query) ||
        (item.farmerName?.toLowerCase().includes(query) ?? false) ||
        (item.farmerLocation?.toLowerCase().includes(query) ?? false)

      const normalizedStatus = item.status ?? 'PENDING'
      const matchesStatus =
        statusFilter === 'ALL' || normalizedStatus === statusFilter

      const matchesDate = isWithinDateRange(item.receivedAtIso, dateRange)

      return matchesSearch && matchesStatus && matchesDate
    })

    return [...filtered].sort((a, b) => {
      if (sortOrder === 'medicine_asc') {
        return a.medicineName.localeCompare(b.medicineName)
      }
      const timeA = getInquiryTimestamp(a)
      const timeB = getInquiryTimestamp(b)
      if (timeA !== timeB) {
        return sortOrder === 'oldest' ? timeA - timeB : timeB - timeA
      }
      return sortOrder === 'oldest'
        ? a.inquiryId.localeCompare(b.inquiryId)
        : b.inquiryId.localeCompare(a.inquiryId)
    })
  }, [inquiries, searchQuery, statusFilter, dateRange, sortOrder])

  const totalPages = Math.max(1, Math.ceil(filteredAndSortedInquiries.length / PAGE_SIZE))
  const safePage = Math.min(currentPage, totalPages)

  const paginatedInquiries = useMemo(() => {
    const startIndex = (safePage - 1) * PAGE_SIZE
    return filteredAndSortedInquiries.slice(startIndex, startIndex + PAGE_SIZE)
  }, [filteredAndSortedInquiries, safePage])

  const selectedInquiry = useMemo(
    () => inquiries.find((item) => item.inquiryId === selectedInquiryId) ?? null,
    [inquiries, selectedInquiryId],
  )

  const matchedMedicineForSelected = useMemo(() => {
    if (!selectedInquiry) return undefined
    const target = selectedInquiry.medicineName.trim().toLowerCase()
    return medicines.find((med) => med.medicineName.trim().toLowerCase() === target)
  }, [medicines, selectedInquiry])

  const hasActiveFilters =
    searchQuery.trim().length > 0 ||
    statusFilter !== 'ALL' ||
    dateRange !== 'ALL' ||
    sortOrder !== 'newest'

  function handleClearFilters() {
    setSearchQuery('')
    setStatusFilter('ALL')
    setDateRange('ALL')
    setSortOrder('newest')
    setCurrentPage(1)
  }

  function handleStatusChange(nextStatus: 'ALL' | InquiryStatus) {
    setStatusFilter(nextStatus)
    setCurrentPage(1)
  }

  function handleSearchChange(value: string) {
    setSearchQuery(value)
    setCurrentPage(1)
  }

  function handleDateRangeChange(range: RequestDateRange) {
    setDateRange(range)
    setCurrentPage(1)
  }

  function handleSortChange(sort: RequestSortOrder) {
    setSortOrder(sort)
    setCurrentPage(1)
  }

  function handleOpenDetails(item: FarmerInquiryRecord) {
    setSelectedInquiryId(item.inquiryId)
    scrollPageToTop()
  }

  function handleBackToRequests() {
    setSelectedInquiryId(null)
    scrollPageToTop()
  }

  function handleSubmitResponse(
    inquiryId: string,
    nextStatus: InquiryStatus,
    pharmacyResponse?: string,
    fulfillment?: InquiryFulfillmentUpdate,
  ) {
    onRespondInquiry?.(inquiryId, nextStatus, pharmacyResponse, fulfillment)
    setFeedbackToast(
      nextStatus === 'RESOLVED'
        ? `Request ${inquiryId} marked as Resolved.`
        : `Availability reply sent for ${inquiryId}.`,
    )
  }

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
      {feedbackToast && (
        <div className="toast-feedback" role="status">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <CheckCircleIcon size={18} />
            <span>{feedbackToast}</span>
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

      {selectedInquiry ? (
        <RequestDetailsPage
          key={selectedInquiry.inquiryId}
          inquiry={selectedInquiry}
          medicines={medicines}
          matchedMedicine={matchedMedicineForSelected}
          onBack={handleBackToRequests}
          onSubmitResponse={handleSubmitResponse}
        />
      ) : (
        <>
          {/* Overview Statistics Cards */}
          <RequestOverview
            inquiries={inquiries}
            isLoading={connectionStatus === 'loading'}
          />

          {/* Outside Status Pills + Search & Date/Sort Bar */}
          <RequestFilters
            searchQuery={searchQuery}
            onSearchChange={handleSearchChange}
            statusFilter={statusFilter}
            onStatusChange={handleStatusChange}
            statusCounts={statusCounts}
            dateRange={dateRange}
            onDateRangeChange={handleDateRangeChange}
            sortOrder={sortOrder}
            onSortOrderChange={handleSortChange}
            hasDateSupport={hasDateSupport}
            hasActiveFilters={hasActiveFilters}
            onClearFilters={handleClearFilters}
            filteredCount={filteredAndSortedInquiries.length}
            totalCount={inquiries.length}
          />

          {/* Clean Cards Grid (Click any card to open full details page) */}
          <RequestTable
            inquiries={paginatedInquiries}
            medicines={medicines}
            totalCount={inquiries.length}
            connectionStatus={connectionStatus}
            errorMessage={errorMessage}
            hasActiveFilters={hasActiveFilters}
            currentPage={safePage}
            totalPages={totalPages}
            onPageChange={setCurrentPage}
            onClearFilters={handleClearFilters}
            onRetry={onRefresh}
            onViewDetails={handleOpenDetails}
          />
        </>
      )}
    </div>
  )
}
