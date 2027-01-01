import React from 'react'

/**
 * Rich, multi-color illustrated SVG symbols for the 4 PashuArogya connected user roles.
 * Individual internal groups carry subtle CSS animation classes (waves, pulse, heartbeat, pill bob).
 */

export function FarmerSymbol() {
  return (
    <svg width="68" height="68" viewBox="0 0 68 68" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="farmerHatGrad" x1="16" y1="12" x2="36" y2="26" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FBBF24" />
          <stop offset="100%" stopColor="#D97706" />
        </linearGradient>
        <linearGradient id="farmerTunicGrad" x1="14" y1="36" x2="36" y2="58" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#16A34A" />
          <stop offset="100%" stopColor="#14532D" />
        </linearGradient>
        <linearGradient id="farmerPhoneGrad" x1="40" y1="22" x2="58" y2="52" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#1E293B" />
          <stop offset="100%" stopColor="#0F172A" />
        </linearGradient>
      </defs>

      {/* Sunlit ground glow */}
      <ellipse cx="34" cy="56" rx="24" ry="5" fill="#BBF7D0" opacity="0.85" />

      {/* Farmer torso */}
      <path d="M12 53C12 43.6 18.4 37.5 26 37.5C33.6 37.5 40 43.6 40 53H12Z" fill="url(#farmerTunicGrad)" />
      {/* Warm scarf/collar */}
      <path d="M21 38C23.5 41.5 28.5 41.5 31 38" stroke="#FBBF24" strokeWidth="3.2" strokeLinecap="round" />

      {/* Farmer head */}
      <circle cx="26" cy="27.5" r="8.2" fill="#F6C89F" />
      <circle cx="23.4" cy="27.2" r="1.1" fill="#1E293B" />
      <circle cx="28.6" cy="27.2" r="1.1" fill="#1E293B" />
      <path d="M23.5 30.8C24.8 32.1 27.2 32.1 28.5 30.8" stroke="#9A3412" strokeWidth="1.4" strokeLinecap="round" />

      {/* Golden sun hat / turban */}
      <path d="M17.5 23C18.5 16.5 22.5 14 26 14C29.5 14 33.5 16.5 34.5 23H17.5Z" fill="url(#farmerHatGrad)" />
      <ellipse cx="26" cy="23.2" rx="11.5" ry="2.6" fill="#F59E0B" />
      <path d="M18.5 21.6H33.5" stroke="#15803D" strokeWidth="2" strokeLinecap="round" />

      {/* Friendly calf profile accent on bottom left */}
      <g className="pa-sym-float-soft">
        <circle cx="15" cy="48" r="6.5" fill="#FEF3C7" stroke="#D97706" strokeWidth="1.5" />
        <ellipse cx="9.8" cy="45.8" rx="2.6" ry="1.5" transform="rotate(-25 9.8 45.8)" fill="#D97706" />
        <ellipse cx="20.2" cy="45.8" rx="2.6" ry="1.5" transform="rotate(25 20.2 45.8)" fill="#D97706" />
        <ellipse cx="15" cy="50.5" rx="3.4" ry="2.2" fill="#FDBA74" />
        <circle cx="13.2" cy="46.8" r="0.9" fill="#1E293B" />
        <circle cx="16.8" cy="46.8" r="0.9" fill="#1E293B" />
      </g>

      {/* Smartphone in right hand */}
      <rect x="41" y="25" width="16" height="27" rx="3.8" fill="url(#farmerPhoneGrad)" stroke="#94A3B8" strokeWidth="1" />
      <rect x="43" y="28" width="12" height="19.5" rx="2" fill="#ECFDF5" />
      <rect x="46" y="31" width="6" height="6" rx="1.6" fill="#22C55E" />
      <path d="M49 32.5V35.5M47.5 34H50.5" stroke="#FFFFFF" strokeWidth="1.4" strokeLinecap="round" />
      <rect x="45" y="39.5" width="8" height="2" rx="1" fill="#16A34A" />
      <rect x="45" y="43" width="5.5" height="2" rx="1" fill="#86EFAC" />

      {/* Animated health signal arcs */}
      <g className="pa-sym-wave">
        <path d="M44 19C46.5 16.5 51.5 16.5 54 19" stroke="#22C55E" strokeWidth="2.2" strokeLinecap="round" />
        <path d="M46.2 21.8C47.8 20.3 50.2 20.3 51.8 21.8" stroke="#10B981" strokeWidth="2" strokeLinecap="round" />
      </g>
    </svg>
  )
}

