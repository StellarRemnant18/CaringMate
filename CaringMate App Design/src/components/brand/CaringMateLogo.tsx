import React from 'react';
import { ActivityCategory } from '../../types/caringMate';

interface LogoMarkProps {
  size?: number;
  variant?: 'brand' | 'white' | 'monochrome' | 'darkSurface';
  className?: string;
}

/**
 * CaringMate (CARELDER) Vector Brand Mark
 * Geometry: Protective rounded shield + cradling arc + precision heart & vital pulse line.
 */
export const CaringMateLogoMark: React.FC<LogoMarkProps> = ({
  size = 36,
  variant = 'brand',
  className = '',
}) => {
  const bgMap = {
    brand: '#0F766E',
    white: '#FFFFFF',
    monochrome: '#1E293B',
    darkSurface: '#115E59',
  };
  const fgMap = {
    brand: '#FFFFFF',
    white: '#0F766E',
    monochrome: '#F8FAFC',
    darkSurface: '#5EEAD4',
  };
  const accentMap = {
    brand: '#99F6E4',
    white: '#14B8A6',
    monochrome: '#94A3B8',
    darkSurface: '#FFFFFF',
  };

  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 64 64"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      className={className}
      aria-label="CaringMate Logo"
    >
      <rect width="64" height="64" rx="18" fill={bgMap[variant]} />
      <rect
        x="2"
        y="2"
        width="60"
        height="60"
        rx="16"
        stroke={accentMap[variant]}
        strokeOpacity="0.28"
        strokeWidth="1.5"
      />
      {/* Heart silhouette */}
      <path
        d="M32 47.5C32 47.5 16.5 37.4 16.5 25.6C16.5 20.5 20.4 16.8 25.1 16.8C28.1 16.8 30.6 18.3 32 20.6C33.4 18.3 35.9 16.8 38.9 16.8C43.6 16.8 47.5 20.5 47.5 25.6C47.5 37.4 32 47.5 32 47.5Z"
        stroke={fgMap[variant]}
        strokeWidth="3"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      {/* Precision vital pulse wave */}
      <path
        d="M21.5 29.5H26.5L29.2 24.2L33.2 34.5L36.1 28.2H42.5"
        stroke={accentMap[variant]}
        strokeWidth="2.6"
        strokeLinecap="round"
        strokeLinejoin="round"
      />
      {/* Protective care arc beneath */}
      <path
        d="M19 49.5C23.2 52.2 27.5 53.2 32 53.2C36.5 53.2 40.8 52.2 45 49.5"
        stroke={accentMap[variant]}
        strokeWidth="2.4"
        strokeLinecap="round"
      />
    </svg>
  );
};

export const CaringMateWordmark: React.FC<{
  showLegacyTag?: boolean;
  size?: 'sm' | 'md' | 'lg';
}> = ({ showLegacyTag = false, size = 'md' }) => {
  const logoSize = size === 'sm' ? 30 : size === 'lg' ? 46 : 36;
  return (
    <div className="flex items-center gap-2.5">
      <CaringMateLogoMark size={logoSize} />
      <div className="leading-tight">
        <div className="flex items-center gap-1.5">
          <span
            className={`font-bold tracking-tight text-slate-900 dark:text-white ${
              size === 'sm' ? 'text-base' : size === 'lg' ? 'text-xl' : 'text-lg'
            }`}
          >
            Caring<span className="text-teal-700 dark:text-teal-400">Mate</span>
          </span>
          {showLegacyTag && (
            <span className="rounded bg-slate-200/80 dark:bg-slate-800 px-1.5 py-0.5 text-[10px] font-semibold tracking-wider text-slate-600 dark:text-slate-400 uppercase">
              CARELDER
            </span>
          )}
        </div>
        <p className="text-[11px] font-medium text-slate-500 dark:text-slate-400">
          Personal Health & Everyday Care
        </p>
      </div>
    </div>
  );
};

/**
 * Generic Android Health Connect Integration Mark (Vendor-neutral)
 */
export const HealthConnectBadgeIcon: React.FC<{ size?: number }> = ({ size = 28 }) => (
  <svg
    width={size}
    height={size}
    viewBox="0 0 40 40"
    fill="none"
    xmlns="http://www.w3.org/2000/svg"
    aria-label="Android Health Connect"
  >
    <rect width="40" height="40" rx="12" fill="#0F766E" fillOpacity="0.12" />
    <path
      d="M20 30.5C20 30.5 10.5 24.3 10.5 17C10.5 13.7 13.1 11.2 16.2 11.2C18.1 11.2 19.3 12.2 20 13.4C20.7 12.2 21.9 11.2 23.8 11.2C26.9 11.2 29.5 13.7 29.5 17C29.5 24.3 20 30.5 20 30.5Z"
      stroke="#0D9488"
      strokeWidth="2.4"
      strokeLinejoin="round"
    />
    <circle cx="16.5" cy="17.5" r="2" fill="#0284C7" />
    <circle cx="23.5" cy="17.5" r="2" fill="#059669" />
    <path d="M16.5 17.5H23.5" stroke="#0D9488" strokeWidth="2" strokeLinecap="round" />
  </svg>
);

