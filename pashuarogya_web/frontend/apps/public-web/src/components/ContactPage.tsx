import type { CSSProperties } from 'react'
import { useState } from 'react'
import { AmbientPageHero } from './AmbientPageHero'
import {
  ContactEmergencySymbol,
  ContactInquirySymbol,
  ContactPartnerSymbol,
  type ContactSymbolComponent,
} from './icons/ContactSymbols'

interface ContactPageProps {
  onNavigateHome: (sectionId?: string) => void
  onNavigateHowItWorks: () => void
  onNavigateAiHealth: () => void
  onNavigateForFarmers: () => void
  onNavigateForVeterinarians: () => void
  onNavigateForGoshalas: () => void
  onNavigateForPharmacies: () => void
  onNavigateCommunityHealth: () => void
  onNavigateAbout: () => void
}

interface ChannelCard {
  id: string
  num: string
  tag: string
  title: string
  desc: string
  chip: string
  isAlert?: boolean
  accentBg: string
  accentBorder: string
  Symbol: ContactSymbolComponent
}

interface FaqItem {
  id: string
  category: 'support' | 'partners' | 'safety'
  categoryLabel: string
  emoji: string
  accentBg: string
  accentBorder: string
  accentText: string
  question: string
  answer: string
  keyPoint: string
}

function symbolVars(item: { accentBg: string; accentBorder: string }): CSSProperties {
  return {
    '--sym-bg': item.accentBg,
    '--sym-border': item.accentBorder,
  } as CSSProperties
}

/* --- Section 2: Simple 3-Column Support Channels --- */
const SUPPORT_CHANNELS: readonly ChannelCard[] = [
  {
    id: 'inquiry-form',
    num: '01',
    tag: '💬 Direct Form',
    title: 'Web Inquiry Form',
    desc: 'Ask app questions, partnership doubts, or share community feedback below.',
    chip: 'Fastest Way to Reach Us',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    Symbol: ContactInquirySymbol,
  },
  {
    id: 'partner-onboarding',
    num: '02',
    tag: '🩺 Partners & Shops',
    title: 'Vet, Goshala & Store Support',
    desc: 'Get guidance on veterinary credential checks, shelter onboarding, or store setup.',
    chip: 'Structured Verification Check',
    accentBg: '#EFF6FF',
    accentBorder: '#BFDBFE',
    Symbol: ContactPartnerSymbol,
  },
  {
    id: 'emergency-care',
    num: '03',
    tag: '🚨 Emergency Care',
    title: 'Urgent Vet Notice',
    desc: 'Not an emergency clinic line. For bleeding or choking, visit a local doctor immediately.',
    chip: 'In-Person Vet Care First',
    isAlert: true,
    accentBg: '#FFF1F2',
    accentBorder: '#FECDD3',
    Symbol: ContactEmergencySymbol,
  },
]