export function VetDoctorSymbol() {
  return (
    <svg width="68" height="68" viewBox="0 0 68 68" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="vetShieldGrad" x1="16" y1="12" x2="52" y2="54" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" />
          <stop offset="100%" stopColor="#0284C7" />
        </linearGradient>
        <linearGradient id="vetCrossGrad" x1="26" y1="22" x2="42" y2="42" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#34D399" />
          <stop offset="100%" stopColor="#059669" />
        </linearGradient>
      </defs>

      <ellipse cx="34" cy="56" rx="22" ry="4.5" fill="#BFDBFE" opacity="0.75" />

      {/* Medical verification shield */}
      <path
        d="M34 11L51 17.5V31.5C51 43.2 43.5 51.2 34 55C24.5 51.2 17 43.2 17 31.5V17.5L34 11Z"
        fill="#FFFFFF"
        stroke="url(#vetShieldGrad)"
        strokeWidth="2.6"
      />
      <path
        d="M34 14.8L47.5 20V31.4C47.5 40.9 41.5 47.4 34 50.8C26.5 47.4 20.5 40.9 20.5 31.4V20L34 14.8Z"
        fill="#EFF6FF"
      />

      {/* Emerald medical cross center */}
      <g className="pa-sym-pulse">
        <rect x="30.5" y="21" width="7" height="20" rx="2.4" fill="url(#vetCrossGrad)" />
        <rect x="24" y="27.5" width="20" height="7" rx="2.4" fill="url(#vetCrossGrad)" />
      </g>

      {/* Stethoscope loop wrapping shield */}
      <path
        d="M15 24C12 31 12.5 42 21 44.5C27 46.2 32 45 36.5 41"
        stroke="#0F766E"
        strokeWidth="2.6"
        strokeLinecap="round"
      />
      <circle cx="15" cy="22.5" r="3" fill="#0EA5E9" stroke="#FFFFFF" strokeWidth="1.2" />
      <circle cx="38" cy="40" r="3.8" fill="#F59E0B" stroke="#FFFFFF" strokeWidth="1.3" />

      {/* Animated ECG trace line */}
      <path
        className="pa-sym-wave"
        d="M42 46H46L48 41.5L50.5 49.5L53 44L55.5 46H59"
        stroke="#EF4444"
        strokeWidth="2.2"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
    </svg>
  )
}

export function GoshalaShelterSymbol() {
  return (
    <svg width="68" height="68" viewBox="0 0 68 68" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="shelterRoofGrad" x1="12" y1="16" x2="56" y2="32" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FB923C" />
          <stop offset="100%" stopColor="#EA580C" />
        </linearGradient>
        <linearGradient id="shelterWallGrad" x1="18" y1="28" x2="50" y2="54" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FFFBEB" />
          <stop offset="100%" stopColor="#FEF3C7" />
        </linearGradient>
        <linearGradient id="shelterHeartGrad" x1="42" y1="10" x2="56" y2="24" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FB7185" />
          <stop offset="100%" stopColor="#E11D48" />
        </linearGradient>
      </defs>

      <ellipse cx="34" cy="56" rx="24" ry="4.8" fill="#FDE68A" opacity="0.8" />

      {/* Warm shelter structure */}
      <rect x="16" y="30" width="36" height="23" rx="3.5" fill="url(#shelterWallGrad)" stroke="#F59E0B" strokeWidth="2" />
      <path d="M10 32.5L34 14L58 32.5" stroke="url(#shelterRoofGrad)" strokeWidth="4.6" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M16 30L34 17.2L52 30" fill="#FDE68A" opacity="0.4" />

      {/* Arch opening & calm cattle figure */}
      <path d="M24 53V40C24 35.6 28.5 32.5 34 32.5C39.5 32.5 44 35.6 44 40V53H24Z" fill="#FEF9C3" stroke="#D97706" strokeWidth="1.6" />
      <circle cx="34" cy="42.5" r="5.8" fill="#FFFFFF" stroke="#78716C" strokeWidth="1.4" />
      <ellipse cx="27.8" cy="40.5" rx="2.3" ry="1.4" transform="rotate(-20 27.8 40.5)" fill="#A8A29E" />
      <ellipse cx="40.2" cy="40.5" rx="2.3" ry="1.4" transform="rotate(20 40.2 40.5)" fill="#A8A29E" />
      <ellipse cx="34" cy="45.2" rx="3.1" ry="2" fill="#FDA4AF" />
      <circle cx="32.2" cy="41.4" r="0.9" fill="#1E293B" />
      <circle cx="35.8" cy="41.4" r="0.9" fill="#1E293B" />

      {/* Fresh green fodder accent */}
      <path d="M18 52C18 47 21.5 45 23.5 48.5C21 50.5 19.5 52 18 52Z" fill="#16A34A" />
      <path d="M50 52C50 47 46.5 45 44.5 48.5C47 50.5 48.5 52 50 52Z" fill="#22C55E" />

      {/* Animated sanctuary care heart */}
      <g className="pa-sym-heart">
        <path
          d="M50 22.8C50 22.8 43 18.2 43 13.8C43 11.4 44.9 9.6 47.2 9.6C48.6 9.6 49.5 10.3 50 11.2C50.5 10.3 51.4 9.6 52.8 9.6C55.1 9.6 57 11.4 57 13.8C57 18.2 50 22.8 50 22.8Z"
          fill="url(#shelterHeartGrad)"
          stroke="#FFFFFF"
          strokeWidth="1.5"
        />
      </g>
    </svg>
  )
}

