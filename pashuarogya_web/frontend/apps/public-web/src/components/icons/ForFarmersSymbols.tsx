import React from 'react'

export type FarmerSymbolComponent = () => React.JSX.Element

/* --- 4 "Challenges Rural Farmers Face" Colorful Animated SVG Symbols --- */

export function ChallengeDistanceSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FECDD3" opacity="0.75" />
      {/* Winding distance path */}
      <path
        d="M15 47C21 38 42 40 48 25"
        stroke="#FB7185"
        strokeWidth="2.8"
        strokeDasharray="4 4"
        strokeLinecap="round"
        className="pa-sym-wave"
      />
      {/* Village hut on bottom left */}
      <path d="M10 43L17 36L24 43" stroke="#D97706" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
      <rect x="12.5" y="42.5" width="9" height="7" rx="1.2" fill="#FEF3C7" stroke="#D97706" strokeWidth="1.5" />
      {/* Distant vet clinic pin on top right */}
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

export function ChallengeLateSignSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FDE68A" opacity="0.8" />
      {/* Clock / delayed care ring */}
      <circle cx="30" cy="33" r="17.5" fill="#FFFBEB" stroke="#F59E0B" strokeWidth="2.4" />
      <path d="M30 22V33L38 36" stroke="#B45309" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
      {/* Rising fever/warning pill badge */}
      <g className="pa-sym-heart">
        <circle cx="47" cy="20" r="9" fill="#EF4444" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M47 15.5V20.5M47 23.8V24" stroke="#FFFFFF" strokeWidth="2.6" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function ChallengeLostCardSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#DDD6FE" opacity="0.75" />
      {/* Torn / crumpled paper record */}
      <g className="pa-sym-float-soft">
        <path
          d="M17 15C17 13.3 18.3 12 20 12H38L46 20V46L41 42.5L36 47L31 42.5L26 47L21 43L17 46V15Z"
          fill="#FFFFFF"
          stroke="#6366F1"
          strokeWidth="2.2"
          strokeLinejoin="round"
        />
        <path d="M37 12V20H46" fill="#E0E7FF" />
        <path d="M23 26H39M23 32H34" stroke="#A5B4FC" strokeWidth="2.4" strokeLinecap="round" />
      </g>
      {/* Missing cross indicator */}
      <g className="pa-sym-pulse">
        <circle cx="45" cy="43" r="8.5" fill="#F97316" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M42.2 40.2L47.8 45.8M47.8 40.2L42.2 45.8" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function ChallengeNoStockSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FED7AA" opacity="0.75" />
      {/* Medical store box outline */}
      <rect x="14" y="23" width="32" height="26" rx="5.5" fill="#FFF7ED" stroke="#EA580C" strokeWidth="2.2" />
      <path d="M11 24L16 15H44L49 24H11Z" fill="#FB923C" />
      {/* Empty medicine outline */}
      <rect x="23" y="30" width="14" height="14" rx="3" fill="#FFFFFF" stroke="#FDBA74" strokeWidth="1.8" strokeDasharray="3 2" />
      {/* Out-of-stock red indicator */}
      <g className="pa-sym-pulse">
        <circle cx="46" cy="42" r="9" fill="#DC2626" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M42.5 38.5L49.5 45.5M49.5 38.5L42.5 45.5" stroke="#FFFFFF" strokeWidth="2.3" strokeLinecap="round" />
      </g>
    </svg>
  )
}

/* --- 6 "How PashuArogya Helps Farmers" Colorful Animated Symbols --- */

