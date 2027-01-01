import React from 'react'

export type PharmacySymbolComponent = () => React.JSX.Element

/* --- 4 "Challenges in Animal Healthcare Access" Animated SVG Symbols --- */

export function PharmaTravelSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FECDD3" opacity="0.75" />
      <path
        d="M14 46C22 36 40 39 48 24"
        stroke="#FB7185"
        strokeWidth="2.8"
        strokeDasharray="4 4"
        strokeLinecap="round"
        className="pa-sym-wave"
      />
      <rect x="11" y="38" width="13" height="10" rx="3" fill="#FEF3C7" stroke="#D97706" strokeWidth="1.8" />
      <g className="pa-sym-pulse">
        <path
          d="M47 11C42.5 11 39 14.5 39 19C39 24.8 47 32 47 32C47 32 55 24.8 55 19C55 14.5 51.5 11 47 11Z"
          fill="#E11D48"
          stroke="#FFFFFF"
          strokeWidth="1.8"
        />
        <path d="M47 15.8V22.2M43.8 19H50.2" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function PharmaEmptyShelfSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FED7AA" opacity="0.75" />
      <rect x="14" y="22" width="32" height="27" rx="5.5" fill="#FFF7ED" stroke="#EA580C" strokeWidth="2.2" />
      <path d="M11 23L16 14H44L49 23H11Z" fill="#FB923C" />
      <rect x="23" y="30" width="14" height="13" rx="3" fill="#FFFFFF" stroke="#FDBA74" strokeWidth="1.8" strokeDasharray="3 2" />
      <circle cx="46" cy="42" r="9" fill="#DC2626" stroke="#FFFFFF" strokeWidth="2" className="pa-sym-pulse" />
      <path d="M42.5 38.5L49.5 45.5M49.5 38.5L42.5 45.5" stroke="#FFFFFF" strokeWidth="2.3" strokeLinecap="round" />
    </svg>
  )
}

export function PharmaDelayRiskSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FDE68A" opacity="0.8" />
      <circle cx="30" cy="33" r="17.5" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2.4" />
      <path d="M30 22V33L38 36" stroke="#B45309" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
      <circle cx="47" cy="20" r="9" fill="#EF4444" stroke="#FFFFFF" strokeWidth="2" className="pa-sym-heart" />
      <path d="M47 15.5V20.5M47 23.8V24" stroke="#FFFFFF" strokeWidth="2.6" strokeLinecap="round" />
    </svg>
  )
}

export function PharmaUnsafeSubSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#DDD6FE" opacity="0.75" />
      <g className="pa-sym-float-soft">
        <rect x="20" y="20" width="22" height="28" rx="6" fill="#FFFFFF" stroke="#6366F1" strokeWidth="2.2" />
        <rect x="24" y="14" width="14" height="6" rx="2" fill="#818CF8" />
        <path d="M27 32H35M31 28V36" stroke="#A5B4FC" strokeWidth="2.4" strokeLinecap="round" />
      </g>
      <circle cx="46" cy="42" r="8.5" fill="#F97316" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
      <path d="M46 38V42.5M46 45.2V45.4" stroke="#FFFFFF" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  )
}

/* --- 6 "How PashuArogya Supports Pharmacies" Colorful Animated Symbols --- */

export function PharmaProfileSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="13" y="22" width="32" height="25" rx="5.5" fill="#15803D" stroke="#FFFFFF" strokeWidth="1.6" />
      <path d="M10 23L15 14H43L48 23H10Z" fill="#22C55E" />
      <rect x="21" y="28.5" width="16" height="13" rx="3" fill="#FFFFFF" />
      <path d="M29 31.5V38.5M25.5 35H32.5" stroke="#16A34A" strokeWidth="2.6" strokeLinecap="round" />
      <circle cx="45" cy="42" r="7.5" fill="#0EA5E9" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-pulse" />
      <path d="M42.2 42L44.2 44L48 40" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function PharmaCatalogSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="13" width="34" height="34" rx="6" fill="#EFF6FF" stroke="#0284C7" strokeWidth="2.2" />
      <rect x="18" y="20" width="12" height="5" rx="2.5" fill="#22C55E" className="pa-sym-pulse" />
      <rect x="18" y="28.5" width="12" height="5" rx="2.5" fill="#F59E0B" />
      <rect x="18" y="37" width="12" height="5" rx="2.5" fill="#EF4444" />
      <path d="M33 22.5H41M33 31H41M33 39.5H41" stroke="#0369A1" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export function PharmaDiscoverySymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="29" cy="29" r="17" fill="#FEF3C7" stroke="#F59E0B" strokeWidth="2.2" />
      <path d="M29 17C24 17 20 21 20 26C20 32.5 29 42 29 42C29 42 38 32.5 38 26C38 21 34 17 29 17Z" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.6" />
      <circle cx="29" cy="25.5" r="3.5" fill="#FFFFFF" className="pa-sym-pulse" />
    </svg>
  )
}