export function PharmacyStoreSymbol() {
  return (
    <svg width="68" height="68" viewBox="0 0 68 68" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="pharmaBottleGrad" x1="16" y1="26" x2="34" y2="54" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" />
          <stop offset="100%" stopColor="#0284C7" />
        </linearGradient>
        <linearGradient id="pharmaCrossBadge" x1="18" y1="12" x2="40" y2="28" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#22C55E" />
          <stop offset="100%" stopColor="#15803D" />
        </linearGradient>
      </defs>

      <ellipse cx="34" cy="56" rx="23" ry="4.5" fill="#BBF7D0" opacity="0.85" />

      {/* Medicine bottle */}
      <rect x="20" y="21" width="14" height="5" rx="2" fill="#0F766E" />
      <rect x="16.5" y="26" width="21" height="26.5" rx="5" fill="url(#pharmaBottleGrad)" stroke="#0369A1" strokeWidth="1.5" />
      <rect x="19" y="33.5" width="16" height="12.5" rx="2.5" fill="#FFFFFF" />
      {/* Green cross on bottle label */}
      <path d="M27 36.2V43.2M23.5 39.7H30.5" stroke="#16A34A" strokeWidth="2.6" strokeLinecap="round" />

      {/* Storefront apothecary crest behind top */}
      <rect x="33" y="13" width="17" height="17" rx="5.5" fill="url(#pharmaCrossBadge)" stroke="#FFFFFF" strokeWidth="1.6" />
      <path d="M41.5 17.2V25.8M37.2 21.5H45.8" stroke="#FFFFFF" strokeWidth="2.6" strokeLinecap="round" />

      {/* Animated floating dual-tone capsule */}
      <g className="pa-sym-pill" transform="rotate(-32 48 42)">
        <rect x="38" y="36" width="20" height="10" rx="5" fill="#FBBF24" stroke="#FFFFFF" strokeWidth="1.4" />
        <path d="M38 41C38 38.24 40.24 36 43 36H48V46H43C40.24 46 38 43.76 38 41Z" fill="#F43F5E" />
      </g>

      {/* Live stock pulse indicator */}
      <g className="pa-sym-sparkle">
        <circle cx="53" cy="20" r="4.5" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.6" />
        <path d="M51.3 20L52.5 21.3L54.8 18.8" stroke="#FFFFFF" strokeWidth="1.4" strokeLinecap="round" strokeLinejoin="round" />
      </g>
    </svg>
  )
}

