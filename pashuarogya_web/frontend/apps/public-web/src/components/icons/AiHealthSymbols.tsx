import React from 'react'

export type AiSymbolComponent = () => React.JSX.Element

/* --- Section 2: 3-Phase AI Health Assessment Symbols --- */

export function AiUploadSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="aiUpCam" x1="12" y1="18" x2="52" y2="50" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" />
          <stop offset="100%" stopColor="#0284C7" />
        </linearGradient>
      </defs>
      <ellipse cx="32" cy="56" rx="22" ry="4" fill="#BFDBFE" opacity="0.8" />
      <rect x="12" y="21" width="40" height="29" rx="7" fill="url(#aiUpCam)" stroke="#FFFFFF" strokeWidth="1.8" />
      <path d="M23 21L26.5 15.5H37.5L41 21" fill="#0369A1" />
      <circle cx="32" cy="35.5" r="8.5" fill="#FFFFFF" />
      <circle cx="32" cy="35.5" r="5" fill="#0EA5E9" className="pa-sym-pulse" />
      {/* Animated voice & photo badge */}
      <g className="pa-sym-wave">
        <rect x="41" y="13" width="14" height="14" rx="7" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M48 16.8V23.2M44.8 20H51.2" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function AiBrainScanSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="aiScanChip" x1="16" y1="14" x2="48" y2="48" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#A78BFA" />
          <stop offset="100%" stopColor="#6D28D9" />
        </linearGradient>
      </defs>
      <ellipse cx="32" cy="56" rx="22" ry="4" fill="#DDD6FE" opacity="0.85" />
      <rect x="17" y="15" width="30" height="30" rx="8" fill="url(#aiScanChip)" stroke="#FFFFFF" strokeWidth="2" />
      {/* Scan frame corners */}
      <path d="M12 21V13H20M44 13H52V21M12 41V49H20M44 49H52V41" stroke="#16A34A" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" />
      <g className="pa-sym-pulse">
        <rect x="24" y="22" width="16" height="16" rx="4.5" fill="#FFFFFF" />
        <path d="M27.5 30H30L31.5 26.5L33.2 33.5L34.7 28.5L36.5 30H37.5" stroke="#7C3AED" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function AiActionOutputSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="aiOutBoard" x1="14" y1="14" x2="46" y2="52" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#22C55E" />
          <stop offset="100%" stopColor="#15803D" />
        </linearGradient>
      </defs>
      <ellipse cx="32" cy="56" rx="22" ry="4" fill="#BBF7D0" opacity="0.85" />
      <rect x="15" y="14" width="30" height="38" rx="6.5" fill="url(#aiOutBoard)" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="23" y="10" width="14" height="6" rx="3" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.3" />
      <rect x="20" y="21" width="20" height="25" rx="3.5" fill="#FFFFFF" />
      <path d="M24 27.5H36M24 33H36M24 38.5H32" stroke="#16A34A" strokeWidth="2.4" strokeLinecap="round" />
      <g className="pa-sym-float-soft">
        <circle cx="46" cy="40" r="10" fill="#FEF3C7" stroke="#F59E0B" strokeWidth="2" />
        <path d="M42 40L44.8 42.8L50.5 37" stroke="#15803D" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

/* --- Section 3: 6 Key AI Health Capabilities Symbols --- */

export function CapPhotoHighlightSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="28" cy="28" r="16" fill="#D1FAE5" stroke="#10B981" strokeWidth="2.5" />
      <path d="M20 23C22 19 26 17 30 18C34 19 37 22 37 27C37 32 33 36 28 36C23 36 19 32 19 27" stroke="#059669" strokeWidth="2.2" strokeLinecap="round" />
      <circle cx="28" cy="27" r="4.5" fill="#F59E0B" className="pa-sym-pulse" />
      <path d="M39.5 39.5L49 49" stroke="#15803D" strokeWidth="4.2" strokeLinecap="round" />
    </svg>
  )
}

export function CapMultimodalSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="10" y="16" width="24" height="20" rx="5" fill="#38BDF8" stroke="#FFFFFF" strokeWidth="1.6" />
      <circle cx="22" cy="26" r="4.8" fill="#FFFFFF" />
      <g className="pa-sym-float-soft">
        <rect x="30" y="25" width="20" height="23" rx="6" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M40 31V39M36.5 35C36.5 38.5 43.5 38.5 43.5 35" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function CapRiskLevelSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <path d="M12 38C12 26.95 20.06 18 30 18C39.94 18 48 26.95 48 38" stroke="#E2E8F0" strokeWidth="7" strokeLinecap="round" />
      <path d="M12 38C12 31 15 25 20.5 21.2" stroke="#22C55E" strokeWidth="7" strokeLinecap="round" />
      <path d="M23.5 19.6C27.5 17.7 32.5 17.7 36.5 19.6" stroke="#F59E0B" strokeWidth="7" strokeLinecap="round" />
      <path d="M39.5 21.2C45 25 48 31 48 38" stroke="#EF4444" strokeWidth="7" strokeLinecap="round" />
      <g className="pa-sym-pulse">
        <path d="M30 39L39 27" stroke="#1E293B" strokeWidth="3.2" strokeLinecap="round" />
        <circle cx="30" cy="39" r="4.2" fill="#15803D" />
      </g>
    </svg>
  )
}

