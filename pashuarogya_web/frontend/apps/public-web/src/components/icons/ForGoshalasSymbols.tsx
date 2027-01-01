import React from 'react'

export type GoshalaSymbolComponent = () => React.JSX.Element

/* --- 4 "Challenges Goshalas Face" Animated SVG Symbols --- */

export function GoshalaCapacitySymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FECDD3" opacity="0.75" />
      <path d="M12 31L32 15L52 31" stroke="#EA580C" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" />
      <rect x="17" y="30" width="30" height="20" rx="3" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2" />
      <path d="M24 38H40M24 44H34" stroke="#FDBA74" strokeWidth="2.5" strokeLinecap="round" />
      <g className="pa-sym-heart">
        <circle cx="48" cy="20" r="9" fill="#EF4444" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M48 15.8V20.5M48 23.4V23.6" stroke="#FFFFFF" strokeWidth="2.5" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function GoshalaLostHistorySymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#DDD6FE" opacity="0.75" />
      <g className="pa-sym-float-soft">
        <path
          d="M18 14H39L47 22V46L41.5 42.5L36.5 47L31.5 42.5L26 47L21 43L18 46V14Z"
          fill="#FFFFFF"
          stroke="#6366F1"
          strokeWidth="2.2"
          strokeLinejoin="round"
        />
        <path d="M24 26H39M24 32H34" stroke="#A5B4FC" strokeWidth="2.4" strokeLinecap="round" />
      </g>
      <circle cx="46" cy="43" r="8.5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
      <path d="M46 39V43.8M46 46.5V46.7" stroke="#FFFFFF" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export function GoshalaSpreadRiskSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FED7AA" opacity="0.8" />
      <circle cx="24" cy="34" r="9" fill="#FEF3C7" stroke="#D97706" strokeWidth="2" />
      <circle cx="40" cy="34" r="9" fill="#FFF1F2" stroke="#E11D48" strokeWidth="2" />
      <g className="pa-sym-wave">
        <path d="M29 22C31 19 33 19 35 22" stroke="#E11D48" strokeWidth="2.4" strokeLinecap="round" />
        <path d="M26 18C30 14 34 14 38 18" stroke="#FB7185" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function GoshalaVetSyncSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FDE68A" opacity="0.75" />
      <rect x="15" y="14" width="32" height="36" rx="6" fill="#FFF7ED" stroke="#EA580C" strokeWidth="2.2" />
      <path d="M22 26H39M22 33H35M22 40H30" stroke="#FDBA74" strokeWidth="2.4" strokeLinecap="round" />
      <circle cx="46" cy="41" r="8.5" fill="#EF4444" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
      <path d="M43 38L49 44M49 38L43 44" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
    </svg>
  )
}

/* --- 6 "How PashuArogya Helps Goshalas" Colorful Animated Symbols --- */

export function GoshalaIntakeSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="13" y="12" width="32" height="36" rx="6" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="18" y="18" width="22" height="24" rx="3" fill="#ECFDF5" />
      <path d="M23 25H35M23 30.5H34M23 36H30" stroke="#15803D" strokeWidth="2.3" strokeLinecap="round" />
      <circle cx="44" cy="41" r="8" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
      <path d="M44 37.5V44.5M40.5 41H47.5" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
    </svg>
  )
}

export function GoshalaPassportSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="11" y="16" width="26" height="30" rx="5" fill="#0D9488" stroke="#FFFFFF" strokeWidth="1.6" />
      <g className="pa-sym-float-soft">
        <rect x="23" y="14" width="26" height="30" rx="5" fill="#F0FDFA" stroke="#0F766E" strokeWidth="2" />
        <circle cx="36" cy="24" r="4" fill="#14B8A6" />
        <path d="M29 33H43M29 37.5H39" stroke="#0F766E" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function GoshalaShedSpaceSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <path d="M11 28L30 13L49 28" stroke="#D97706" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" />
      <rect x="16" y="27" width="28" height="20" rx="4" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2" />
      <circle cx="25" cy="37" r="3.5" fill="#22C55E" />
      <circle cx="35" cy="37" r="3.5" fill="#22C55E" className="pa-sym-pulse" />
    </svg>
  )
}

export function GoshalaEarlyTriageSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="15" width="34" height="28" rx="6" fill="#0284C7" stroke="#FFFFFF" strokeWidth="1.8" />
      <circle cx="29" cy="29" r="7" fill="#FFFFFF" />
      <circle cx="29" cy="29" r="3.8" fill="#38BDF8" className="pa-sym-pulse" />
      <circle cx="44" cy="42" r="7.5" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.6" />
      <path d="M41.2 42L43.2 44L47 40" stroke="#FFFFFF" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function GoshalaHerdScheduleSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="13" y="14" width="32" height="32" rx="6.5" fill="#FFFFFF" stroke="#8B5CF6" strokeWidth="2.2" />
      <path d="M13 21C13 17.7 15.7 15 19 15H39C42.3 15 45 17.7 45 21V24H13V21Z" fill="#8B5CF6" />
      <path d="M22 33.5L26.5 38L36 28.5" stroke="#16A34A" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function GoshalaDoctorVisitSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="30" cy="30" r="19" fill="#FFF1F2" stroke="#FDA4AF" strokeWidth="2" />
      <rect x="26.5" y="18" width="7" height="24" rx="2.4" fill="#10B981" className="pa-sym-pulse" />
      <rect x="18" y="26.5" width="24" height="7" rx="2.4" fill="#10B981" className="pa-sym-pulse" />
    </svg>
  )
}

/* --- 3 Preventive Healthcare Workflow Symbols --- */

export function GoshalaQuarantineSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <path
        d="M31 10L47 16V29C47 39.5 39.8 47 31 50.5C22.2 47 15 39.5 15 29V16L31 10Z"
        fill="#0EA5E9"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <path d="M31 15L42 19.2V28.8C42 36.6 37 42 31 45C25 42 20 36.6 20 28.8V19.2L31 15Z" fill="#EFF6FF" />
      <path d="M25.5 29.5L29.5 33.5L37.5 25" stroke="#0284C7" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function GoshalaHerdVaccineSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="12" y="14" width="35" height="34" rx="7" fill="#FFFFFF" stroke="#16A34A" strokeWidth="2.2" />
      <path d="M12 21C12 17.1 15.1 14 19 14H40C43.9 14 47 17.1 47 21V24H12V21Z" fill="#16A34A" />
      <path d="M22 34L27 39L38 28" stroke="#16A34A" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function GoshalaSeniorCareSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <ellipse cx="31" cy="52" rx="20" ry="4" fill="#FDE68A" opacity="0.75" />
      <g className="pa-sym-heart">
        <path
          d="M31 46C31 46 14 35.5 14 23.5C14 17.8 18.5 13.5 24 13.5C27.2 13.5 29.6 15 31 17.2C32.4 15 34.8 13.5 38 13.5C43.5 13.5 48 17.8 48 23.5C48 35.5 31 46 31 46Z"
          fill="#FB7185"
          stroke="#FFFFFF"
          strokeWidth="2"
        />
      </g>
      <path d="M25.5 29.5L29 33L37 25" stroke="#FFFFFF" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

/* --- 4 Getting Started as Goshala Symbols --- */

export function GoshalaStartDocsSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="14" y="12" width="32" height="36" rx="6" fill="#ECFDF5" stroke="#16A34A" strokeWidth="2.2" />
      <path d="M21 22H39M21 29H39M21 36H32" stroke="#15803D" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  )
}

export function GoshalaStartTrustSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <path d="M12 29L30 14L48 29" stroke="#D97706" strokeWidth="4" strokeLinecap="round" strokeLinejoin="round" />
      <rect x="17" y="28" width="26" height="20" rx="4" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2" />
      <path d="M25 38H35" stroke="#B45309" strokeWidth="2.5" strokeLinecap="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function GoshalaStartVerifySymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <path
        d="M30 10L46 16V29C46 39.5 39 46.8 30 50C21 46.8 14 39.5 14 29V16L30 10Z"
        fill="#0284C7"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <circle cx="30" cy="29" r="8.5" fill="#FFFFFF" />
      <path d="M26 29L29 32L35 26" stroke="#16A34A" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function GoshalaStartAppSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="17" y="10" width="26" height="40" rx="6" fill="#1E293B" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="20.5" y="15" width="19" height="27" rx="3" fill="#ECFDF5" />
      <path d="M30 22V32M25 27H35" stroke="#16A34A" strokeWidth="3" strokeLinecap="round" className="pa-sym-pulse" />
    </svg>
  )
}
