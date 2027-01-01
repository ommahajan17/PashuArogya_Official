import React from 'react'

export type CommunitySymbolComponent = () => React.JSX.Element

/* --- 4 "Why Community Animal Health Matters" Colorful Animated SVG Symbols --- */

export function CommSharedPastureSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FECDD3" opacity="0.75" />
      {/* Pond / grazing pasture waves */}
      <path
        d="M12 41C18 37 25 37 32 41C39 45 46 45 52 41"
        stroke="#0EA5E9"
        strokeWidth="2.8"
        strokeLinecap="round"
        className="pa-sym-wave"
      />
      <path
        d="M15 47C21 44 27 44 32 47C37 50 43 50 49 47"
        stroke="#38BDF8"
        strokeWidth="2.2"
        strokeLinecap="round"
      />
      {/* Two connected herd silhouettes / pasture tags */}
      <g className="pa-sym-float-soft">
        <rect x="13" y="17" width="16" height="14" rx="5" fill="#FFFBEB" stroke="#D97706" strokeWidth="2.2" />
        <circle cx="21" cy="24" r="3.2" fill="#F59E0B" />
        <rect x="35" y="17" width="16" height="14" rx="5" fill="#FFF1F2" stroke="#E11D48" strokeWidth="2.2" />
        <circle cx="43" cy="24" r="3.2" fill="#FB7185" />
      </g>
      {/* Risk bridge between herds */}
      <path d="M29 24H35" stroke="#E11D48" strokeWidth="2.4" strokeDasharray="2 2" />
    </svg>
  )
}

export function CommDairyRiskSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FDE68A" opacity="0.8" />
      {/* Milk can */}
      <path
        d="M21 20H37L39 27V46C39 48.2 37.2 50 35 50H23C20.8 50 19 48.2 19 46V27L21 20Z"
        fill="#FFFFFF"
        stroke="#D97706"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      <rect x="22" y="14" width="14" height="5" rx="2" fill="#FEF3C7" stroke="#D97706" strokeWidth="2" />
      <path d="M24 34H34M24 40H31" stroke="#F59E0B" strokeWidth="2.2" strokeLinecap="round" />
      {/* Yield drop alert badge */}
      <g className="pa-sym-heart">
        <circle cx="47" cy="23" r="9.5" fill="#E11D48" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M47 18.5V27.5M43.8 24.5L47 27.5L50.2 24.5" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function CommZoonoticSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#DDD6FE" opacity="0.75" />
      {/* Left circle (animal) & right circle (family/caretaker) overlapping via alert */}
      <circle cx="22" cy="30" r="11" fill="#FCE7F3" stroke="#DB2777" strokeWidth="2.2" />
      <circle cx="42" cy="30" r="11" fill="#E0E7FF" stroke="#4F46E5" strokeWidth="2.2" />
      {/* Protective barrier line in center */}
      <g className="pa-sym-pulse">
        <path
          d="M32 15L40 19V28C40 35 36.5 40 32 43C27.5 40 24 35 24 28V19L32 15Z"
          fill="#FFFFFF"
          stroke="#E11D48"
          strokeWidth="2.2"
          strokeLinejoin="round"
        />
        <path d="M32 23V30M32 33.8V34" stroke="#E11D48" strokeWidth="2.6" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function CommDelayedAlertSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#FED7AA" opacity="0.8" />
      {/* Bell body */}
      <g className="pa-sym-float-soft">
        <path
          d="M21 37C21 26.5 25.5 20 32 20C38.5 20 43 26.5 43 37L46 42H18L21 37Z"
          fill="#FFFBEB"
          stroke="#EA580C"
          strokeWidth="2.4"
          strokeLinejoin="round"
        />
        <circle cx="32" cy="45.5" r="2.8" fill="#EA580C" />
        <circle cx="32" cy="17.5" r="2.2" fill="#EA580C" />
      </g>
      {/* Radar wave arcs */}
      <path d="M13 24C10 28 10 35 13 39" stroke="#F97316" strokeWidth="2.2" strokeLinecap="round" className="pa-sym-pulse" />
      <path d="M51 24C54 28 54 35 51 39" stroke="#F97316" strokeWidth="2.2" strokeLinecap="round" className="pa-sym-pulse" />
    </svg>
  )
}

/* --- 6 "Preventive Care Awareness" Colorful Animated SVG Symbols --- */

