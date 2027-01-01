import { useRef, useState, type FormEvent } from 'react'
import {
  registerPharmacyAccount,
  signInPharmacyAccount,
} from '../../services/pharmacyAuthService'
import type {
  DocumentSlotId,
  PharmacyAuthSession,
  VerifiedDocumentRecord,
} from '../../types/auth'
import {
  formatFileSize,
  getPublicWebsiteUrl,
  isValidEmailAddress,
  isValidIndianPhone,
  isValidPinCode,
  maskSensitiveId,
  REGISTRATION_DOCUMENT_SLOTS,
  validateBusinessRegFormat,
  validateCouncilRegFormat,
  validateDrugLicenseFormat,
  validateGovernmentIdFormat,
  validateLicenseDateRange,
  validatePasswordRules,
  verifyUploadedDocument,
} from '../../utils/documentVerification'
import {
  AlertTriangleIcon,
  ArrowLeftIcon,
  ArrowRightIcon,
  CheckCircleIcon,
  CheckIcon,
  CloseIcon,
  EyeIcon,
  EyeOffIcon,
  FileTextIcon,
  LockIcon,
  MailIcon,
  MoonIcon,
  PhoneIcon,
  StoreIcon,
  SunIcon,
  UploadIcon,
  UserIcon,
} from '../icons/PharmacyIcons'
import type { AppThemeMode } from '../PharmacyTopbar'
import { ThemedSelect } from '../ThemedSelect'

export type AuthMode = 'login' | 'register'

interface PharmacyAuthPortalProps {
  initialMode: AuthMode
  theme: AppThemeMode
  onToggleTheme: () => void
  onAuthenticated: (session: PharmacyAuthSession) => void
  initialNotice?: string | null
}

const INDIAN_STATES = [
  'Maharashtra',
  'Gujarat',
  'Karnataka',
  'Madhya Pradesh',
  'Rajasthan',
  'Punjab',
  'Haryana',
  'Uttar Pradesh',
  'Tamil Nadu',
  'Andhra Pradesh',
  'Telangana',
  'Bihar',
  'West Bengal',
  'Other State / UT',
]

const PHARMACY_TYPES = [
  'Rural Veterinary Medical Store',
  'District Veterinary Chemist',
  'Cooperative Veterinary Dispensary',
  'Agri-Vet Medical Store',
]

const REGISTRATION_STEPS = [
  { step: 1, title: 'Pharmacy' },
  { step: 2, title: 'Owner' },
  { step: 3, title: 'Documents' },
] as const

const REQUIRED_DOC_SLOTS = REGISTRATION_DOCUMENT_SLOTS.filter((s) => s.required)