export function PreventiveShieldSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="prevShieldGrad" x1="16" y1="10" x2="48" y2="54" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#22C55E" />
          <stop offset="100%" stopColor="#15803D" />
        </linearGradient>
        <linearGradient id="prevCalGrad" x1="36" y1="32" x2="56" y2="52" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FBBF24" />
          <stop offset="100%" stopColor="#D97706" />
        </linearGradient>
      </defs>

      <ellipse cx="32" cy="55" rx="22" ry="4" fill="#BBF7D0" opacity="0.85" />

      {/* Protective shield */}
      <path
        d="M30 9L48 15.5V30.5C48 42.5 40 50 30 53.5C20 50 12 42.5 12 30.5V15.5L30 9Z"
        fill="url(#prevShieldGrad)"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <path
        d="M30 14L43 18.8V30.2C43 39.2 37.2 45 30 48C22.8 45 17 39.2 17 30.2V18.8L30 14Z"
        fill="#ECFDF5"
      />

      {/* Animated checkmark & droplet */}
      <g className="pa-sym-pulse">
        <path d="M23.5 30.5L28 35L37.5 25" stroke="#15803D" strokeWidth="3.2" strokeLinecap="round" strokeLinejoin="round" />
      </g>

      {/* Sunlit calendar reminder card on bottom right */}
      <g className="pa-sym-float-soft">
        <rect x="37" y="33" width="20" height="19" rx="5" fill="#FFFFFF" stroke="#F59E0B" strokeWidth="1.8" />
        <path d="M37 38.5C37 35.46 39.46 33 42.5 33H51.5C54.54 33 57 35.46 57 38.5V39.5H37V38.5Z" fill="url(#prevCalGrad)" />
        <circle cx="43.5" cy="45.5" r="2.2" fill="#22C55E" />
        <rect x="47.5" y="44" width="6.5" height="2.8" rx="1.4" fill="#94A3B8" />
      </g>
    </svg>
  )
}

export function VillageAlertSymbol() {
  return (
    <svg width="64" height="64" viewBox="0 0 64 64" fill="none" aria-hidden="true">
      <defs>
        <linearGradient id="alertPinGrad" x1="16" y1="12" x2="40" y2="50" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#38BDF8" />
          <stop offset="100%" stopColor="#0284C7" />
        </linearGradient>
        <linearGradient id="alertBellGrad" x1="36" y1="16" x2="54" y2="38" gradientUnits="userSpaceOnUse">
          <stop offset="0%" stopColor="#FB923C" />
          <stop offset="100%" stopColor="#EA580C" />
        </linearGradient>
      </defs>

      <ellipse cx="32" cy="55" rx="22" ry="4" fill="#BFDBFE" opacity="0.8" />

      {/* Village safety radar pin */}
      <path
        d="M27 12C19.8 12 14 17.8 14 25C14 34.8 27 49 27 49C27 49 40 34.8 40 25C40 17.8 34.2 12 27 12Z"
        fill="url(#alertPinGrad)"
        stroke="#FFFFFF"
        strokeWidth="2"
      />
      <circle cx="27" cy="24.5" r="6.5" fill="#FFFFFF" />
      <path d="M24 24.6L26.2 26.8L30.5 22.3" stroke="#16A34A" strokeWidth="2.4" strokeLinecap="round" strokeLinejoin="round" />

      {/* Animated expanding radar waves */}
      <g className="pa-sym-wave">
        <path d="M44 13C49.5 16.5 52.5 22 52 28.5" stroke="#0EA5E9" strokeWidth="2.2" strokeLinecap="round" />
        <path d="M40.5 16.5C44.2 19 46.5 23 46.2 27.2" stroke="#38BDF8" strokeWidth="2" strokeLinecap="round" />
      </g>

      {/* Verified bell badge on bottom right */}
      <g className="pa-sym-heart">
        <circle cx="46" cy="40" r="10.5" fill="#FFF7ED" stroke="#F97316" strokeWidth="1.8" />
        <path
          d="M46 33.5C43.2 33.5 41.2 35.6 41.2 38.5V41.2L39.8 42.8H52.2L50.8 41.2V38.5C50.8 35.6 48.8 33.5 46 33.5Z"
          fill="url(#alertBellGrad)"
        />
        <circle cx="46" cy="44.2" r="1.5" fill="#EA580C" />
      </g>
    </svg>
  )
}

export type ConnectedUserIconComponent = () => React.JSX.Element