/* --- Section 4: Streamlined Interactive Contact FAQs --- */
const CONTACT_FAQS: readonly FaqItem[] = [
  {
    id: 'faq-emergency',
    category: 'safety',
    categoryLabel: 'Emergency Care',
    emoji: '🚨',
    accentBg: '#FFF1F2',
    accentBorder: '#FECDD3',
    accentText: '#BE123C',
    question: 'Can I request urgent emergency animal treatment through this form?',
    answer:
      'No. This page is for general and partner support only. If an animal has severe bleeding, bloat, breathing distress, or toxic exposure, contact your nearest local veterinarian immediately.',
    keyPoint: 'Always call or visit a local vet right away for emergencies.',
  },
  {
    id: 'faq-partners',
    category: 'partners',
    categoryLabel: 'Onboarding',
    emoji: '🩺',
    accentBg: '#EFF6FF',
    accentBorder: '#BFDBFE',
    accentText: '#1D4ED8',
    question: 'How do veterinarians and pharmacies join the platform?',
    answer:
      'Pharmacies submit business registration, drug license documents, and store address using Pharmacy Portal in the top-right corner of the Home page. Veterinarians complete registration and clinical credential verification through admin review.',
    keyPoint: 'Verified documents keep farmer prescriptions & medicines safe.',
  },
  {
    id: 'faq-privacy',
    category: 'safety',
    categoryLabel: 'Privacy Rule',
    emoji: '🔒',
    accentBg: '#EEF2FF',
    accentBorder: '#C7D2FE',
    accentText: '#4338CA',
    question: 'Are farmer contact numbers and cattle details kept private?',
    answer:
      'Yes. Personal numbers, shed locations, and animal health records are strictly confidential and role-protected. They are never sold or displayed publicly.',
    keyPoint: 'Strict privacy control protects all farmers and herd logs.',
  },
  {
    id: 'faq-goshalas',
    category: 'partners',
    categoryLabel: 'Goshalas',
    emoji: '🏠',
    accentBg: '#FFFBEB',
    accentBorder: '#FDE68A',
    accentText: '#B45309',
    question: 'How can animal shelters and Goshalas join PashuArogya?',
    answer:
      'Registered goshala trusts can partner to track intake herds, schedule group vaccinations, keep digital cattle passports, and coordinate shelter doctor visits.',
    keyPoint: 'Track intake cows and herd immunity cleanly per shelter.',
  },
  {
    id: 'faq-cost',
    category: 'support',
    categoryLabel: 'Farmer Access',
    emoji: '🌾',
    accentBg: '#ECFDF5',
    accentBorder: '#A7F3D0',
    accentText: '#15803D',
    question: 'Is there a fee for rural farmers to use AI symptom guides?',
    answer:
      'No. Preliminary AI symptom guidance, vaccine reminders, and preventive animal education are built cleanly for rural farmers without paywalls.',
    keyPoint: 'Free preliminary health checks and vaccination awareness.',
  },
  {
    id: 'faq-mobile',
    category: 'support',
    categoryLabel: 'Mobile Apps',
    emoji: '📱',
    accentBg: '#F0FDFA',
    accentBorder: '#99F6E4',
    accentText: '#0F766E',
    question: 'When will the Farmer, Vet & Goshala mobile apps open for download?',
    answer:
      'Dedicated Flutter mobile apps for Farmers, Veterinarians, and Goshalas launch once initial regional validation builds finish. Verified release links will appear directly on PashuArogya.',
    keyPoint: 'Pharmacy stores can already onboard on Web; mobile apps follow launch.',
  },
]

