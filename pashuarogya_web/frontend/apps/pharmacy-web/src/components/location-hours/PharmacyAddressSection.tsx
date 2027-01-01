import { MapPinIcon } from '../icons/PharmacyIcons'

export interface AddressFormValues {
  streetAddress: string
  villageOrTown: string
  taluka: string
  district: string
  state: string
  pinCode: string
}

export type AddressFormErrors = Partial<Record<keyof AddressFormValues, string>>

interface PharmacyAddressSectionProps {
  values: AddressFormValues
  errors: AddressFormErrors
  onChange: (patch: Partial<AddressFormValues>) => void
}

export function PharmacyAddressSection({
  values,
  errors,
  onChange,
}: PharmacyAddressSectionProps) {
  return (
    <section className="dash-card" aria-labelledby="address-section-heading">
      <div className="dash-card-header">
        <div className="dash-card-title-group">
          <span className="dash-card-icon">
            <MapPinIcon size={18} />
          </span>
          <h2 id="address-section-heading" className="dash-card-title">
            Pharmacy Address
          </h2>
        </div>
      </div>

      <div className="form-grid">
        <div className="form-field is-full">
          <label htmlFor="loc-street-address" className="form-label">
            Address / Street <span style={{ color: '#b91c1c' }}>*</span>
          </label>
          <input
            id="loc-street-address"
            type="text"
            className="form-input"
            value={values.streetAddress}
            onChange={(e) => onChange({ streetAddress: e.target.value })}
            placeholder="e.g. Market Yard Road, Near Krishi Bhavan"
          />
          {errors.streetAddress && (
            <span className="form-error">{errors.streetAddress}</span>
          )}
        </div>

        <div className="form-field">
          <label htmlFor="loc-village" className="form-label">
            Village or Town <span style={{ color: '#b91c1c' }}>*</span>
          </label>
          <input
            id="loc-village"
            type="text"
            className="form-input"
            value={values.villageOrTown}
            onChange={(e) => onChange({ villageOrTown: e.target.value })}
            placeholder="e.g. Baramati"
          />
          {errors.villageOrTown && (
            <span className="form-error">{errors.villageOrTown}</span>
          )}
        </div>

        <div className="form-field">
          <label htmlFor="loc-taluka" className="form-label">
            Taluka / Tehsil
          </label>
          <input
            id="loc-taluka"
            type="text"
            className="form-input"
            value={values.taluka}
            onChange={(e) => onChange({ taluka: e.target.value })}
            placeholder="e.g. Baramati"
          />
        </div>

        <div className="form-field">
          <label htmlFor="loc-district" className="form-label">
            District <span style={{ color: '#b91c1c' }}>*</span>
          </label>
          <input
            id="loc-district"
            type="text"
            className="form-input"
            value={values.district}
            onChange={(e) => onChange({ district: e.target.value })}
            placeholder="e.g. Pune"
          />
          {errors.district && <span className="form-error">{errors.district}</span>}
        </div>

        <div className="form-field">
          <label htmlFor="loc-state" className="form-label">
            State <span style={{ color: '#b91c1c' }}>*</span>
          </label>
          <input
            id="loc-state"
            type="text"
            className="form-input"
            value={values.state}
            onChange={(e) => onChange({ state: e.target.value })}
            placeholder="e.g. Maharashtra"
          />
          {errors.state && <span className="form-error">{errors.state}</span>}
        </div>

        <div className="form-field is-full">
          <label htmlFor="loc-pincode" className="form-label">
            PIN Code <span style={{ color: '#b91c1c' }}>*</span>
          </label>
          <input
            id="loc-pincode"
            type="text"
            inputMode="numeric"
            maxLength={6}
            className="form-input"
            value={values.pinCode}
            onChange={(e) => onChange({ pinCode: e.target.value })}
            placeholder="6-digit PIN code (e.g. 413102)"
            style={{ maxWidth: '220px' }}
          />
          {errors.pinCode && <span className="form-error">{errors.pinCode}</span>}
        </div>
      </div>
    </section>
  )
}

