import React from 'react'

export type VetSymbolComponent = () => React.JSX.Element

/* --- 4 "Challenges in Rural Veterinary Care" Animated SVG Symbols --- */

export function VetChallengeLateSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FECDD3" opacity="0.75" />
      <circle cx="30" cy="33" r="17.5" fill="#FFF1F2" stroke="#E11D48" strokeWidth="2.4" />
      <path d="M30 22V33L38 36" stroke="#9F1239" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
      <g className="pa-sym-heart">
        <circle cx="47" cy="19" r="9" fill="#EF4444" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M47 14.5V19.5M47 22.8V23" stroke="#FFFFFF" strokeWidth="2.6" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function VetChallengeHistorySymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#DDD6FE" opacity="0.75" />
      <g className="pa-sym-float-soft">
        <path
          d="M17 15C17 13.3 18.3 12 20 12H38L46 20V46L41 42.5L36 47L31 42.5L26 47L21 43L17 46V15Z"
          fill="#FFFFFF"
          stroke="#6366F1"
          strokeWidth="2.2"
          strokeLinejoin="round"
        />
        <path d="M37 12V20H46" fill="#E0E7FF" />
        <path d="M23 26H39M23 32H33" stroke="#A5B4FC" strokeWidth="2.4" strokeLinecap="round" />
      </g>
      <g className="pa-sym-pulse">
        <circle cx="45" cy="43" r="8.5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M45 39.2V43.8M45 46.5V46.7" stroke="#FFFFFF" strokeWidth="2.4" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function VetChallengeTravelSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FDE68A" opacity="0.8" />
      <path
        d="M14 46C22 36 40 39 48 24"
        stroke="#F59E0B"
        strokeWidth="2.8"
        strokeDasharray="4 4"
        strokeLinecap="round"
        className="pa-sym-wave"
      />
      <g className="pa-sym-pulse">
        <path
          d="M47 11C42.5 11 39 14.5 39 19C39 24.8 47 32 47 32C47 32 55 24.8 55 19C55 14.5 51.5 11 47 11Z"
          fill="#EA580C"
          stroke="#FFFFFF"
          strokeWidth="1.8"
        />
        <circle cx="47" cy="19" r="3" fill="#FFFFFF" />
      </g>
      <rect x="11" y="38" width="14" height="11" rx="3" fill="#FEF3C7" stroke="#D97706" strokeWidth="1.8" />
    </svg>
  )
}

export function VetChallengeFollowupSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FED7AA" opacity="0.75" />
      <rect x="15" y="14" width="32" height="36" rx="6" fill="#FFF7ED" stroke="#EA580C" strokeWidth="2.2" />
      <rect x="24" y="10" width="14" height="6" rx="3" fill="#FB923C" />
      <path d="M22 26H39M22 33H35M22 40H31" stroke="#FDBA74" strokeWidth="2.5" strokeLinecap="round" />
      <g className="pa-sym-pulse">
        <circle cx="46" cy="41" r="8.5" fill="#EF4444" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M43 38L49 44M49 38L43 44" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

/* --- 6 "How PashuArogya Supports Veterinarians" Symbols --- */

export function VetTriageBriefSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="13" width="32" height="36" rx="6" fill="#10B981" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="17" y="19" width="22" height="24" rx="3" fill="#FFFFFF" />
      <path d="M21 25H34M21 30.5H35M21 36H29" stroke="#059669" strokeWidth="2.3" strokeLinecap="round" />
      <circle cx="44" cy="21" r="7.5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-pulse" />
      <path d="M44 17.8V21.5M44 23.8V24" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
    </svg>
  )
}

export function VetPhotoViewSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="11" y="16" width="34" height="27" rx="6" fill="#0284C7" stroke="#FFFFFF" strokeWidth="1.8" />
      <circle cx="28" cy="29.5" r="7" fill="#FFFFFF" />
      <circle cx="28" cy="29.5" r="3.8" fill="#38BDF8" className="pa-sym-pulse" />
      <circle cx="44" cy="41" r="7.5" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-sparkle" />
      <path d="M41.2 41L43.2 43L47 39" stroke="#FFFFFF" strokeWidth="2.1" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function VetPassportSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="13" y="12" width="32" height="37" rx="6" fill="#0D9488" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="18" y="18" width="22" height="25" rx="3" fill="#F0FDFA" />
      <circle cx="29" cy="26" r="4.5" fill="#14B8A6" />
      <path d="M22.5 35H35.5M22.5 39.5H31" stroke="#0F766E" strokeWidth="2.2" strokeLinecap="round" />
      <circle cx="44" cy="42" r="7.5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-float-soft" />
      <path d="M41.5 42L43.3 44L47 40" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function VetRxControlSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="14" y="12" width="32" height="36" rx="6" fill="#8B5CF6" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="19" y="18" width="22" height="24" rx="3" fill="#FFFFFF" />
      <path d="M25 26V34M21 30H29" stroke="#7C3AED" strokeWidth="2.6" strokeLinecap="round" />
      <path d="M33 27H38M33 32H38" stroke="#A78BFA" strokeWidth="2.2" strokeLinecap="round" />
      <g className="pa-sym-float-soft">
        <circle cx="45" cy="41" r="8" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.6" />
        <path d="M42 41L44 43L48.5 38.5" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function VetRecoverySymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="14" width="36" height="32" rx="8" fill="#ECFEFF" stroke="#06B6D4" strokeWidth="2.2" />
      <path
        d="M17 31H23L26 24L30 37L34 27L37 31H43"
        stroke="#0891B2"
        strokeWidth="2.4"
        strokeLinecap="round"
        strokeLinejoin="round"
        className="pa-sym-wave"
      />
      <g className="pa-sym-heart">
        <path
          d="M44 44C44 44 37.5 39.8 37.5 35.8C37.5 33.6 39.2 32 41.3 32C42.6 32 43.4 32.6 44 33.5C44.6 32.6 45.4 32 46.7 32C48.8 32 50.5 33.6 50.5 35.8C50.5 39.8 44 44 44 44Z"
          fill="#EF4444"
          stroke="#FFFFFF"
          strokeWidth="1.4"
        />
      </g>
    </svg>
  )
}