export function HelpPassportSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="12" y="12" width="34" height="40" rx="7" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="17" y="18" width="24" height="28" rx="4" fill="#ECFDF5" />
      <circle cx="29" cy="27" r="5" fill="#F59E0B" />
      <path d="M22 37H36M22 41.5H31" stroke="#15803D" strokeWidth="2.4" strokeLinecap="round" />
      <g className="pa-sym-pulse">
        <circle cx="44" cy="43" r="8" fill="#0EA5E9" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M41 43L43 45.2L47.5 40.8" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function HelpPhotoVoiceSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="10" y="19" width="28" height="23" rx="6" fill="#0284C7" stroke="#FFFFFF" strokeWidth="1.6" />
      <circle cx="24" cy="30.5" r="5.5" fill="#FFFFFF" />
      <circle cx="24" cy="30.5" r="2.8" fill="#38BDF8" />
      <g className="pa-sym-float-soft">
        <rect x="34" y="23" width="18" height="25" rx="9" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M43 30V37M39.5 34C39.5 37.5 46.5 37.5 46.5 34" stroke="#FFFFFF" strokeWidth="2.1" strokeLinecap="round" />
      </g>
      <g className="pa-sym-wave">
        <path d="M47 16C50.5 18 52 21 51.5 24" stroke="#16A34A" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function HelpRiskGuideSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <path d="M12 40C12 28.4 20.5 19 31 19C41.5 19 50 28.4 50 40" stroke="#E2E8F0" strokeWidth="7" strokeLinecap="round" />
      <path d="M12 40C12 32.5 15.2 26 21 22.2" stroke="#22C55E" strokeWidth="7" strokeLinecap="round" />
      <path d="M24 20.5C28.5 18.6 33.5 18.6 38 20.5" stroke="#F59E0B" strokeWidth="7" strokeLinecap="round" />
      <path d="M41 22.2C46.8 26 50 32.5 50 40" stroke="#EF4444" strokeWidth="7" strokeLinecap="round" />
      <g className="pa-sym-pulse">
        <path d="M31 41L23 27" stroke="#113A24" strokeWidth="3.2" strokeLinecap="round" />
        <circle cx="31" cy="41" r="4.5" fill="#16A34A" />
      </g>
    </svg>
  )
}

export function HelpVetConnectSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <circle cx="31" cy="31" r="20" fill="#EFF6FF" stroke="#3B82F6" strokeWidth="2.2" />
      <path d="M21 22C18 29 19 39 27 41.5C32 43 36 42 40 38" stroke="#0F766E" strokeWidth="2.6" strokeLinecap="round" />
      <circle cx="21" cy="21" r="2.8" fill="#0EA5E9" />
      <g className="pa-sym-pulse">
        <rect x="27.5" y="19" width="7" height="17" rx="2.4" fill="#10B981" />
        <rect x="22.5" y="24" width="17" height="7" rx="2.4" fill="#10B981" />
      </g>
      <circle cx="42" cy="38" r="4.5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.4" />
    </svg>
  )
}

export function HelpStoreStockSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <rect x="14" y="22" width="32" height="27" rx="6" fill="#15803D" stroke="#FFFFFF" strokeWidth="1.6" />
      <path d="M11 23L16 14H44L49 23H11Z" fill="#22C55E" />
      <rect x="22" y="29" width="16" height="14" rx="3" fill="#FFFFFF" />
      <path d="M30 32.5V39.5M26.5 36H33.5" stroke="#16A34A" strokeWidth="2.6" strokeLinecap="round" />
      <g className="pa-sym-float-soft">
        <circle cx="46" cy="43" r="8.5" fill="#F43F5E" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M43 43L45 45.2L49.5 40.8" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function HelpVaccineAlertSymbol() {
  return (
    <svg width="62" height="62" viewBox="0 0 62 62" fill="none" aria-hidden="true">
      <g className="pa-sym-heart">
        <path
          d="M31 14C23.5 14 19 19.5 19 27.2V34.5L15 39H47L43 34.5V27.2C43 19.5 38.5 14 31 14Z"
          fill="#F59E0B"
          stroke="#FFFFFF"
          strokeWidth="1.8"
        />
        <circle cx="31" cy="42.5" r="3.5" fill="#D97706" />
      </g>
      <circle cx="43" cy="20" r="8" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
      <path d="M40 20L42 22.2L46.5 17.8" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

/* --- 4 Getting Started Visual Symbols --- */

export function StartDownloadSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="17" y="10" width="26" height="40" rx="6" fill="#1E293B" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="20.5" y="15" width="19" height="27" rx="3" fill="#ECFDF5" />
      <g className="pa-sym-float-soft">
        <path d="M30 21V31M25.5 27.5L30 32L34.5 27.5" stroke="#16A34A" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
      </g>
      <path d="M24 36H36" stroke="#15803D" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export function StartAnimalCardSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="14" width="36" height="32" rx="6.5" fill="#FEF3C7" stroke="#F59E0B" strokeWidth="2.2" />
      <circle cx="24" cy="29" r="6" fill="#FFFFFF" stroke="#B45309" strokeWidth="1.6" />
      <ellipse cx="18.2" cy="27.2" rx="2.2" ry="1.3" fill="#B45309" />
      <ellipse cx="29.8" cy="27.2" rx="2.2" ry="1.3" fill="#B45309" />
      <ellipse cx="24" cy="31.5" rx="3.2" ry="2" fill="#FDBA74" />
      <path d="M34 25H42M34 30.5H43M34 36H40" stroke="#B45309" strokeWidth="2.4" strokeLinecap="round" className="pa-sym-pulse" />
    </svg>
  )
}