export function PharmaInquirySymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="11" y="15" width="36" height="26" rx="7" fill="#0D9488" stroke="#FFFFFF" strokeWidth="1.8" />
      <path d="M18 41L15 48L24 41" fill="#0D9488" />
      <path d="M19 25H39M19 31H32" stroke="#FFFFFF" strokeWidth="2.4" strokeLinecap="round" />
      <circle cx="45" cy="20" r="7" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-sparkle" />
    </svg>
  )
}

export function PharmaTimestampSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="30" cy="30" r="17.5" fill="#F5F3FF" stroke="#8B5CF6" strokeWidth="2.4" />
      <path d="M30 20V30L37 34" stroke="#6D28D9" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
      <circle cx="44" cy="42" r="7.5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.6" />
      <path d="M41.2 42L43.2 44L47 40" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function PharmaDesktopSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="10" y="14" width="40" height="27" rx="5" fill="#1E293B" stroke="#FFFFFF" strokeWidth="1.6" />
      <rect x="13" y="17" width="34" height="20" rx="2.5" fill="#ECFDF5" />
      <path d="M23 45H37M30 41V45" stroke="#475569" strokeWidth="3" strokeLinecap="round" />
      <path d="M24 27L28 31L36 23" stroke="#16A34A" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
    </svg>
  )
}

/* --- 3 Medicine & Nutrition Access Category Symbols --- */

export function PharmaRxMedsSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="13" y="12" width="32" height="36" rx="6" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="18" y="18" width="22" height="24" rx="3" fill="#FFFFFF" />
      <path d="M24 26V34M20 30H28" stroke="#16A34A" strokeWidth="2.6" strokeLinecap="round" />
      <g className="pa-sym-pill" transform="rotate(-25 46 40)">
        <rect x="36" y="34" width="20" height="10" rx="5" fill="#FBBF24" stroke="#FFFFFF" strokeWidth="1.4" />
        <path d="M36 39C36 36.24 38.24 34 41 34H46V44H41C38.24 44 36 41.76 36 39Z" fill="#F43F5E" />
      </g>
    </svg>
  )
}

export function PharmaDewormSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="20" y="14" width="22" height="6" rx="2" fill="#0F766E" />
      <rect x="16" y="20" width="30" height="30" rx="6" fill="#38BDF8" stroke="#0284C7" strokeWidth="1.8" />
      <rect x="21" y="27" width="20" height="15" rx="3" fill="#FFFFFF" />
      <path d="M31 30.5V38.5M27 34.5H35" stroke="#16A34A" strokeWidth="2.6" strokeLinecap="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function PharmaMineralSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <path d="M14 34H48C47 43 40 48 31 48C22 48 15 43 14 34Z" fill="#D97706" stroke="#FFFFFF" strokeWidth="1.8" />
      <g className="pa-sym-float-soft">
        <path d="M23 33C23 23 30 19 34 28C30 32.5 26 33 23 33Z" fill="#22C55E" stroke="#15803D" strokeWidth="1.5" />
        <path d="M39 33C39 24 33 21 30 28C33.5 32 36.8 33 39 33Z" fill="#4ADE80" stroke="#16A34A" strokeWidth="1.5" />
      </g>
    </svg>
  )
}

/* --- 4 Getting Started as Pharmacy Onboarding Symbols --- */

export function PharmaStartRulesSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="14" y="12" width="32" height="36" rx="6" fill="#ECFDF5" stroke="#16A34A" strokeWidth="2.2" />
      <path d="M21 22H39M21 29H39M21 36H32" stroke="#15803D" strokeWidth="2.5" strokeLinecap="round" />
    </svg>
  )
}

export function PharmaStartLicenseSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="11" y="16" width="38" height="28" rx="6" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2.2" />
      <circle cx="23" cy="29" r="5" fill="#FBBF24" />
      <path d="M32 25H42M32 30.5H42M32 36H38" stroke="#B45309" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export function PharmaStartVerifySymbol() {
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

export function PharmaStartPortalSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="10" y="14" width="40" height="27" rx="5" fill="#1E293B" stroke="#FFFFFF" strokeWidth="1.6" />
      <rect x="13" y="17" width="34" height="20" rx="2.5" fill="#ECFDF5" />
      <path d="M23 45H37M30 41V45" stroke="#475569" strokeWidth="3" strokeLinecap="round" />
      <circle cx="30" cy="27" r="6" fill="#22C55E" className="pa-sym-pulse" />
      <path d="M27.5 27L29.3 28.8L33 25" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}
