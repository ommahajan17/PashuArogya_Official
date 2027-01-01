import { useMemo, useState, type FormEvent } from 'react'
import type {
  DataConnectionStatus,
  DayOfWeek,
  PharmacyProfile,
  PharmacyTemporaryClosure,
  WeeklyOperatingDay,
} from '../../types/pharmacy'
import {
  AlertTriangleIcon,
  CheckCircleIcon,
  CloseIcon,
  RefreshIcon,
} from '../icons/PharmacyIcons'
import {
  MapLocationSection,
  type CoordinatesFormErrors,
  type CoordinatesFormValues,
} from './MapLocationSection'
import {
  PharmacyAddressSection,
  type AddressFormErrors,
  type AddressFormValues,
} from './PharmacyAddressSection'
import {
  TemporaryAvailabilitySection,
  type TemporaryClosureErrors,
} from './TemporaryAvailabilitySection'
import { WeeklyHoursSection } from './WeeklyHoursSection'

export interface LocationHoursUpdateValues {
  streetAddress: string
  villageOrTown: string
  taluka: string
  district: string
  state: string
  pinCode: string
  address: string
  latitude: number | null
  longitude: number | null
  weeklySchedule: WeeklyOperatingDay[]
  operatingHours: string
  temporaryClosure: PharmacyTemporaryClosure
}

interface LocationHoursViewProps {
  profile: PharmacyProfile | null
  connectionStatus: DataConnectionStatus
  onSaveLocationHours: (
    updates: LocationHoursUpdateValues,
  ) => Promise<{ ok: boolean; message: string }>
  onRefresh?: () => void
}

const DEFAULT_DAYS: DayOfWeek[] = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
]

function buildDefaultSchedule(): WeeklyOperatingDay[] {
  return DEFAULT_DAYS.map((day) => ({
    day,
    isClosed: false,
    openTime: day === 'Sunday' ? '09:00' : '08:30',
    closeTime: day === 'Sunday' ? '14:00' : '20:30',
  }))
}

interface FormDraftState {
  address: AddressFormValues
  coordinates: CoordinatesFormValues
  weeklySchedule: WeeklyOperatingDay[]
  temporaryClosure: PharmacyTemporaryClosure
}

function toInitialDraft(profile: PharmacyProfile | null): FormDraftState {
  return {
    address: {
      streetAddress: profile?.streetAddress ?? profile?.address ?? '',
      villageOrTown: profile?.villageOrTown ?? '',
      taluka: profile?.taluka ?? '',
      district: profile?.district ?? '',
      state: profile?.state ?? '',
      pinCode: profile?.pinCode ?? '',
    },
    coordinates: {
      latitude:
        profile?.latitude !== undefined && profile?.latitude !== null
          ? String(profile.latitude)
          : '',
      longitude:
        profile?.longitude !== undefined && profile?.longitude !== null
          ? String(profile.longitude)
          : '',
    },
    weeklySchedule: profile?.weeklySchedule
      ? profile.weeklySchedule.map((d) => ({ ...d }))
      : buildDefaultSchedule(),
    temporaryClosure: {
      isTemporarilyClosed: profile?.temporaryClosure?.isTemporarilyClosed ?? false,
      reason: profile?.temporaryClosure?.reason ?? '',
      reopenDate: profile?.temporaryClosure?.reopenDate ?? '',
    },
  }
}

function format12Hour(time24: string): string {
  const [hStr, mStr] = time24.split(':')
  const h = Number(hStr)
  const m = Number(mStr)
  if (Number.isNaN(h) || Number.isNaN(m)) return time24
  const suffix = h >= 12 ? 'PM' : 'AM'
  const h12 = h % 12 === 0 ? 12 : h % 12
  return `${String(h12).padStart(2, '0')}:${String(m).padStart(2, '0')} ${suffix}`
}

function formatAddressSummary(addr: AddressFormValues): string {
  const parts = [
    addr.streetAddress.trim(),
    addr.villageOrTown.trim(),
    addr.taluka.trim(),
    addr.district.trim(),
    addr.state.trim(),
  ].filter(Boolean)
  const base = parts.join(', ')
  const pin = addr.pinCode.trim()
  return pin ? `${base} - ${pin}` : base
}