export function ContactPage(_props: ContactPageProps) {
  const [heroFocus, setHeroFocus] = useState<'farmers' | 'partners' | 'pharmacies'>('farmers')
  const [activeChannelId, setActiveChannelId] = useState<string>(SUPPORT_CHANNELS[0].id)
  const [faqCategory, setFaqCategory] = useState<'all' | 'support' | 'partners' | 'safety'>('all')
  const [activeFaqId, setActiveFaqId] = useState<string>(CONTACT_FAQS[0].id)

  const [formData, setFormData] = useState({
    fullName: '',
    email: '',
    role: 'farmer',
    subject: '',
    message: '',
  })
  const [formErrors, setFormErrors] = useState<Record<string, string>>({})
  const [submissionAttempted, setSubmissionAttempted] = useState(false)

  const visibleFaqs = CONTACT_FAQS.filter((faq) =>
    faqCategory === 'all' ? true : faq.category === faqCategory,
  )
  const selectedFaq = visibleFaqs.find((faq) => faq.id === activeFaqId) ?? visibleFaqs[0]
  const selectedFaqIndex = Math.max(
    0,
    visibleFaqs.findIndex((faq) => faq.id === selectedFaq.id),
  )

  const handleInputChange = (
    e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>,
  ) => {
    const { name, value } = e.target
    setFormData((prev) => ({ ...prev, [name]: value }))
    if (formErrors[name]) {
      setFormErrors((prev) => ({ ...prev, [name]: '' }))
    }
  }

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()
    const errors: Record<string, string> = {}

    if (!formData.fullName.trim()) {
      errors.fullName = 'Please enter your name.'
    } else if (formData.fullName.trim().length < 2) {
      errors.fullName = 'Name must be at least 2 characters.'
    }

    if (!formData.email.trim()) {
      errors.email = 'Please enter your email address.'
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email.trim())) {
      errors.email = 'Please enter a valid email address.'
    }

    if (!formData.subject.trim()) {
      errors.subject = 'Please add a short subject.'
    }

    if (!formData.message.trim()) {
      errors.message = 'Please write your question or message.'
    } else if (formData.message.trim().length < 10) {
      errors.message = 'Message must be at least 10 characters.'
    }

    setFormErrors(errors)
    if (Object.keys(errors).length === 0) {
      setSubmissionAttempted(true)
    }
  }

  const heroInteractiveBar = (
    <div className="pa-farmer-hero-interactive">
      <div style={{ display: 'flex', flexWrap: 'wrap', gap: '0.5rem' }}>
        {[
          { id: 'farmers' as const, label: '🌾 Farmers & Owners' },
          { id: 'partners' as const, label: '🩺 Vets & Goshalas' },
          { id: 'pharmacies' as const, label: '💊 Medical Stores' },
        ].map((item) => {
          const active = heroFocus === item.id
          return (
            <button
              key={item.id}
              type="button"
              aria-pressed={active}
              className={`pa-farmer-hero-chip ${active ? 'is-active' : ''}`}
              onClick={() => setHeroFocus(item.id)}
            >
              {item.label}
            </button>
          )
        })}
      </div>

      <div className="pa-hero-spotlight-card">
        <span className="pa-hero-spotlight-dot" aria-hidden="true" />
        <span>
          {heroFocus === 'farmers' &&
            'Questions about AI symptom scans, vaccine reminders, or digital cow passports? Send us a message below.'}
          {heroFocus === 'partners' &&
            'Veterinarians and Goshala caretakers can inquire cleanly about clinical checks and pilot onboarding.'}
          {heroFocus === 'pharmacies' &&
            'Medical stores ready to onboard can open the Pharmacy Web Portal directly to register and list stock.'}
        </span>
      </div>
    </div>
  )

  return (
    <article
      style={{
        width: '100%',
        backgroundColor: '#FFFFFF',
        color: 'var(--color-text-main)',
      }}
    >
      {/* 1. Simple Contact Hero */}
      <AmbientPageHero
        pageKey="contact"
        customBadge="Platform Support"
        customTitle={
          <>
            Contact PashuArogya
            <br />
            We&apos;re Here to Help
          </>
        }
        customSubtitle="Reach out for farmer guidance, veterinarian onboarding, goshala programs, or medical store questions."
        extraContent={heroInteractiveBar}
      />

      {/* 2. Choose Your Support Channel (3 Clean Symbol Cards) */}
      <section aria-labelledby="contact-options-heading" className="pa-challenge-sym-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '620px', margin: '0 auto 2.5rem' }}>
            <span className="pa-section-eyebrow">How To Connect</span>
            <h2
              id="contact-options-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Choose Your Support Channel
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Pick the clearest path for your question.
            </p>
          </div>

          <div className="pa-vet-channels-grid">
            {SUPPORT_CHANNELS.map((card) => {
              const active = activeChannelId === card.id
              const CardSymbol = card.Symbol
              return (
                <button
                  key={card.id}
                  type="button"
                  aria-pressed={active}
                  className={`pa-farmer-prev-card ${active ? 'is-active' : ''}`}
                  onMouseEnter={() => setActiveChannelId(card.id)}
                  onClick={() => {
                    setActiveChannelId(card.id)
                    if (card.id === 'inquiry-form') {
                      document
                        .getElementById('contact-form-section')
                        ?.scrollIntoView({ behavior: 'smooth' })
                    }
                  }}
                >
                  <div className="pa-farmer-challenge-top">
                    <span className="pa-user-step-pill">{card.num}</span>
                    <span className="pa-user-platform-pill">{card.tag}</span>
                  </div>

                  <div
                    className="pa-user-symbol-stage"
                    style={symbolVars(card)}
                    aria-hidden="true"
                  >
                    <span className="pa-flow-symbol-ring" />
                    <CardSymbol />
                  </div>

                  <h3 className="pa-farmer-prev-title">{card.title}</h3>
                  <p className="pa-farmer-prev-desc">{card.desc}</p>

                  <span
                    className="pa-farmer-help-tick"
                    style={
                      card.isAlert
                        ? {
                            backgroundColor: '#FFF1F2',
                            borderColor: '#FECDD3',
                            color: '#BE123C',
                          }
                        : undefined
                    }
                  >
                    <span aria-hidden="true">{card.isAlert ? '!' : '✓'}</span>
                    <span>{card.chip}</span>
                  </span>
                </button>
              )
            })}
          </div>
        </div>
      </section>

      {/* 3. Simple Split Inquiry Form */}
      <section
        id="contact-form-section"
        aria-labelledby="contact-form-heading"
        className="pa-users-section"
      >
        <div className="container" style={{ maxWidth: '1120px' }}>
          <div className="pa-contact-split">
            {/* Left Clean Support Guide */}
            <aside className="pa-contact-info-panel">
              <div>
                <span className="pa-ai-benefits-eyebrow">Direct Message</span>
                <h2 id="contact-form-heading" className="pa-contact-info-title">
                  Send an Inquiry
                </h2>
                <p className="pa-contact-info-sub">
                  Fill out the quick form with your role and message.
                </p>
              </div>

              <div className="pa-contact-info-item">
                <span className="pa-contact-info-icon" aria-hidden="true">
                  🔒
                </span>
                <div>
                  <div style={{ fontWeight: 700, fontSize: '0.9rem' }}>Private &amp; Safe</div>
                  <div style={{ fontSize: '0.8rem', color: '#D8EFE1', lineHeight: 1.4 }}>
                    We never share or sell your contact info or farm records.
                  </div>
                </div>
              </div>

              <div className="pa-contact-info-item">
                <span className="pa-contact-info-icon" aria-hidden="true">
                  🩺
                </span>
                <div>
                  <div style={{ fontWeight: 700, fontSize: '0.9rem' }}>Not For Emergencies</div>
                  <div style={{ fontSize: '0.8rem', color: '#D8EFE1', lineHeight: 1.4 }}>
                    Always visit a local veterinarian right away for urgent illness.
                  </div>
                </div>
              </div>

              <div className="pa-contact-info-item">
                <span className="pa-contact-info-icon" aria-hidden="true">
                  💊
                </span>
                <div>
                  <div style={{ fontWeight: 700, fontSize: '0.9rem' }}>Medical Stores</div>
                  <div style={{ fontSize: '0.8rem', color: '#D8EFE1', lineHeight: 1.4 }}>
                    Medical stores can log in or register from Pharmacy Portal in the Home page header.
                  </div>
                </div>
              </div>
            </aside>

            {/* Right Crisp Form */}
            <div className="pa-contact-form-card">
              <div
                style={{
                  backgroundColor: '#EFF8F2',
                  border: '1px solid #C8E6D0',
                  borderRadius: '12px',
                  padding: '0.72rem 0.95rem',
                  marginBottom: '1.25rem',
                  fontSize: '0.82rem',
                  fontWeight: 600,
                  color: '#154E32',
                  lineHeight: 1.45,
                }}
              >
                <strong>Preview Mode:</strong> Inputs validate cleanly right here — live sending opens once backend mail routing goes live.
              </div>

              {submissionAttempted && (
                <div
                  role="alert"
                  style={{
                    backgroundColor: '#FFFBEB',
                    border: '1px solid #FDE68A',
                    borderRadius: '12px',
                    padding: '0.85rem 1rem',
                    marginBottom: '1.25rem',
                    fontSize: '0.84rem',
                    color: '#78350F',
                    lineHeight: 1.5,
                  }}
                >
                  <strong>Validated locally (Preview Mode):</strong> Backend message delivery is not connected yet, so no personal data was stored or transmitted.
                </div>
              )}

              <form onSubmit={handleSubmit} noValidate>
                <div className="pa-contact-field-grid">
                  <div>
                    <label htmlFor="contact-fullName" className="pa-contact-label">
                      Full Name <span style={{ color: '#DC2626' }}>*</span>
                    </label>
                    <input
                      type="text"
                      id="contact-fullName"
                      name="fullName"
                      value={formData.fullName}
                      onChange={handleInputChange}
                      placeholder="e.g. Ramesh Patel"
                      aria-required="true"
                      aria-invalid={!!formErrors.fullName}
                      aria-describedby={formErrors.fullName ? 'fullName-error' : undefined}
                      className={`pa-contact-input ${formErrors.fullName ? 'is-error' : ''}`}
                    />
                    {formErrors.fullName && (
                      <span id="fullName-error" className="pa-contact-error">
                        {formErrors.fullName}
                      </span>
                    )}
                  </div>

                  <div>
                    <label htmlFor="contact-email" className="pa-contact-label">
                      Email Address <span style={{ color: '#DC2626' }}>*</span>
                    </label>
                    <input
                      type="email"
                      id="contact-email"
                      name="email"
                      value={formData.email}
                      onChange={handleInputChange}
                      placeholder="name@example.com"
                      aria-required="true"
                      aria-invalid={!!formErrors.email}
                      aria-describedby={formErrors.email ? 'email-error' : undefined}
                      className={`pa-contact-input ${formErrors.email ? 'is-error' : ''}`}
                    />
                    {formErrors.email && (
                      <span id="email-error" className="pa-contact-error">
                        {formErrors.email}
                      </span>
                    )}
                  </div>
                </div>

                <div className="pa-contact-field-grid">
                  <div>
                    <label htmlFor="contact-role" className="pa-contact-label">
                      I am a...
                    </label>
                    <select
                      id="contact-role"
                      name="role"
                      value={formData.role}
                      onChange={handleInputChange}
                      className="pa-contact-input"
                    >
                      <option value="farmer">Farmer / Livestock Owner</option>
                      <option value="veterinarian">Licensed Veterinarian</option>
                      <option value="goshala">Goshala Caretaker</option>
                      <option value="pharmacy">Veterinary Pharmacy Owner</option>
                      <option value="researcher">NGO / Dairy Cooperative</option>
                      <option value="other">Other</option>
                    </select>
                  </div>

                  <div>
                    <label htmlFor="contact-subject" className="pa-contact-label">
                      Subject <span style={{ color: '#DC2626' }}>*</span>
                    </label>
                    <input
                      type="text"
                      id="contact-subject"
                      name="subject"
                      value={formData.subject}
                      onChange={handleInputChange}
                      placeholder="e.g. App onboarding question"
                      aria-required="true"
                      aria-invalid={!!formErrors.subject}
                      aria-describedby={formErrors.subject ? 'subject-error' : undefined}
                      className={`pa-contact-input ${formErrors.subject ? 'is-error' : ''}`}
                    />
                    {formErrors.subject && (
                      <span id="subject-error" className="pa-contact-error">
                        {formErrors.subject}
                      </span>
                    )}
                  </div>
                </div>

                <div style={{ marginBottom: '1.35rem' }}>
                  <label htmlFor="contact-message" className="pa-contact-label">
                    Message <span style={{ color: '#DC2626' }}>*</span>
                  </label>
                  <textarea
                    id="contact-message"
                    name="message"
                    rows={4}
                    value={formData.message}
                    onChange={handleInputChange}
                    placeholder="Write your question briefly..."
                    aria-required="true"
                    aria-invalid={!!formErrors.message}
                    aria-describedby={formErrors.message ? 'message-error' : undefined}
                    className={`pa-contact-input ${formErrors.message ? 'is-error' : ''}`}
                    style={{ resize: 'vertical' }}
                  />
                  {formErrors.message && (
                    <span id="message-error" className="pa-contact-error">
                      {formErrors.message}
                    </span>
                  )}
                </div>

                <div
                  style={{
                    display: 'flex',
                    flexWrap: 'wrap',
                    alignItems: 'center',
                    justifyContent: 'space-between',
                    gap: '1rem',
                  }}
                >
                  <button type="submit" className="pa-contact-submit-btn">
                    Send Message
                  </button>
                  <span style={{ fontSize: '0.8rem', color: '#4B6255', fontWeight: 500 }}>
                    Protected by strict data privacy.
                  </span>
                </div>
              </form>
            </div>
          </div>
        </div>
      </section>

      {/* 4. Interactive Contact FAQ Spotlight (Matching Site Theme) */}
      <section aria-labelledby="contact-faq-heading" className="pa-ai-faq-section">
        <div className="container" style={{ maxWidth: '1180px' }}>
          <div style={{ textAlign: 'center', maxWidth: '640px', margin: '0 auto 2.25rem' }}>
            <span className="pa-section-eyebrow">Quick Answers</span>
            <h2
              id="contact-faq-heading"
              style={{
                fontSize: 'clamp(1.75rem, 2.5vw, 2.35rem)',
                fontWeight: 800,
                color: '#113A24',
                letterSpacing: '-0.02em',
                lineHeight: 1.2,
                marginBottom: '0.55rem',
              }}
            >
              Frequently Asked Questions
            </h2>
            <p style={{ fontSize: '0.98rem', color: 'var(--color-text-muted)', lineHeight: 1.55 }}>
              Pick a category or tap any question for a quick, clear answer.
            </p>
          </div>

          <div className="pa-ai-boundary-filters" role="tablist" aria-label="Contact FAQ topics">
            {(
              [
                { id: 'all', label: 'All Questions (6)' },
                { id: 'support', label: '🌾 Support & Apps' },
                { id: 'partners', label: '🩺 Vets, Shelters & Shops' },
                { id: 'safety', label: '🚨 Emergencies & Privacy' },
              ] as const
            ).map((cat) => (
              <button
                key={cat.id}
                type="button"
                role="tab"
                aria-selected={faqCategory === cat.id}
                className={`pa-ai-filter-btn ${faqCategory === cat.id ? 'is-active' : ''}`}
                onClick={() => setFaqCategory(cat.id)}
              >
                {cat.label}
              </button>
            ))}
          </div>

          <div className="pa-ai-faq-split">
            <div className="pa-ai-faq-list">
              {visibleFaqs.map((faq) => {
                const isSelected = selectedFaq.id === faq.id
                return (
                  <button
                    key={faq.id}
                    type="button"
                    aria-expanded={isSelected}
                    className={`pa-ai-faq-btn ${isSelected ? 'is-active' : ''}`}
                    onClick={() => setActiveFaqId(faq.id)}
                  >
                    <div className="pa-ai-faq-btn-row">
                      <span
                        className="pa-ai-faq-emoji-box"
                        style={{
                          backgroundColor: faq.accentBg,
                          borderColor: faq.accentBorder,
                        }}
                        aria-hidden="true"
                      >
                        {faq.emoji}
                      </span>
                      <div className="pa-ai-faq-btn-content">
                        <span
                          className="pa-ai-faq-cat-pill"
                          style={{ color: faq.accentText }}
                        >
                          {faq.categoryLabel}
                        </span>
                        <div className="pa-ai-faq-q-text">{faq.question}</div>
                      </div>
                    </div>

                    {isSelected && (
                      <div className="pa-ai-faq-inline-answer">
                        <p>{faq.answer}</p>
                        <div
                          className="pa-ai-faq-keypoint"
                          style={{
                            backgroundColor: faq.accentBg,
                            borderColor: faq.accentBorder,
                          }}
                        >
                          <span aria-hidden="true">✓</span>
                          <span>{faq.keyPoint}</span>
                        </div>
                      </div>
                    )}
                  </button>
                )
              })}
            </div>

            <aside
              key={selectedFaq.id}
              className="pa-ai-faq-spotlight"
              aria-live="polite"
            >
              <div
                className="pa-ai-faq-spotlight-banner"
                style={{
                  backgroundColor: selectedFaq.accentBg,
                  borderColor: selectedFaq.accentBorder,
                }}
              >
                <div className="pa-ai-faq-spotlight-meta">
                  <span
                    className="pa-ai-faq-spotlight-emoji"
                    style={{ borderColor: selectedFaq.accentBorder }}
                    aria-hidden="true"
                  >
                    {selectedFaq.emoji}
                  </span>
                  <span
                    className="pa-ai-faq-cat-badge"
                    style={{ color: selectedFaq.accentText }}
                  >
                    {selectedFaq.categoryLabel}
                  </span>
                </div>

                <span className="pa-user-step-pill">
                  {selectedFaqIndex + 1} / {visibleFaqs.length}
                </span>
              </div>

              <div className="pa-ai-faq-spotlight-content">
                <h3 className="pa-ai-faq-spotlight-title">{selectedFaq.question}</h3>
                <p className="pa-ai-faq-spotlight-body">{selectedFaq.answer}</p>

                <div
                  className="pa-ai-faq-keypoint"
                  style={{
                    backgroundColor: selectedFaq.accentBg,
                    borderColor: selectedFaq.accentBorder,
                  }}
                >
                  <span className="pa-ai-faq-key-check" aria-hidden="true">
                    ✓
                  </span>
                  <span>{selectedFaq.keyPoint}</span>
                </div>

                <div className="pa-ai-faq-nav">
                  <button
                    type="button"
                    className="pa-ai-faq-nav-btn"
                    onClick={() => {
                      const prevIdx =
                        (selectedFaqIndex - 1 + visibleFaqs.length) % visibleFaqs.length
                      setActiveFaqId(visibleFaqs[prevIdx].id)
                    }}
                  >
                    Previous
                  </button>

                  <div className="pa-ai-faq-progress" aria-hidden="true">
                    {visibleFaqs.map((item) => (
                      <span
                        key={item.id}
                        className={`pa-ai-faq-step-bar ${
                          item.id === selectedFaq.id ? 'is-active' : ''
                        }`}
                      />
                    ))}
                  </div>

                  <button
                    type="button"
                    className="pa-ai-faq-nav-btn is-primary"
                    onClick={() => {
                      const nextIdx = (selectedFaqIndex + 1) % visibleFaqs.length
                      setActiveFaqId(visibleFaqs[nextIdx].id)
                    }}
                  >
                    Next Question
                  </button>
                </div>
              </div>
            </aside>
          </div>
        </div>
      </section>
    </article>
  )
}