export function PharmacyAuthPortal({
  initialMode,
  theme,
  onToggleTheme,
  onAuthenticated,
  initialNotice = null,
}: PharmacyAuthPortalProps) {
  const [mode, setMode] = useState<AuthMode>(initialMode)
  const [notice, setNotice] = useState<string | null>(initialNotice)
  const [errorBanner, setErrorBanner] = useState<string | null>(null)

  // Sign-In state
  const [loginIdentifier, setLoginIdentifier] = useState('')
  const [loginPassword, setLoginPassword] = useState('')
  const [showLoginPassword, setShowLoginPassword] = useState(false)
  const [loginErrors, setLoginErrors] = useState<{
    identifier?: string
    password?: string
  }>({})
  const [isLoggingIn, setIsLoggingIn] = useState(false)

  // Registration Stepper (1: Pharmacy & Login, 2: Owner Details, 3: Verification Documents)
  const [regStep, setRegStep] = useState<1 | 2 | 3>(1)

  // Step 1
  const [pharmacyName, setPharmacyName] = useState('')
  const [pharmacyType, setPharmacyType] = useState(PHARMACY_TYPES[0])
  const [streetAddress, setStreetAddress] = useState('')
  const [district, setDistrict] = useState('')
  const [stateName, setStateName] = useState(INDIAN_STATES[0])
  const [pinCode, setPinCode] = useState('')
  const [regEmail, setRegEmail] = useState('')
  const [regPhone, setRegPhone] = useState('')
  const [regPassword, setRegPassword] = useState('')
  const [regConfirmPassword, setRegConfirmPassword] = useState('')
  const [showRegPassword, setShowRegPassword] = useState(false)

  // Step 2
  const [ownerName, setOwnerName] = useState('')
  const [designation, setDesignation] = useState('Proprietor')
  const [pharmacistName, setPharmacistName] = useState('')
  const [pharmacistCouncilRegNo, setPharmacistCouncilRegNo] = useState('')
  const [ownerIdType, setOwnerIdType] = useState<
    'PAN' | 'PHARMACY_COUNCIL_ID' | 'UDYAM_ID'
  >('PAN')
  const [ownerIdRaw, setOwnerIdRaw] = useState('')

  // Step 3
  const [drugLicenseNumber, setDrugLicenseNumber] = useState('')
  const [licenseExpiryDate, setLicenseExpiryDate] = useState('')
  const [businessRegNumber, setBusinessRegNumber] = useState('')
  const [acceptedPolicy, setAcceptedPolicy] = useState(false)
  const [uploadedDocs, setUploadedDocs] = useState<
    Partial<Record<DocumentSlotId, VerifiedDocumentRecord>>
  >({})
  const [docErrors, setDocErrors] = useState<Partial<Record<DocumentSlotId, string>>>({})
  const [verifyingSlot, setVerifyingSlot] = useState<DocumentSlotId | null>(null)
  const docFileRefs = useRef<Partial<Record<DocumentSlotId, HTMLInputElement | null>>>({})

  const [regErrors, setRegErrors] = useState<Record<string, string>>({})
  const [isRegistering, setIsRegistering] = useState(false)

  function switchMode(nextMode: AuthMode) {
    setMode(nextMode)
    setErrorBanner(null)
    setNotice(null)
    setLoginErrors({})
    setRegErrors({})
  }

  function clearFieldError(field: string) {
    setRegErrors((prev) => {
      if (!(field in prev)) return prev
      const next = { ...prev }
      delete next[field]
      return next
    })
  }

  async function handleLoginSubmit(event: FormEvent) {
    event.preventDefault()
    const nextErrors: { identifier?: string; password?: string } = {}
    if (!loginIdentifier.trim()) {
      nextErrors.identifier = 'Username, email, or mobile number is required.'
    }
    if (!loginPassword) {
      nextErrors.password = 'Password is required.'
    }
    setLoginErrors(nextErrors)
    if (Object.keys(nextErrors).length > 0) return

    setIsLoggingIn(true)
    setErrorBanner(null)
    try {
      const result = await signInPharmacyAccount({
        identifier: loginIdentifier,
        password: loginPassword,
      })
      if (!result.ok || !result.session) {
        setErrorBanner(result.message)
        return
      }
      onAuthenticated(result.session)
    } finally {
      setIsLoggingIn(false)
    }
  }

  function validateStep(step: 1 | 2 | 3): Record<string, string> {
    const errs: Record<string, string> = {}

    if (step === 1) {
      if (pharmacyName.trim().length < 3) {
        errs.pharmacyName = 'Pharmacy name is required.'
      }
      if (streetAddress.trim().length < 5) {
        errs.streetAddress = 'Store street or town address is required.'
      }
      if (district.trim().length < 2) {
        errs.district = 'District is required.'
      }
      if (!isValidPinCode(pinCode)) {
        errs.pinCode = 'Enter a valid 6-digit PIN code.'
      }
      if (!isValidEmailAddress(regEmail)) {
        errs.regEmail = 'Enter a valid email address.'
      }
      if (!isValidIndianPhone(regPhone)) {
        errs.regPhone = 'Enter a valid 10-digit mobile number.'
      }
      if (!validatePasswordRules(regPassword).valid) {
        errs.regPassword = 'Use 8+ chars with uppercase, lowercase, and a number.'
      }
      if (!regConfirmPassword || regConfirmPassword !== regPassword) {
        errs.regConfirmPassword = 'Passwords must match.'
      }
    }

    if (step === 2) {
      if (ownerName.trim().length < 3) {
        errs.ownerName = 'Owner full name is required.'
      }
      if (pharmacistName.trim().length < 3) {
        errs.pharmacistName = 'Pharmacist name is required.'
      }
      if (!validateCouncilRegFormat(pharmacistCouncilRegNo)) {
        errs.pharmacistCouncilRegNo = 'Enter valid Pharmacy Council Reg. No.'
      }
      if (!validateGovernmentIdFormat(ownerIdType, ownerIdRaw)) {
        errs.ownerIdRaw =
          ownerIdType === 'PAN'
            ? 'Enter valid 10-character PAN (e.g. ABCDE1234F).'
            : ownerIdType === 'UDYAM_ID'
              ? 'Enter valid Udyam ID (e.g. UDYAM-MH-12-0012345).'
              : 'Enter a valid Council ID.'
      }
    }

    if (step === 3) {
      if (!validateDrugLicenseFormat(drugLicenseNumber)) {
        errs.drugLicenseNumber = 'Enter valid Drug Licence No. (e.g. MH-PZ1-2024-88120).'
      }
      const dateErrs = validateLicenseDateRange(undefined, licenseExpiryDate)
      if (dateErrs.expiryError) {
        errs.licenseExpiryDate = dateErrs.expiryError
      }
      if (!validateBusinessRegFormat(businessRegNumber)) {
        errs.businessRegNumber = 'Enter valid GSTIN or Business Registration No.'
      }
      for (const slot of REQUIRED_DOC_SLOTS) {
        if (!uploadedDocs[slot.id]) {
          errs[`doc_${slot.id}`] = `Upload a verified ${slot.title} file.`
        }
      }
      if (!acceptedPolicy) {
        errs.acceptedPolicy = 'Please confirm the prescription dispensing policy.'
      }
    }

    return errs
  }

  function handleNextStep() {
    const stepErrors = validateStep(regStep)
    setRegErrors(stepErrors)
    if (Object.keys(stepErrors).length > 0) {
      setErrorBanner('Please check the highlighted fields.')
      return
    }
    setErrorBanner(null)
    setRegStep((prev) => (prev < 3 ? ((prev + 1) as 1 | 2 | 3) : prev))
    window.scrollTo({ top: 0, behavior: 'smooth' })
  }

  async function handleFileSelect(slotId: DocumentSlotId, file: File) {
    const slot = REQUIRED_DOC_SLOTS.find((s) => s.id === slotId)
    if (!slot) return

    setVerifyingSlot(slotId)
    setDocErrors((prev) => {
      const next = { ...prev }
      delete next[slotId]
      return next
    })
    clearFieldError(`doc_${slotId}`)

    const refNum =
      slotId === 'drug-licence'
        ? drugLicenseNumber
        : slotId === 'pharmacist-reg'
          ? pharmacistCouncilRegNo
          : businessRegNumber

    const verification = await verifyUploadedDocument({
      file,
      slotId,
      title: slot.title,
      required: true,
      allowPdf: true,
      referenceNumber: refNum,
      expiryDate: slotId === 'drug-licence' ? licenseExpiryDate || undefined : undefined,
    })

    setVerifyingSlot(null)

    if (!verification.ok) {
      setDocErrors((prev) => ({ ...prev, [slotId]: verification.error }))
      return
    }

    setUploadedDocs((prev) => ({ ...prev, [slotId]: verification.document }))
  }

  async function handleRegistrationSubmit(event: FormEvent) {
    event.preventDefault()
    const stepErrors = validateStep(3)
    setRegErrors(stepErrors)
    if (Object.keys(stepErrors).length > 0) {
      setErrorBanner('Complete licence details and upload all 3 verified documents.')
      return
    }

    const docs = Object.values(uploadedDocs).filter(Boolean) as VerifiedDocumentRecord[]
    setIsRegistering(true)
    setErrorBanner(null)
    try {
      const result = await registerPharmacyAccount({
        email: regEmail,
        phone: regPhone,
        password: regPassword,
        accountRole:
          designation === 'Managing Pharmacist' ? 'PHARMACIST' : 'PHARMACY_OWNER',
        acceptedPolicy,
        pharmacyName,
        pharmacyType,
        emergencyAvailable: true,
        streetAddress,
        villageOrTown: district,
        district,
        state: stateName,
        pinCode,
        ownerName,
        designation,
        pharmacistName,
        pharmacistCouncilRegNo,
        ownerIdType,
        ownerIdMasked: maskSensitiveId(ownerIdRaw),
        drugLicenseNumber,
        licenseExpiryDate,
        businessRegNumber,
        documents: docs,
      })

      if (!result.ok || !result.session) {
        setErrorBanner(result.message)
        return
      }
      onAuthenticated(result.session)
    } finally {
      setIsRegistering(false)
    }
  }

  return (
    <div className="auth-portal-shell">
      <header className="auth-portal-topbar">
        <div className="auth-portal-brand">
          <div className="auth-brand-logo-ring">
            <img
              src="/images/logo-mark.png"
              alt="PashuArogya Official Logo"
              style={{ width: '100%', height: '100%', objectFit: 'contain' }}
            />
          </div>
          <div>
            <div className="auth-brand-title">PashuArogya</div>
            <div className="auth-brand-sub">Veterinary Pharmacy</div>
          </div>
        </div>

        <div className="auth-portal-topbar-actions">
          <a href={getPublicWebsiteUrl()} className="btn-secondary auth-back-public-btn">
            <ArrowLeftIcon size={15} />
            <span>Public Website</span>
          </a>
          <button
            type="button"
            className={`topbar-theme-icon-btn ${theme === 'dark' ? 'is-dark' : ''}`}
            onClick={onToggleTheme}
            aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}
          >
            <span className="topbar-theme-icon-wrap" aria-hidden="true">
              {theme === 'dark' ? <MoonIcon size={18} /> : <SunIcon size={18} />}
            </span>
          </button>
        </div>
      </header>

      <main className="auth-portal-main">
        <section
          className={`auth-card-centered ${mode === 'register' ? 'is-register' : ''}`}
          aria-label="Pharmacy Authentication"
        >
          <div className="auth-mode-tabs" role="tablist" aria-label="Authentication mode">
            <button
              type="button"
              role="tab"
              aria-selected={mode === 'login'}
              className={`auth-mode-tab ${mode === 'login' ? 'is-active' : ''}`}
              onClick={() => switchMode('login')}
            >
              Sign In
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={mode === 'register'}
              className={`auth-mode-tab ${mode === 'register' ? 'is-active' : ''}`}
              onClick={() => switchMode('register')}
            >
              Register Pharmacy
            </button>
          </div>

          {notice && (
            <div
              className="toast-feedback toast-feedback--success"
              style={{ marginBottom: '14px' }}
              role="status"
            >
              <CheckCircleIcon size={16} />
              <span>{notice}</span>
            </div>
          )}

          {errorBanner && (
            <div
              className="toast-feedback toast-feedback--error"
              style={{ marginBottom: '14px' }}
              role="alert"
            >
              <AlertTriangleIcon size={16} />
              <span>{errorBanner}</span>
            </div>
          )}

          {mode === 'login' ? (
            <form onSubmit={handleLoginSubmit} noValidate className="auth-form-body">
              <div className="auth-header-block">
                <h1 className="auth-card-title">Sign In</h1>
                <p className="auth-card-subtitle">Access your veterinary pharmacy portal.</p>
              </div>

              <div className="form-field">
                <label htmlFor="login-identifier" className="form-label">
                  Username, Email, or Mobile *
                </label>
                <div className="settings-password-wrap">
                  <span className="input-leading-icon">
                    <MailIcon size={15} />
                  </span>
                  <input
                    id="login-identifier"
                    type="text"
                    className="form-input has-leading-icon"
                    style={{ width: '100%' }}
                    value={loginIdentifier}
                    onChange={(e) => {
                      setLoginIdentifier(e.target.value)
                      setLoginErrors((p) => ({ ...p, identifier: undefined }))
                    }}
                    placeholder="ruralvet or demo.pharmacy@pashuarogya.example"
                    autoComplete="username"
                  />
                </div>
                {loginErrors.identifier && (
                  <span className="form-error">{loginErrors.identifier}</span>
                )}
              </div>

              <div className="form-field">
                <label htmlFor="login-password" className="form-label">
                  Password *
                </label>
                <div className="settings-password-wrap">
                  <span className="input-leading-icon">
                    <LockIcon size={15} />
                  </span>
                  <input
                    id="login-password"
                    type={showLoginPassword ? 'text' : 'password'}
                    className="form-input has-leading-icon"
                    style={{ width: '100%', paddingRight: '42px' }}
                    value={loginPassword}
                    onChange={(e) => {
                      setLoginPassword(e.target.value)
                      setLoginErrors((p) => ({ ...p, password: undefined }))
                    }}
                    placeholder="Enter password"
                    autoComplete="current-password"
                  />
                  <button
                    type="button"
                    className="settings-password-toggle"
                    onClick={() => setShowLoginPassword((p) => !p)}
                    aria-label={showLoginPassword ? 'Hide password' : 'Show password'}
                  >
                    {showLoginPassword ? <EyeOffIcon size={16} /> : <EyeIcon size={16} />}
                  </button>
                </div>
                {loginErrors.password && (
                  <span className="form-error">{loginErrors.password}</span>
                )}
              </div>

              <button
                type="submit"
                className="btn-primary auth-submit-btn"
                disabled={isLoggingIn}
              >
                <span>{isLoggingIn ? 'Signing In...' : 'Sign In'}</span>
              </button>

              <div className="auth-switch-hint">
                New pharmacy?{' '}
                <button
                  type="button"
                  className="auth-inline-link"
                  onClick={() => switchMode('register')}
                >
                  Create an account
                </button>
              </div>
            </form>
          ) : (
            <form onSubmit={handleRegistrationSubmit} noValidate className="auth-form-body">
              <div className="auth-header-block">
                <h1 className="auth-card-title">Register Pharmacy</h1>
                <p className="auth-card-subtitle">
                  Submit pharmacy details, owner details, and verification documents.
                </p>
              </div>

              <div className="auth-stepper auth-stepper--three" role="list" aria-label="Registration steps">
                {REGISTRATION_STEPS.map((item) => {
                  const isActive = regStep === item.step
                  const isDone = regStep > item.step
                  return (
                    <div
                      key={item.step}
                      role="listitem"
                      className={`auth-step-pill ${isActive ? 'is-active' : ''} ${isDone ? 'is-done' : ''}`}
                    >
                      <span className="auth-step-num">
                        {isDone ? <CheckIcon size={12} /> : item.step}
                      </span>
                      <span>{item.title}</span>
                    </div>
                  )
                })}
              </div>

              {/* Step 1: Pharmacy & Login Details */}
              {regStep === 1 && (
                <div className="form-grid">
                  <div className="form-field is-full">
                    <label htmlFor="reg-store-name" className="form-label">
                      Pharmacy Name *
                    </label>
                    <div className="settings-password-wrap">
                      <span className="input-leading-icon">
                        <StoreIcon size={15} />
                      </span>
                      <input
                        id="reg-store-name"
                        type="text"
                        className="form-input has-leading-icon"
                        style={{ width: '100%' }}
                        value={pharmacyName}
                        onChange={(e) => {
                          setPharmacyName(e.target.value)
                          clearFieldError('pharmacyName')
                        }}
                        placeholder="e.g. Krishi Pashu Medical Store"
                      />
                    </div>
                    {regErrors.pharmacyName && (
                      <span className="form-error">{regErrors.pharmacyName}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-store-type" className="form-label">
                      Pharmacy Type *
                    </label>
                    <ThemedSelect
                      id="reg-store-type"
                      ariaLabel="Pharmacy Type"
                      value={pharmacyType}
                      onChange={setPharmacyType}
                      options={PHARMACY_TYPES.map((typeOption) => ({
                        value: typeOption,
                        label: typeOption,
                      }))}
                    />
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-pin" className="form-label">
                      PIN Code *
                    </label>
                    <input
                      id="reg-pin"
                      type="text"
                      maxLength={6}
                      className="form-input"
                      value={pinCode}
                      onChange={(e) => {
                        setPinCode(e.target.value.replace(/\D/g, ''))
                        clearFieldError('pinCode')
                      }}
                      placeholder="413102"
                    />
                    {regErrors.pinCode && <span className="form-error">{regErrors.pinCode}</span>}
                  </div>

                  <div className="form-field is-full">
                    <label htmlFor="reg-street" className="form-label">
                      Store Address *
                    </label>
                    <input
                      id="reg-street"
                      type="text"
                      className="form-input"
                      value={streetAddress}
                      onChange={(e) => {
                        setStreetAddress(e.target.value)
                        clearFieldError('streetAddress')
                      }}
                      placeholder="Shop / Road / Town"
                    />
                    {regErrors.streetAddress && (
                      <span className="form-error">{regErrors.streetAddress}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-district" className="form-label">
                      District *
                    </label>
                    <input
                      id="reg-district"
                      type="text"
                      className="form-input"
                      value={district}
                      onChange={(e) => {
                        setDistrict(e.target.value)
                        clearFieldError('district')
                      }}
                      placeholder="Pune"
                    />
                    {regErrors.district && (
                      <span className="form-error">{regErrors.district}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-state" className="form-label">
                      State *
                    </label>
                    <ThemedSelect
                      id="reg-state"
                      ariaLabel="State"
                      value={stateName}
                      onChange={setStateName}
                      options={INDIAN_STATES.map((st) => ({ value: st, label: st }))}
                    />
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-email" className="form-label">
                      Email *
                    </label>
                    <div className="settings-password-wrap">
                      <span className="input-leading-icon">
                        <MailIcon size={15} />
                      </span>
                      <input
                        id="reg-email"
                        type="email"
                        className="form-input has-leading-icon"
                        style={{ width: '100%' }}
                        value={regEmail}
                        onChange={(e) => {
                          setRegEmail(e.target.value)
                          clearFieldError('regEmail')
                        }}
                        placeholder="store@pharmacy.in"
                        autoComplete="email"
                      />
                    </div>
                    {regErrors.regEmail && <span className="form-error">{regErrors.regEmail}</span>}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-phone" className="form-label">
                      Mobile Number *
                    </label>
                    <div className="settings-password-wrap">
                      <span className="input-leading-icon">
                        <PhoneIcon size={15} />
                      </span>
                      <input
                        id="reg-phone"
                        type="tel"
                        className="form-input has-leading-icon"
                        style={{ width: '100%' }}
                        value={regPhone}
                        onChange={(e) => {
                          setRegPhone(e.target.value)
                          clearFieldError('regPhone')
                        }}
                        placeholder="9822000000"
                        autoComplete="tel"
                      />
                    </div>
                    {regErrors.regPhone && <span className="form-error">{regErrors.regPhone}</span>}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-password" className="form-label">
                      Password *
                    </label>
                    <div className="settings-password-wrap">
                      <span className="input-leading-icon">
                        <LockIcon size={15} />
                      </span>
                      <input
                        id="reg-password"
                        type={showRegPassword ? 'text' : 'password'}
                        className="form-input has-leading-icon"
                        style={{ width: '100%', paddingRight: '40px' }}
                        value={regPassword}
                        onChange={(e) => {
                          setRegPassword(e.target.value)
                          clearFieldError('regPassword')
                        }}
                        placeholder="Min 8 chars, A-z & number"
                        autoComplete="new-password"
                      />
                      <button
                        type="button"
                        className="settings-password-toggle"
                        onClick={() => setShowRegPassword((p) => !p)}
                        aria-label={showRegPassword ? 'Hide password' : 'Show password'}
                      >
                        {showRegPassword ? <EyeOffIcon size={16} /> : <EyeIcon size={16} />}
                      </button>
                    </div>
                    {regErrors.regPassword && (
                      <span className="form-error">{regErrors.regPassword}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-confirm-password" className="form-label">
                      Confirm Password *
                    </label>
                    <div className="settings-password-wrap">
                      <span className="input-leading-icon">
                        <LockIcon size={15} />
                      </span>
                      <input
                        id="reg-confirm-password"
                        type={showRegPassword ? 'text' : 'password'}
                        className="form-input has-leading-icon"
                        style={{ width: '100%' }}
                        value={regConfirmPassword}
                        onChange={(e) => {
                          setRegConfirmPassword(e.target.value)
                          clearFieldError('regConfirmPassword')
                        }}
                        placeholder="Re-enter password"
                        autoComplete="new-password"
                      />
                    </div>
                    {regErrors.regConfirmPassword && (
                      <span className="form-error">{regErrors.regConfirmPassword}</span>
                    )}
                  </div>
                </div>
              )}

              {/* Step 2: Owner & Pharmacist Details */}
              {regStep === 2 && (
                <div className="form-grid">
                  <div className="form-field">
                    <label htmlFor="reg-owner-name" className="form-label">
                      Owner Full Name *
                    </label>
                    <div className="settings-password-wrap">
                      <span className="input-leading-icon">
                        <UserIcon size={15} />
                      </span>
                      <input
                        id="reg-owner-name"
                        type="text"
                        className="form-input has-leading-icon"
                        style={{ width: '100%' }}
                        value={ownerName}
                        onChange={(e) => {
                          setOwnerName(e.target.value)
                          clearFieldError('ownerName')
                        }}
                        placeholder="Owner name"
                      />
                    </div>
                    {regErrors.ownerName && (
                      <span className="form-error">{regErrors.ownerName}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-designation" className="form-label">
                      Role / Designation *
                    </label>
                    <ThemedSelect
                      id="reg-designation"
                      ariaLabel="Role or Designation"
                      value={designation}
                      onChange={setDesignation}
                      options={[
                        { value: 'Proprietor', label: 'Proprietor' },
                        { value: 'Managing Partner', label: 'Managing Partner' },
                        { value: 'Managing Pharmacist', label: 'Managing Pharmacist' },
                      ]}
                    />
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-pharmacist-name" className="form-label">
                      Registered Pharmacist Name *
                    </label>
                    <input
                      id="reg-pharmacist-name"
                      type="text"
                      className="form-input"
                      value={pharmacistName}
                      onChange={(e) => {
                        setPharmacistName(e.target.value)
                        clearFieldError('pharmacistName')
                      }}
                      placeholder="Pharmacist full name"
                    />
                    {regErrors.pharmacistName && (
                      <span className="form-error">{regErrors.pharmacistName}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-council-no" className="form-label">
                      Pharmacist Reg. No. *
                    </label>
                    <input
                      id="reg-council-no"
                      type="text"
                      className="form-input"
                      value={pharmacistCouncilRegNo}
                      onChange={(e) => {
                        setPharmacistCouncilRegNo(e.target.value.toUpperCase())
                        clearFieldError('pharmacistCouncilRegNo')
                      }}
                      placeholder="e.g. MH-PCI-48219"
                    />
                    {regErrors.pharmacistCouncilRegNo && (
                      <span className="form-error">{regErrors.pharmacistCouncilRegNo}</span>
                    )}
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-owner-id-type" className="form-label">
                      Owner ID Type *
                    </label>
                    <ThemedSelect<'PAN' | 'PHARMACY_COUNCIL_ID' | 'UDYAM_ID'>
                      id="reg-owner-id-type"
                      ariaLabel="Owner ID Type"
                      value={ownerIdType}
                      onChange={(val) => {
                        setOwnerIdType(val)
                        clearFieldError('ownerIdRaw')
                      }}
                      options={[
                        { value: 'PAN', label: 'PAN Card' },
                        { value: 'PHARMACY_COUNCIL_ID', label: 'Pharmacy Council ID' },
                        { value: 'UDYAM_ID', label: 'Udyam ID' },
                      ]}
                    />
                  </div>

                  <div className="form-field">
                    <label htmlFor="reg-owner-id-num" className="form-label">
                      ID Number *
                    </label>
                    <input
                      id="reg-owner-id-num"
                      type="text"
                      className="form-input"
                      value={ownerIdRaw}
                      onChange={(e) => {
                        setOwnerIdRaw(e.target.value.toUpperCase())
                        clearFieldError('ownerIdRaw')
                      }}
                      placeholder={
                        ownerIdType === 'PAN'
                          ? 'ABCDE1234F'
                          : ownerIdType === 'UDYAM_ID'
                            ? 'UDYAM-MH-12-0012345'
                            : 'MH-PCI-48219'
                      }
                    />
                    {regErrors.ownerIdRaw && (
                      <span className="form-error">{regErrors.ownerIdRaw}</span>
                    )}
                  </div>
                </div>
              )}

              {/* Step 3: Documents & Verification */}
              {regStep === 3 && (
                <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
                  <div className="form-grid">
                    <div className="form-field">
                      <label htmlFor="reg-drug-license" className="form-label">
                        Drug Licence No. *
                      </label>
                      <input
                        id="reg-drug-license"
                        type="text"
                        className="form-input"
                        value={drugLicenseNumber}
                        onChange={(e) => {
                          setDrugLicenseNumber(e.target.value.toUpperCase())
                          clearFieldError('drugLicenseNumber')
                        }}
                        placeholder="e.g. MH-PZ1-2024-88120"
                      />
                      {regErrors.drugLicenseNumber && (
                        <span className="form-error">{regErrors.drugLicenseNumber}</span>
                      )}
                    </div>

                    <div className="form-field">
                      <label htmlFor="reg-expiry-date" className="form-label">
                        Licence Expiry Date *
                      </label>
                      <input
                        id="reg-expiry-date"
                        type="date"
                        className="form-input"
                        value={licenseExpiryDate}
                        onChange={(e) => {
                          setLicenseExpiryDate(e.target.value)
                          clearFieldError('licenseExpiryDate')
                        }}
                      />
                      {regErrors.licenseExpiryDate && (
                        <span className="form-error">{regErrors.licenseExpiryDate}</span>
                      )}
                    </div>

                    <div className="form-field is-full">
                      <label htmlFor="reg-business-reg" className="form-label">
                        GSTIN / Business Reg. No. *
                      </label>
                      <input
                        id="reg-business-reg"
                        type="text"
                        className="form-input"
                        value={businessRegNumber}
                        onChange={(e) => {
                          setBusinessRegNumber(e.target.value.toUpperCase())
                          clearFieldError('businessRegNumber')
                        }}
                        placeholder="e.g. 27AAACR5055K1Z5"
                      />
                      {regErrors.businessRegNumber && (
                        <span className="form-error">{regErrors.businessRegNumber}</span>
                      )}
                    </div>
                  </div>

                  <div className="auth-doc-list">
                    {REQUIRED_DOC_SLOTS.map((slot) => {
                      const verifiedDoc = uploadedDocs[slot.id]
                      const slotError = docErrors[slot.id] || regErrors[`doc_${slot.id}`]
                      const isChecking = verifyingSlot === slot.id

                      return (
                        <div
                          key={slot.id}
                          className={`auth-doc-card ${verifiedDoc ? 'is-verified' : ''} ${slotError ? 'is-error' : ''}`}
                        >
                          <div className="auth-doc-card-row">
                            <div className="profile-doc-icon" aria-hidden="true">
                              <FileTextIcon size={16} />
                            </div>
                            <div style={{ flex: 1, minWidth: 0 }}>
                              <div className="auth-doc-title">{slot.title}</div>
                              {isChecking ? (
                                <div className="auth-doc-meta">Verifying document...</div>
                              ) : verifiedDoc ? (
                                <div className="auth-doc-verified-meta">
                                  <CheckCircleIcon size={13} />
                                  <span>
                                    Verified · {verifiedDoc.fileName} (
                                    {formatFileSize(verifiedDoc.fileSizeBytes)})
                                  </span>
                                </div>
                              ) : (
                                <div className="auth-doc-meta">PDF, JPG, or PNG</div>
                              )}
                            </div>

                            <div style={{ display: 'inline-flex', gap: '6px', flexShrink: 0 }}>
                              <input
                                ref={(el) => {
                                  docFileRefs.current[slot.id] = el
                                }}
                                type="file"
                                accept=".pdf,image/jpeg,image/png"
                                style={{ display: 'none' }}
                                onChange={(e) => {
                                  const picked = e.target.files?.[0]
                                  e.target.value = ''
                                  if (picked) {
                                    void handleFileSelect(slot.id, picked)
                                  }
                                }}
                                aria-label={`Upload ${slot.title}`}
                              />
                              <button
                                type="button"
                                className="btn-action btn-action-edit"
                                disabled={isChecking}
                                onClick={() => docFileRefs.current[slot.id]?.click()}
                              >
                                <UploadIcon size={13} />
                                <span>{verifiedDoc ? 'Replace' : 'Upload'}</span>
                              </button>
                              {verifiedDoc && (
                                <button
                                  type="button"
                                  className="btn-action btn-action-archive"
                                  onClick={() =>
                                    setUploadedDocs((prev) => {
                                      const next = { ...prev }
                                      delete next[slot.id]
                                      return next
                                    })
                                  }
                                  aria-label={`Remove ${slot.title}`}
                                >
                                  <CloseIcon size={13} />
                                </button>
                              )}
                            </div>
                          </div>

                          {slotError && (
                            <div className="form-error" style={{ marginTop: '6px' }}>
                              {slotError}
                            </div>
                          )}
                        </div>
                      )
                    })}
                  </div>

                  <label className="auth-checkbox-row">
                    <input
                      type="checkbox"
                      checked={acceptedPolicy}
                      onChange={(e) => {
                        setAcceptedPolicy(e.target.checked)
                        clearFieldError('acceptedPolicy')
                      }}
                    />
                    <span>
                      I agree to dispense prescription medicines only against a valid veterinary
                      prescription.
                    </span>
                  </label>
                  {regErrors.acceptedPolicy && (
                    <span className="form-error">{regErrors.acceptedPolicy}</span>
                  )}
                </div>
              )}

              <div className="auth-wizard-actions">
                {regStep > 1 ? (
                  <button
                    type="button"
                    className="btn-secondary"
                    onClick={() => {
                      setErrorBanner(null)
                      setRegStep((prev) => (prev - 1) as 1 | 2 | 3)
                    }}
                  >
                    <ArrowLeftIcon size={15} />
                    <span>Back</span>
                  </button>
                ) : (
                  <span className="auth-switch-hint" style={{ margin: 0 }}>
                    Have an account?{' '}
                    <button
                      type="button"
                      className="auth-inline-link"
                      onClick={() => switchMode('login')}
                    >
                      Sign in
                    </button>
                  </span>
                )}

                {regStep < 3 ? (
                  <button type="button" className="btn-primary" onClick={handleNextStep}>
                    <span>Next</span>
                    <ArrowRightIcon size={15} />
                  </button>
                ) : (
                  <button
                    type="submit"
                    className="btn-primary"
                    disabled={isRegistering || verifyingSlot !== null}
                  >
                    <span>{isRegistering ? 'Submitting...' : 'Submit Application'}</span>
                  </button>
                )}
              </div>
            </form>
          )}
        </section>
      </main>
    </div>
  )
}