export function PrevHerdVaccineSymbol() {
  return (
    <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
      <ellipse cx="28" cy="49" rx="19" ry="3.5" fill="#BBF7D0" opacity="0.7" />
      <path
        d="M28 9L43 15V27C43 36.2 36.5 43.2 28 46.5C19.5 43.2 13 36.2 13 27V15L28 9Z"
        fill="#ECFDF5"
        stroke="#16A34A"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      {/* Syringe angled cleanly inside shield */}
      <g className="pa-sym-float-soft">
        <path d="M31.5 19.5L36.5 24.5M23 28L33 18L38 23L28 33L23 28Z" fill="#FFFFFF" stroke="#15803D" strokeWidth="2" strokeLinejoin="round" />
        <path d="M23 28L19.5 31.5M35.5 20.5L38.5 17.5" stroke="#15803D" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function PrevParasiteControlSymbol() {
  return (
    <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
      <ellipse cx="28" cy="49" rx="19" ry="3.5" fill="#BAE6FD" opacity="0.75" />
      {/* Raindrop / seasonal immunity droplet */}
      <path
        d="M28 11C28 11 16 24.5 16 33C16 39.6 21.4 45 28 45C34.6 45 40 39.6 40 33C40 24.5 28 11 28 11Z"
        fill="#E0F2FE"
        stroke="#0284C7"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      {/* Clean inner botanical leaf */}
      <g className="pa-sym-pulse">
        <path d="M22 36C22 29.5 27.5 25 34 25C34 31.5 29 36.5 22 36Z" fill="#34D399" stroke="#047857" strokeWidth="1.8" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function PrevShedBiosecuritySymbol() {
  return (
    <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
      <ellipse cx="28" cy="49" rx="19" ry="3.5" fill="#A7F3D0" opacity="0.75" />
      {/* Clean roof shed */}
      <path
        d="M11 25L28 12L45 25V44H11V25Z"
        fill="#FFFFFF"
        stroke="#059669"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      <path d="M9 26L28 11L47 26" stroke="#047857" strokeWidth="2.8" strokeLinecap="round" strokeLinejoin="round" />
      {/* Sparkle cleanliness badge */}
      <g className="pa-sym-pulse">
        <circle cx="28" cy="33" r="6.5" fill="#DCFCE7" stroke="#16A34A" strokeWidth="2" />
        <path d="M25 33L27.2 35.2L31.5 30.8" stroke="#15803D" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function PrevHerdNutritionSymbol() {
  return (
    <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
      <ellipse cx="28" cy="49" rx="19" ry="3.5" fill="#FDE68A" opacity="0.75" />
      {/* Fodder trough */}
      <path
        d="M12 28H44L40 43H16L12 28Z"
        fill="#FEF3C7"
        stroke="#D97706"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      {/* Green crop sprouts */}
      <g className="pa-sym-float-soft">
        <path d="M22 27C22 20 26.5 16 32 16C32 21.5 27.5 26 22 27Z" fill="#4ADE80" stroke="#15803D" strokeWidth="1.8" />
        <path d="M35 27C35 22 39 19 42.5 19C42.5 23 39.5 26 35 27Z" fill="#86EFAC" stroke="#16A34A" strokeWidth="1.8" />
      </g>
    </svg>
  )
}

export function PrevSafeMilkSymbol() {
  return (
    <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
      <ellipse cx="28" cy="49" rx="19" ry="3.5" fill="#C7D2FE" opacity="0.75" />
      {/* Clean milk drop + bottle */}
      <rect x="17" y="18" width="22" height="26" rx="6" fill="#FFFFFF" stroke="#4F46E5" strokeWidth="2.4" />
      <rect x="21" y="12" width="14" height="6" rx="2" fill="#E0E7FF" stroke="#4F46E5" strokeWidth="2" />
      <g className="pa-sym-heart">
        <circle cx="28" cy="31" r="6.5" fill="#DCFCE7" stroke="#16A34A" strokeWidth="1.8" />
        <path d="M25.2 31L27.2 33L31 29.2" stroke="#15803D" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function PrevDigitalRecordsSymbol() {
  return (
    <svg width="56" height="56" viewBox="0 0 56 56" fill="none" aria-hidden="true">
      <ellipse cx="28" cy="49" rx="19" ry="3.5" fill="#99F6E4" opacity="0.75" />
      {/* Passport card */}
      <rect x="12" y="14" width="32" height="28" rx="6" fill="#FFFFFF" stroke="#0D9488" strokeWidth="2.4" />
      <rect x="17" y="20" width="9" height="9" rx="2.5" fill="#CCFBF1" stroke="#0F766E" strokeWidth="1.8" />
      <path d="M30 22H39M30 27H37M17 35H39" stroke="#5EEAD4" strokeWidth="2.4" strokeLinecap="round" />
      <g className="pa-sym-pulse">
        <circle cx="42" cy="38" r="7" fill="#16A34A" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M39.5 38L41.2 39.8L44.8 36.2" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

/* --- 3 "Veterinary & Goshala Collaboration" Colorful Animated SVG Symbols --- */

export function CollabVetGateSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#BFDBFE" opacity="0.75" />
      <path
        d="M32 10L48 17V30C48 40.5 41 48 32 52C23 48 16 40.5 16 30V17L32 10Z"
        fill="#EFF6FF"
        stroke="#2563EB"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      <g className="pa-sym-pulse">
        <path d="M32 21V35M25 28H39" stroke="#1D4ED8" strokeWidth="3.2" strokeLinecap="round" />
      </g>
      <circle cx="47" cy="45" r="7.5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="2" />
      <path d="M44.5 45L46.3 46.8L50 43.2" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function CollabGoshalaQuarantineSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#A7F3D0" opacity="0.8" />
      {/* Main herd shelter */}
      <rect x="12" y="25" width="22" height="23" rx="5" fill="#ECFDF5" stroke="#059669" strokeWidth="2.4" />
      {/* Safe isolation enclosure */}
      <g className="pa-sym-float-soft">
        <rect x="38" y="29" width="16" height="19" rx="5" fill="#FFFBEB" stroke="#D97706" strokeWidth="2.4" strokeDasharray="3 2" />
        <circle cx="46" cy="38.5" r="3.8" fill="#F59E0B" />
      </g>
      <path d="M23 19L33 13L43 19" stroke="#047857" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function CollabRapidEscalationSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="22" ry="4" fill="#C7D2FE" opacity="0.75" />
      {/* Connected camp tent + radar pulse */}
      <path d="M13 46L32 18L51 46H13Z" fill="#EEF2FF" stroke="#4F46E5" strokeWidth="2.4" strokeLinejoin="round" />
      <path d="M27 46V35C27 32.5 29.2 31 32 31C34.8 31 37 32.5 37 35V46" fill="#FFFFFF" stroke="#4338CA" strokeWidth="2" />
      <g className="pa-sym-pulse">
        <circle cx="32" cy="14" r="5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.8" />
      </g>
    </svg>
  )
}

/* --- 4 "Confirmed Roadmap — How to Participate" Colorful Animated SVG Symbols --- */

export function RoadmapLearnSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#BBF7D0" opacity="0.75" />
      <g className="pa-sym-float-soft">
        <path
          d="M14 20C14 17.8 15.8 16 18 16H30V45H18C15.8 45 14 43.2 14 41V20Z"
          fill="#FFFFFF"
          stroke="#16A34A"
          strokeWidth="2.4"
          strokeLinejoin="round"
        />
        <path
          d="M50 20C50 17.8 48.2 16 46 16H34V45H46C48.2 45 50 43.2 50 41V20Z"
          fill="#F0FDF4"
          stroke="#16A34A"
          strokeWidth="2.4"
          strokeLinejoin="round"
        />
        <path d="M19 25H26M19 31H25M38 25H45M38 31H44" stroke="#4ADE80" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function RoadmapPassportSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#99F6E4" opacity="0.75" />
      <rect x="16" y="16" width="32" height="30" rx="7" fill="#FFFFFF" stroke="#0D9488" strokeWidth="2.4" />
      <rect x="21" y="22" width="9" height="9" rx="2.5" fill="#CCFBF1" stroke="#0F766E" strokeWidth="1.8" />
      <path d="M34 24H43M34 29H41M21 37H42" stroke="#5EEAD4" strokeWidth="2.4" strokeLinecap="round" />
      <g className="pa-sym-pulse">
        <circle cx="47" cy="41" r="7.5" fill="#16A34A" stroke="#FFFFFF" strokeWidth="2" />
        <path d="M44 41L46 43L50 39" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function RoadmapReportSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#FDE68A" opacity="0.75" />
      <rect x="20" y="12" width="24" height="38" rx="6" fill="#FFFFFF" stroke="#D97706" strokeWidth="2.4" />
      <rect x="24" y="18" width="16" height="16" rx="3" fill="#FEF3C7" stroke="#F59E0B" strokeWidth="1.8" />
      <circle cx="32" cy="26" r="3.5" fill="#EA580C" className="pa-sym-pulse" />
      <path d="M26 40H38" stroke="#F59E0B" strokeWidth="2.4" strokeLinecap="round" />
    </svg>
  )
}

export function RoadmapCampSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <ellipse cx="32" cy="54" rx="21" ry="4" fill="#C7D2FE" opacity="0.75" />
      <path
        d="M32 11L49 18V31C49 41.5 41.5 48.5 32 52C22.5 48.5 15 41.5 15 31V18L32 11Z"
        fill="#EEF2FF"
        stroke="#4F46E5"
        strokeWidth="2.4"
        strokeLinejoin="round"
      />
      <g className="pa-sym-heart">
        <path d="M25.5 31.5L29.8 35.8L38.8 26.8" stroke="#16A34A" strokeWidth="3.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}