/**
 * Reusable Bespoke Vector Illustration for Exercises, Yoga, and Sports Sessions
 */
export const ActivitySessionIllustration: React.FC<{
  category: ActivityCategory;
  isRunning?: boolean;
}> = ({ category, isRunning = false }) => {
  const palette = {
    exercises: {
      bg: 'bg-emerald-50 dark:bg-emerald-950/40 border-emerald-200/70 dark:border-emerald-800/50',
      primary: '#059669',
      secondary: '#34D399',
      ring: '#A7F3D0',
    },
    yoga: {
      bg: 'bg-indigo-50 dark:bg-indigo-950/40 border-indigo-200/70 dark:border-indigo-800/50',
      primary: '#4F46E5',
      secondary: '#818CF8',
      ring: '#C7D2FE',
    },
    sports: {
      bg: 'bg-amber-50 dark:bg-amber-950/40 border-amber-200/70 dark:border-amber-800/50',
      primary: '#D97706',
      secondary: '#FBBF24',
      ring: '#FDE68A',
    },
  }[category];

  return (
    <div
      className={`relative flex h-40 w-full items-center justify-center overflow-hidden rounded-2xl border ${palette.bg}`}
    >
      <svg
        width="220"
        height="140"
        viewBox="0 0 220 140"
        fill="none"
        xmlns="http://www.w3.org/2000/svg"
      >
        {/* Concentric calm motion rings */}
        <circle
          cx="110"
          cy="70"
          r="54"
          stroke={palette.primary}
          strokeOpacity="0.16"
          strokeWidth="1.5"
          strokeDasharray={isRunning ? '6 6' : undefined}
        />
        <circle
          cx="110"
          cy="70"
          r="38"
          stroke={palette.primary}
          strokeOpacity="0.28"
          strokeWidth="2"
        />

        {category === 'exercises' && (
          <g>
            {/* Dynamic stride & cardio wave */}
            <circle cx="114" cy="40" r="7" fill={palette.primary} />
            <path
              d="M96 58L110 51L124 61L132 54"
              stroke={palette.primary}
              strokeWidth="4"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <path
              d="M110 51L105 74L92 94"
              stroke={palette.primary}
              strokeWidth="4.2"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <path
              d="M105 74L121 82L128 98"
              stroke={palette.secondary}
              strokeWidth="4.2"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <path
              d="M72 106H148"
              stroke={palette.primary}
              strokeOpacity="0.35"
              strokeWidth="2.5"
              strokeLinecap="round"
            />
          </g>
        )}

        {category === 'yoga' && (
          <g>
            {/* Balanced lotus posture & breath aura */}
            <circle cx="110" cy="42" r="7" fill={palette.primary} />
            <path
              d="M110 52V78"
              stroke={palette.primary}
              strokeWidth="4.2"
              strokeLinecap="round"
            />
            <path
              d="M86 68L110 56L134 68"
              stroke={palette.secondary}
              strokeWidth="3.8"
              strokeLinecap="round"
              strokeLinejoin="round"
            />
            <path
              d="M91 92C98 83 122 83 129 92"
              stroke={palette.primary}
              strokeWidth="4.2"
              strokeLinecap="round"
            />
            <path
              d="M82 99H138"
              stroke={palette.primary}
              strokeOpacity="0.35"
              strokeWidth="2.5"
              strokeLinecap="round"
            />
          </g>
        )}

        {category === 'sports' && (
          <g>
            {/* Court trajectory arc & dynamic sport sphere */}
            <path
              d="M72 95C88 52 128 44 148 76"
              stroke={palette.secondary}
              strokeWidth="3"
              strokeDasharray="5 5"
              strokeLinecap="round"
            />
            <circle
              cx="112"
              cy="68"
              r="18"
              fill={palette.primary}
              fillOpacity="0.14"
              stroke={palette.primary}
              strokeWidth="3"
            />
            <path
              d="M99 58C107 64 107 72 99 78M125 58C117 64 117 72 125 78"
              stroke={palette.primary}
              strokeWidth="2.2"
              strokeLinecap="round"
            />
            <circle cx="148" cy="76" r="5" fill={palette.primary} />
            <path
              d="M76 102H144"
              stroke={palette.primary}
              strokeOpacity="0.35"
              strokeWidth="2.5"
              strokeLinecap="round"
            />
          </g>
        )}
      </svg>

      {isRunning && (
        <span className="absolute top-3 right-3 inline-flex items-center gap-1.5 rounded-full bg-white/90 dark:bg-slate-900/90 px-2.5 py-1 text-[11px] font-semibold text-emerald-700 dark:text-emerald-400 shadow-xs">
          <span className="h-2 w-2 rounded-full bg-emerald-500 animate-pulse" />
          Timer Active
        </span>
      )}
    </div>
  );
};
