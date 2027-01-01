import { useState } from 'react'
import {
  ArrowRightIcon,
  MapPinIcon,
  NavigationIcon,
} from '../icons/PharmacyIcons'

export interface CoordinatesFormValues {
  latitude: string
  longitude: string
}

export type CoordinatesFormErrors = Partial<Record<keyof CoordinatesFormValues, string>>

interface MapLocationSectionProps {
  values: CoordinatesFormValues
  errors: CoordinatesFormErrors
  onChange: (patch: Partial<CoordinatesFormValues>) => void
}

export function MapLocationSection({
  values,
  errors,
  onChange,
}: MapLocationSectionProps) {
  const [geoLoading, setGeoLoading] = useState(false)
  const [geoFeedback, setGeoFeedback] = useState<{
    type: 'success' | 'error'
    message: string
  } | null>(null)

  const parsedLat = Number(values.latitude)
  const parsedLng = Number(values.longitude)
  const hasValidCoordinates =
    values.latitude.trim() !== '' &&
    values.longitude.trim() !== '' &&
    !Number.isNaN(parsedLat) &&
    !Number.isNaN(parsedLng) &&
    parsedLat >= -90 &&
    parsedLat <= 90 &&
    parsedLng >= -180 &&
    parsedLng <= 180

  const mapLat = hasValidCoordinates ? parsedLat : 18.1517
  const mapLng = hasValidCoordinates ? parsedLng : 74.5777
  const lonDelta = 0.014
  const latDelta = 0.009
  const osmBbox = [
    (mapLng - lonDelta).toFixed(5),
    (mapLat - latDelta).toFixed(5),
    (mapLng + lonDelta).toFixed(5),
    (mapLat + latDelta).toFixed(5),
  ].join(',')
  const osmEmbedUrl = `https://www.openstreetmap.org/export/embed.html?bbox=${encodeURIComponent(osmBbox)}&layer=mapnik&marker=${encodeURIComponent(`${mapLat},${mapLng}`)}`

  function handleUseCurrentLocation() {
    if (typeof navigator === 'undefined' || !navigator.geolocation) {
      setGeoFeedback({
        type: 'error',
        message: 'Geolocation unsupported. Enter coordinates below.',
      })
      return
    }

    setGeoLoading(true)
    setGeoFeedback(null)

    navigator.geolocation.getCurrentPosition(
      (position) => {
        const lat = position.coords.latitude.toFixed(6)
        const lng = position.coords.longitude.toFixed(6)
        onChange({ latitude: lat, longitude: lng })
        setGeoLoading(false)
        setGeoFeedback({
          type: 'success',
          message: `Location captured (${lat}, ${lng}).`,
        })
      },
      (err) => {
        setGeoLoading(false)
        let reason = 'Unable to retrieve location.'
        if (err.code === err.PERMISSION_DENIED) {
          reason = 'Location permission denied. Enter coordinates manually.'
        } else if (err.code === err.POSITION_UNAVAILABLE) {
          reason = 'Location unavailable. Enter coordinates manually.'
        } else if (err.code === err.TIMEOUT) {
          reason = 'Location timed out. Try again or enter manually.'
        }
        setGeoFeedback({ type: 'error', message: reason })
      },
      {
        enableHighAccuracy: true,
        timeout: 10000,
        maximumAge: 0,
      },
    )
  }

  return (
    <section className="dash-card" aria-labelledby="map-section-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <NavigationIcon size={18} />
          </span>
          <h2 id="map-section-heading" className="dash-card-title">
            Map Location &amp; Coordinates
          </h2>
        </div>
      </div>

      <div className="map-live-wrapper">
        <div className="map-live-toolbar">
          <div className="map-live-coords-pill">
            <MapPinIcon size={14} />
            <span>
              {hasValidCoordinates
                ? `${parsedLat.toFixed(4)}, ${parsedLng.toFixed(4)}`
                : 'Default preview (Baramati)'}
            </span>
          </div>

          <div className="map-live-actions">
            <button
              type="button"
              className="btn-secondary"
              onClick={handleUseCurrentLocation}
              disabled={geoLoading}
              style={{ fontSize: '0.8rem', padding: '6px 12px' }}
            >
              <NavigationIcon size={14} />
              <span>
                {geoLoading ? 'Detecting…' : 'Use Current Location'}
              </span>
            </button>

            <a
              href={`https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(`${mapLat},${mapLng}`)}`}
              target="_blank"
              rel="noopener noreferrer"
              className="dash-card-link"
              style={{ fontSize: '0.8rem' }}
            >
              <span>Open in Google Maps</span>
              <ArrowRightIcon size={13} />
            </a>
          </div>
        </div>

        <div className="map-live-frame-wrap">
          <iframe
            title="Pharmacy Map Location"
            src={osmEmbedUrl}
            className="map-live-iframe"
            loading="lazy"
          />
        </div>
      </div>

      {geoFeedback && (
        <div
          className={`connection-banner ${
            geoFeedback.type === 'error' ? 'is-error' : ''
          }`}
          style={{
            marginTop: '12px',
            backgroundColor: geoFeedback.type === 'success' ? '#f0fdf4' : undefined,
            borderColor: geoFeedback.type === 'success' ? '#bbf7d0' : undefined,
            color: geoFeedback.type === 'success' ? '#166534' : undefined,
          }}
          role={geoFeedback.type === 'error' ? 'alert' : 'status'}
        >
          <span>{geoFeedback.message}</span>
        </div>
      )}

      <div className="form-grid" style={{ marginTop: '16px' }}>
        <div className="form-field">
          <label htmlFor="loc-latitude" className="form-label">
            Latitude
          </label>
          <input
            id="loc-latitude"
            type="text"
            inputMode="decimal"
            className="form-input"
            value={values.latitude}
            onChange={(e) => onChange({ latitude: e.target.value })}
            placeholder="e.g. 18.1517"
          />
          {errors.latitude && <span className="form-error">{errors.latitude}</span>}
        </div>

        <div className="form-field">
          <label htmlFor="loc-longitude" className="form-label">
            Longitude
          </label>
          <input
            id="loc-longitude"
            type="text"
            inputMode="decimal"
            className="form-input"
            value={values.longitude}
            onChange={(e) => onChange({ longitude: e.target.value })}
            placeholder="e.g. 74.5777"
          />
          {errors.longitude && (
            <span className="form-error">{errors.longitude}</span>
          )}
        </div>
      </div>
    </section>
  )
}