export function VetClusterVerifySymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="30" cy="30" r="19" fill="#FFF1F2" stroke="#FDA4AF" strokeWidth="1.8" />
      <circle cx="30" cy="30" r="12" stroke="#FB7185" strokeWidth="1.8" strokeDasharray="3 3" className="pa-sym-wave" />
      <path
        d="M30 15C24.5 15 20 19.5 20 25C20 32.2 30 43 30 43C30 43 40 32.2 40 25C40 19.5 35.5 15 30 15Z"
        fill="#16A34A"
        stroke="#FFFFFF"
        strokeWidth="1.6"
      />
      <path d="M26.5 25L29 27.5L34 22.5" stroke="#FFFFFF" strokeWidth="2.3" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

/* --- 3 Preventive Care & Follow-Up Workflow Symbols --- */

export function VetScheduleSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="12" y="14" width="35" height="34" rx="7" fill="#FFFFFF" stroke="#16A34A" strokeWidth="2.2" />
      <path d="M12 21C12 17.1 15.1 14 19 14H40C43.9 14 47 17.1 47 21V24H12V21Z" fill="#16A34A" />
      <path d="M22 34L27 39L38 28" stroke="#16A34A" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
      <circle cx="47" cy="40" r="8" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-float-soft" />
      <path d="M47 36.2V40.4L49.5 42" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" />
    </svg>
  )
}

export function VetRecoveryCheckSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="14" y="12" width="32" height="37" rx="7" fill="#EFF6FF" stroke="#0284C7" strokeWidth="2.2" />
      <circle cx="30" cy="27" r="7" fill="#FFFFFF" stroke="#38BDF8" strokeWidth="2" />
      <path d="M26.5 27L29 29.5L34 24.5" stroke="#16A34A" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
      <path d="M22 39H38" stroke="#0369A1" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export function VetVerifiedGuidanceSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <path
        d="M31 10L47 16V29C47 39.5 39.8 47 31 50.5C22.2 47 15 39.5 15 29V16L31 10Z"
        fill="#16A34A"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <path d="M31 15L42 19.2V28.8C42 36.6 37 42 31 45C25 42 20 36.6 20 28.8V19.2L31 15Z" fill="#ECFDF5" />
      <path d="M25.5 29.5L29.5 33.5L37.5 25" stroke="#15803D" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
    </svg>
  )
}

/* --- 4 Getting Started as Veterinarian Onboarding Symbols --- */

export function VetGuideRulesSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="14" y="12" width="32" height="36" rx="6" fill="#ECFDF5" stroke="#16A34A" strokeWidth="2.2" />
      <path d="M21 22H39M21 29H39M21 36H32" stroke="#15803D" strokeWidth="2.5" strokeLinecap="round" />
      <circle cx="43" cy="41" r="7.5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-pulse" />
      <path d="M40 41L42 43.2L46.5 38.8" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function VetUploadCredsSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="11" y="16" width="38" height="28" rx="6" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2.2" />
      <circle cx="23" cy="29" r="5" fill="#FBBF24" />
      <path d="M32 25H42M32 30.5H42M32 36H38" stroke="#B45309" strokeWidth="2.4" strokeLinecap="round" />
      <circle cx="44" cy="41" r="7.5" fill="#0284C7" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-float-soft" />
      <path d="M44 44V38M41.2 40.5L44 37.8L46.8 40.5" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function VetVerifyBadgeSymbol() {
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

export function VetPracticeAppSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="17" y="10" width="26" height="40" rx="6" fill="#1E293B" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="20.5" y="15" width="19" height="27" rx="3" fill="#ECFDF5" />
      <g className="pa-sym-pulse">
        <path d="M30 22V32M25 27H35" stroke="#16A34A" strokeWidth="3" strokeLinecap="round" />
      </g>
      <circle cx="43" cy="18" r="5.5" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-sparkle" />
    </svg>
  )
}