export function StartCaptureSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="17" width="36" height="27" rx="7" fill="#0284C7" stroke="#FFFFFF" strokeWidth="1.8" />
      <circle cx="30" cy="30.5" r="7.5" fill="#FFFFFF" />
      <circle cx="30" cy="30.5" r="4.2" fill="#38BDF8" className="pa-sym-pulse" />
      <circle cx="43" cy="18" r="6" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-sparkle" />
    </svg>
  )
}

export function StartProtectSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <path
        d="M30 10L46 16V29C46 39.5 39 46.8 30 50C21 46.8 14 39.5 14 29V16L30 10Z"
        fill="#16A34A"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <path d="M30 15L41 19.2V28.8C41 36.6 36.2 42 30 44.8C23.8 42 19 36.6 19 28.8V19.2L30 15Z" fill="#ECFDF5" />
      <g className="pa-sym-pulse">
        <path d="M24.5 29.5L28.5 33.5L36.5 25" stroke="#15803D" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

/* --- 3 "Preventive Animal Care Workflow" Animated Workflow Symbols --- */

export function PrevVaccineCalSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="55" rx="22" ry="4" fill="#BBF7D0" opacity="0.85" />
      {/* Vaccine calendar card */}
      <rect x="13" y="14" width="34" height="34" rx="7" fill="#FFFFFF" stroke="#16A34A" strokeWidth="2.2" />
      <path d="M13 21C13 17.1 16.1 14 20 14H40C43.9 14 47 17.1 47 21V24H13V21Z" fill="#16A34A" />
      <rect x="20" y="10.5" width="4" height="7" rx="2" fill="#15803D" />
      <rect x="36" y="10.5" width="4" height="7" rx="2" fill="#15803D" />
      {/* Checkmark date inside calendar */}
      <g className="pa-sym-pulse">
        <path d="M22.5 34.5L27.5 39.5L38 29" stroke="#16A34A" strokeWidth="3.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
      {/* Reminder bell / syringe badge */}
      <g className="pa-sym-heart">
        <circle cx="48" cy="41" r="9" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M48 36.2C46.2 36.2 44.8 37.6 44.8 39.6V41.5L43.8 42.8H52.2L51.2 41.5V39.6C51.2 37.6 49.8 36.2 48 36.2Z" fill="#FFFFFF" />
      </g>
    </svg>
  )
}

export function PrevNutritionDewormSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="55" rx="22" ry="4" fill="#FDE68A" opacity="0.8" />
      {/* Clean mineral/nutrition bowl */}
      <path d="M14 34H50C49 43.5 41.5 49 32 49C22.5 49 15 43.5 14 34Z" fill="#D97706" stroke="#FFFFFF" strokeWidth="1.8" />
      {/* Fresh green fodder leaves */}
      <g className="pa-sym-float-soft">
        <path d="M23 33C23 23 31 19 35 28C30.5 32.5 26 33 23 33Z" fill="#22C55E" stroke="#15803D" strokeWidth="1.6" />
        <path d="M41 33C41 24 34 21 31 28C35 32 38.5 33 41 33Z" fill="#4ADE80" stroke="#16A34A" strokeWidth="1.6" />
      </g>
      {/* Vitamin gold sparkle */}
      <g className="pa-sym-pulse">
        <circle cx="47" cy="20" r="7.5" fill="#FBBF24" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M47 16.5V23.5M43.5 20H50.5" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function PrevVillageAlertSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="55" rx="22" ry="4" fill="#BFDBFE" opacity="0.8" />
      {/* Verified location shield pin */}
      <path
        d="M28 12C20.8 12 15 17.8 15 25C15 34.8 28 49 28 49C28 49 41 34.8 41 25C41 17.8 35.2 12 28 12Z"
        fill="#0284C7"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <circle cx="28" cy="24.5" r="6.5" fill="#FFFFFF" />
      <path d="M25 24.6L27.2 26.8L31.5 22.3" stroke="#16A34A" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" />
      {/* Animated expanding village radar waves */}
      <g className="pa-sym-wave">
        <path d="M45 14C50 17.5 52.8 22.5 52.2 28.5" stroke="#0EA5E9" strokeWidth="2.2" strokeLinecap="round" />
        <path d="M41.5 17.5C45 19.8 47 23.2 46.8 27.2" stroke="#38BDF8" strokeWidth="2" strokeLinecap="round" />
      </g>
      {/* Vet check badge */}
      <g className="pa-sym-heart">
        <circle cx="47" cy="40" r="9.5" fill="#10B981" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M43.5 40L46 42.5L51 37.5" stroke="#FFFFFF" strokeWidth="2.3" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}