export function CapPassportSyncSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="13" y="13" width="32" height="36" rx="6" fill="#0D9488" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="18" y="19" width="22" height="24" rx="3" fill="#F0FDFA" />
      <circle cx="29" cy="27" r="4.5" fill="#14B8A6" />
      <path d="M23 36H35M23 40H31" stroke="#0F766E" strokeWidth="2.2" strokeLinecap="round" />
      <circle cx="44" cy="43" r="8.5" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.8" className="pa-sym-pulse" />
      <path d="M40.8 43L43 45.2L47.5 40.8" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function CapVetBriefSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="12" y="15" width="34" height="32" rx="6" fill="#8B5CF6" stroke="#FFFFFF" strokeWidth="1.8" />
      <rect x="17" y="21" width="24" height="20" rx="3" fill="#FFFFFF" />
      <path d="M21 26.5H31M21 31.5H35M21 36.5H28" stroke="#7C3AED" strokeWidth="2.2" strokeLinecap="round" />
      <g className="pa-sym-float-soft">
        <circle cx="44" cy="21" r="8" fill="#10B981" stroke="#FFFFFF" strokeWidth="1.8" />
        <path d="M44 17.5V24.5M40.5 21H47.5" stroke="#FFFFFF" strokeWidth="2.2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function CapCommunityRadarSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="30" cy="30" r="19" fill="#FFF1F2" stroke="#FDA4AF" strokeWidth="1.8" />
      <circle cx="30" cy="30" r="12" stroke="#FB7185" strokeWidth="1.8" strokeDasharray="3 3" className="pa-sym-wave" />
      <path
        d="M30 16C25 16 21 20 21 25C21 31.8 30 42 30 42C30 42 39 31.8 39 25C39 20 35 16 30 16Z"
        fill="#F43F5E"
        stroke="#FFFFFF"
        strokeWidth="1.6"
      />
      <circle cx="30" cy="24.5" r="3.5" fill="#FFFFFF" />
    </svg>
  )
}

/* --- Section 4: 4 Benefits Symbols --- */

export function BenFastActionSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="30" cy="32" r="18" fill="#ECFDF5" stroke="#16A34A" strokeWidth="2.6" />
      <rect x="25" y="9" width="10" height="4" rx="2" fill="#15803D" />
      <path d="M30 22V32L37 36" stroke="#15803D" strokeWidth="3" strokeLinecap="round" strokeLinejoin="round" className="pa-sym-pulse" />
      <circle cx="44" cy="18" r="5" fill="#F59E0B" className="pa-sym-sparkle" />
    </svg>
  )
}

export function BenCostSaveSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <circle cx="30" cy="30" r="18" fill="#FEF3C7" stroke="#D97706" strokeWidth="2.4" />
      <path d="M23 23H37M23 28.5H36M26.5 23C32 23 32 33 25 33L35 41" stroke="#B45309" strokeWidth="2.6" strokeLinecap="round" strokeLinejoin="round" />
      <circle cx="44" cy="42" r="7" fill="#16A34A" stroke="#FFFFFF" strokeWidth="1.6" className="pa-sym-pulse" />
      <path d="M41.2 42L43.2 44L47 40" stroke="#FFFFFF" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function BenBetterVisitSymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <rect x="13" y="13" width="34" height="34" rx="9" fill="#EFF6FF" stroke="#0284C7" strokeWidth="2.4" />
      <path d="M21 24H35M21 31H39M21 38H31" stroke="#0369A1" strokeWidth="2.6" strokeLinecap="round" />
      <g className="pa-sym-heart">
        <path
          d="M44 43C44 43 37.5 38.8 37.5 34.8C37.5 32.6 39.2 31 41.3 31C42.6 31 43.4 31.6 44 32.5C44.6 31.6 45.4 31 46.7 31C48.8 31 50.5 32.6 50.5 34.8C50.5 38.8 44 43 44 43Z"
          fill="#EF4444"
          stroke="#FFFFFF"
          strokeWidth="1.4"
        />
      </g>
    </svg>
  )
}

export function BenHerdSafetySymbol() {
  return (
    <svg width="60" height="60" viewBox="0 0 60 60" fill="none" aria-hidden="true">
      <path
        d="M30 10L47 16V29C47 40 39.5 47.5 30 51C20.5 47.5 13 40 13 29V16L30 10Z"
        fill="#16A34A"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <path d="M30 15L42 19.5V29C42 37 36.8 42.5 30 45.5C23.2 42.5 18 37 18 29V19.5L30 15Z" fill="#ECFDF5" />
      <g className="pa-sym-float-soft">
        <circle cx="26" cy="30" r="4.5" fill="#FDE68A" stroke="#D97706" strokeWidth="1.4" />
        <circle cx="34" cy="31" r="4.5" fill="#FFFFFF" stroke="#15803D" strokeWidth="1.4" />
      </g>
    </svg>
  )
}