function formatScheduleSummary(schedule: WeeklyOperatingDay[]): string {
  return schedule
    .map((item) => {
      const shortDay = item.day.slice(0, 3)
      if (item.isClosed) return `${shortDay}: Closed`
      return `${shortDay}: ${format12Hour(item.openTime)} – ${format12Hour(item.closeTime)}`
    })
    .join(' | ')
}

export function LocationHoursView({
  profile,
  connectionStatus,
  onSaveLocationHours,
  onRefresh,
}: LocationHoursViewProps) {
  const [draft, setDraft] = useState<FormDraftState | null>(null)
  const [addressErrors, setAddressErrors] = useState<AddressFormErrors>({})
  const [coordErrors, setCoordErrors] = useState<CoordinatesFormErrors>({})
  const [dayErrors, setDayErrors] = useState<Partial<Record<DayOfWeek, string>>>({})
  const [closureErrors, setClosureErrors] = useState<TemporaryClosureErrors>({})
  const [isSaving, setIsSaving] = useState(false)
  const [feedback, setFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)

  const baseDraft = useMemo(() => toInitialDraft(profile), [profile])
  const current = draft ?? baseDraft

  const isDirty = useMemo(() => {
    if (!draft) return false
    return JSON.stringify(draft) !== JSON.stringify(baseDraft)
  }, [draft, baseDraft])

  const formattedAddressPreview = useMemo(
    () => formatAddressSummary(current.address),
    [current.address],
  )

  const formattedHoursSummary = useMemo(
    () => formatScheduleSummary(current.weeklySchedule),
    [current.weeklySchedule],
  )

  function updateAddress(patch: Partial<AddressFormValues>) {
    setDraft((prev) => {
      const state = prev ?? baseDraft
      return { ...state, address: { ...state.address, ...patch } }
    })
    setAddressErrors((prev) => {
      const next = { ...prev }
      for (const key of Object.keys(patch)) {
        delete next[key as keyof AddressFormValues]
      }
      return next
    })
  }

  function updateCoordinates(patch: Partial<CoordinatesFormValues>) {
    setDraft((prev) => {
      const state = prev ?? baseDraft
      return { ...state, coordinates: { ...state.coordinates, ...patch } }
    })
    setCoordErrors((prev) => {
      const next = { ...prev }
      for (const key of Object.keys(patch)) {
        delete next[key as keyof CoordinatesFormValues]
      }
      return next
    })
  }

  function updateDay(day: DayOfWeek, patch: Partial<WeeklyOperatingDay>) {
    setDraft((prev) => {
      const state = prev ?? baseDraft
      return {
        ...state,
        weeklySchedule: state.weeklySchedule.map((item) =>
          item.day === day ? { ...item, ...patch } : item,
        ),
      }
    })
    setDayErrors((prev) => {
      if (!(day in prev)) return prev
      const next = { ...prev }
      delete next[day]
      return next
    })
  }

  function handleCopyMondayToWeekdays() {
    const monday = current.weeklySchedule.find((d) => d.day === 'Monday')
    if (!monday || monday.isClosed || monday.closeTime <= monday.openTime) return

    const weekdays: DayOfWeek[] = [
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
    ]

    setDraft((prev) => {
      const state = prev ?? baseDraft
      return {
        ...state,
        weeklySchedule: state.weeklySchedule.map((item) =>
          weekdays.includes(item.day)
            ? {
                ...item,
                isClosed: false,
                openTime: monday.openTime,
                closeTime: monday.closeTime,
              }
            : item,
        ),
      }
    })
    setDayErrors((prev) => {
      const next = { ...prev }
      for (const d of weekdays) {
        delete next[d]
      }
      return next
    })
  }

  function updateClosure(patch: Partial<PharmacyTemporaryClosure>) {
    setDraft((prev) => {
      const state = prev ?? baseDraft
      return {
        ...state,
        temporaryClosure: { ...state.temporaryClosure, ...patch },
      }
    })
    setClosureErrors({})
  }

  function handleReset() {
    setDraft(null)
    setAddressErrors({})
    setCoordErrors({})
    setDayErrors({})
    setClosureErrors({})
    setFeedback(null)
  }

  function validateAll(): boolean {
    const nextAddr: AddressFormErrors = {}
    if (!current.address.streetAddress.trim()) {
      nextAddr.streetAddress = 'Street address is required.'
    }
    if (!current.address.villageOrTown.trim()) {
      nextAddr.villageOrTown = 'Village or town is required.'
    }
    if (!current.address.district.trim()) {
      nextAddr.district = 'District is required.'
    }
    if (!current.address.state.trim()) {
      nextAddr.state = 'State is required.'
    }
    if (!current.address.pinCode.trim()) {
      nextAddr.pinCode = 'PIN code is required.'
    } else if (!/^\d{6}$/.test(current.address.pinCode.trim())) {
      nextAddr.pinCode = 'Enter a valid 6-digit PIN code.'
    }

    const nextCoord: CoordinatesFormErrors = {}
    const latStr = current.coordinates.latitude.trim()
    const lngStr = current.coordinates.longitude.trim()
    if (latStr !== '' || lngStr !== '') {
      const latNum = Number(latStr)
      const lngNum = Number(lngStr)
      if (latStr === '' || Number.isNaN(latNum) || latNum < -90 || latNum > 90) {
        nextCoord.latitude = 'Latitude must be a number between -90 and 90.'
      }
      if (lngStr === '' || Number.isNaN(lngNum) || lngNum < -180 || lngNum > 180) {
        nextCoord.longitude = 'Longitude must be a number between -180 and 180.'
      }
    }

    const nextDays: Partial<Record<DayOfWeek, string>> = {}
    for (const item of current.weeklySchedule) {
      if (!item.isClosed) {
        if (!item.openTime || !item.closeTime) {
          nextDays[item.day] = 'Opening and closing times are required.'
        } else if (item.closeTime <= item.openTime) {
          nextDays[item.day] = 'Closing time must be later than opening time.'
        }
      }
    }

    const nextClosure: TemporaryClosureErrors = {}
    if (current.temporaryClosure.isTemporarilyClosed) {
      if (!current.temporaryClosure.reason?.trim()) {
        nextClosure.reason = 'Please provide a reason for temporary closure.'
      }
    }

    setAddressErrors(nextAddr)
    setCoordErrors(nextCoord)
    setDayErrors(nextDays)
    setClosureErrors(nextClosure)

    return (
      Object.keys(nextAddr).length === 0 &&
      Object.keys(nextCoord).length === 0 &&
      Object.keys(nextDays).length === 0 &&
      Object.keys(nextClosure).length === 0
    )
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault()

    if (!validateAll()) {
      setFeedback({
        type: 'error',
        message: 'Please fix the highlighted address, coordinate, or schedule errors.',
      })
      return
    }

    const latStr = current.coordinates.latitude.trim()
    const lngStr = current.coordinates.longitude.trim()

    setIsSaving(true)
    setFeedback(null)
    try {
      const result = await onSaveLocationHours({
        streetAddress: current.address.streetAddress.trim(),
        villageOrTown: current.address.villageOrTown.trim(),
        taluka: current.address.taluka.trim(),
        district: current.address.district.trim(),
        state: current.address.state.trim(),
        pinCode: current.address.pinCode.trim(),
        address: formattedAddressPreview,
        latitude: latStr !== '' ? Number(latStr) : null,
        longitude: lngStr !== '' ? Number(lngStr) : null,
        weeklySchedule: current.weeklySchedule,
        operatingHours: formattedHoursSummary,
        temporaryClosure: {
          isTemporarilyClosed: current.temporaryClosure.isTemporarilyClosed,
          reason: current.temporaryClosure.reason?.trim() || undefined,
          reopenDate: current.temporaryClosure.reopenDate || undefined,
        },
      })

      setFeedback({
        type: result.ok ? 'success' : 'error',
        message: result.message,
      })

      if (result.ok) {
        setDraft(null)
      }
    } catch {
      setFeedback({
        type: 'error',
        message: 'Unexpected error occurred while saving location and operating hours.',
      })
    } finally {
      setIsSaving(false)
    }
  }

  if (connectionStatus === 'loading' && !profile) {
    return (
      <section className="dash-card" aria-label="Loading location and hours">
        <div className="table-empty-state" role="status">
          <div className="table-empty-title">Loading location &amp; hours…</div>
          <div>Retrieving pharmacy address, coordinates, and weekly schedule.</div>
        </div>
      </section>
    )
  }

  if (!profile) {
    return (
      <section className="dash-card" aria-label="Location and hours unavailable">
        <div className="table-empty-state" role="alert">
          <div className="table-empty-title">Location &amp; hours unavailable</div>
          <div>
            Verified premises address, coordinates, and operating hours load from the pharmacy backend API.
          </div>
          {onRefresh && (
            <div style={{ marginTop: '14px' }}>
              <button type="button" className="btn-secondary" onClick={onRefresh}>
                <RefreshIcon size={14} />
                <span>Retry</span>
              </button>
            </div>
          )}
        </div>
      </section>
    )
  }

  return (
    <form
      id="location-hours-form"
      onSubmit={handleSubmit}
      noValidate
      style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}
    >
      {feedback && (
        <div
          className={`toast-feedback ${
            feedback.type === 'error' ? 'toast-feedback--error' : ''
          }`}
          role={feedback.type === 'error' ? 'alert' : 'status'}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            {feedback.type === 'error' ? (
              <AlertTriangleIcon size={18} />
            ) : (
              <CheckCircleIcon size={18} />
            )}
            <span>{feedback.message}</span>
          </div>
          <button
            type="button"
            onClick={() => setFeedback(null)}
            aria-label="Dismiss feedback"
            style={{ color: 'inherit', padding: '2px 6px', borderRadius: '4px' }}
          >
            <CloseIcon size={14} />
          </button>
        </div>
      )}

      {isDirty && (
        <div className="profile-edit-bar" role="region" aria-label="Unsaved location and schedule changes">
          <span style={{ fontSize: '0.86rem', fontWeight: 600, color: 'var(--pa-forest-ink)' }}>
            You have unsaved changes to your pharmacy address or operating hours.
          </span>
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <button
              type="button"
              className="btn-secondary"
              onClick={handleReset}
              disabled={isSaving}
            >
              Cancel / Reset
            </button>
            <button
              type="submit"
              className="btn-primary"
              disabled={isSaving}
            >
              {isSaving ? 'Saving Changes…' : 'Save Changes'}
            </button>
          </div>
        </div>
      )}

      {/* Balanced Address + Map Grid */}
      <div className="location-top-grid">
        <PharmacyAddressSection
          values={current.address}
          errors={addressErrors}
          onChange={updateAddress}
        />

        <MapLocationSection
          values={current.coordinates}
          errors={coordErrors}
          onChange={updateCoordinates}
        />
      </div>

      {/* Weekly Operating Hours */}
      <WeeklyHoursSection
        schedule={current.weeklySchedule}
        dayErrors={dayErrors}
        onUpdateDay={updateDay}
        onCopyMondayToWeekdays={handleCopyMondayToWeekdays}
      />

      {/* Temporary Availability / Closure */}
      <TemporaryAvailabilitySection
        value={current.temporaryClosure}
        errors={closureErrors}
        onChange={updateClosure}
      />

      {/* Bottom Save / Reset Controls */}
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'flex-end',
          gap: '10px',
        }}
      >
        <button
          type="button"
          className="btn-secondary"
          onClick={handleReset}
          disabled={!isDirty || isSaving}
        >
          Cancel
        </button>
        <button type="submit" className="btn-primary" disabled={isSaving}>
          {isSaving ? 'Saving Changes…' : 'Save Changes'}
        </button>
      </div>
    </form>
  )
}

