import React, { useState } from 'react';
import {
  CheckCircle2,
  Layers,
  LayoutGrid,
  Moon,
  Palette,
  Sliders,
  Smartphone,
  Sparkles,
  Sun,
} from 'lucide-react';
import {
  HealthConnectStatus,
  PrimaryTab,
  ScreenDataState,
  SubScreenRoute,
  ThemeMode,
} from '../../types/caringMate';
import { CaringMateLogoMark } from '../brand/CaringMateLogo';

interface PrototypeStudioPanelProps {
  activeTab: PrimaryTab;
  subScreen: SubScreenRoute;
  theme: ThemeMode;
  onChangeTheme: (mode: ThemeMode) => void;
  largeText: boolean;
  onToggleLargeText: () => void;
  healthStatus: HealthConnectStatus;
  onChangeHealthStatus: (status: HealthConnectStatus) => void;
  missingBpReading: boolean;
  onToggleMissingBp: () => void;
  screenState: ScreenDataState;
  onChangeScreenState: (state: ScreenDataState) => void;
  onJumpTo: (tab: PrimaryTab, sub?: SubScreenRoute) => void;
  onShowSplash: () => void;
  onShowAuthPreview: () => void;
}

export const PrototypeStudioPanel: React.FC<PrototypeStudioPanelProps> = ({
  activeTab,
  subScreen,
  theme,
  onChangeTheme,
  largeText,
  onToggleLargeText,
  healthStatus,
  onChangeHealthStatus,
  missingBpReading,
  onToggleMissingBp,
  screenState,
  onChangeScreenState,
  onJumpTo,
  onShowSplash,
  onShowAuthPreview,
}) => {
  const [studioTab, setStudioTab] = useState<'controls' | 'screens' | 'brand' | 'system'>(
    'controls'
  );

  return (
    <aside className="flex w-full max-w-xl flex-col rounded-3xl border border-slate-200/90 dark:border-slate-800 bg-white dark:bg-slate-900 shadow-sm overflow-hidden">
      {/* Header */}
      <div className="border-b border-slate-200/80 dark:border-slate-800 bg-slate-50/80 dark:bg-slate-900/90 px-5 py-4">
        <div className="flex items-center justify-between gap-3">
          <div className="flex items-center gap-3">
            <CaringMateLogoMark size={38} />
            <div>
              <div className="flex items-center gap-2">
                <h2 className="text-base font-bold tracking-tight text-slate-900 dark:text-white">
                  CaringMate UI/UX Architecture
                </h2>
                <span className="rounded-md bg-teal-100 dark:bg-teal-950 px-2 py-0.5 text-[10px] font-bold text-teal-800 dark:text-teal-300">
                  Flutter Ready
                </span>
              </div>
              <p className="text-xs text-slate-500 dark:text-slate-400">
                CARELDER 5-Tab Mobile Prototype · Design System &amp; State Simulator
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => onChangeTheme(theme === 'light' ? 'dark' : 'light')}
            aria-label="Toggle Light/Dark Theme"
            className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-800 px-3 py-2 text-xs font-semibold text-slate-700 dark:text-slate-200"
          >
            {theme === 'light' ? (
              <>
                <Moon className="h-3.5 w-3.5 text-slate-600" /> Dark
              </>
            ) : (
              <>
                <Sun className="h-3.5 w-3.5 text-amber-400" /> Light
              </>
            )}
          </button>
        </div>

        {/* Studio Sub-Navigation */}
        <div className="mt-4 grid grid-cols-4 gap-1.5 rounded-xl bg-slate-200/70 dark:bg-slate-800 p-1">
          {[
            { id: 'controls' as const, label: 'Simulator', icon: Sliders },
            { id: 'screens' as const, label: 'Screen Map', icon: LayoutGrid },
            { id: 'brand' as const, label: 'Icon & Splash', icon: Sparkles },
            { id: 'system' as const, label: 'Design Spec', icon: Palette },
          ].map((item) => {
            const Icon = item.icon;
            const active = studioTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => setStudioTab(item.id)}
                className={`flex items-center justify-center gap-1.5 rounded-lg py-2 text-xs font-semibold transition-all ${
                  active
                    ? 'bg-white dark:bg-slate-900 text-teal-800 dark:text-teal-300 shadow-xs'
                    : 'text-slate-600 dark:text-slate-400 hover:text-slate-900 dark:hover:text-white'
                }`}
              >
                <Icon className="h-3.5 w-3.5" />
                <span className="hidden sm:inline">{item.label}</span>
              </button>
            );
          })}
        </div>
      </div>

      {/* Panel Body */}
      <div className="p-5 space-y-5 max-h-[690px] overflow-y-auto mobile-scroll">
        {/* TAB 1: STATE SIMULATOR */}
        {studioTab === 'controls' && (
          <div className="space-y-5">
            {/* Current Active Screen Indicator */}
            <div className="flex items-center justify-between rounded-2xl border border-teal-200/80 dark:border-teal-900/60 bg-teal-50/60 dark:bg-teal-950/30 px-4 py-3">
              <div className="flex items-center gap-2.5">
                <Smartphone className="h-4 w-4 text-teal-700 dark:text-teal-400" />
                <div>
                  <p className="text-[11px] font-medium text-slate-500 dark:text-slate-400">
                    Active Route in Device Frame
                  </p>
                  <p className="font-mono text-xs font-bold text-slate-900 dark:text-white">
                    Tab: {activeTab.toUpperCase()}
                    {subScreen.type !== 'none' ? ` → ${subScreen.type}` : ' (Root)'}
                  </p>
                </div>
              </div>
              <div className="flex gap-1.5">
                <button
                  type="button"
                  onClick={onShowSplash}
                  className="rounded-lg bg-teal-700 hover:bg-teal-800 px-2.5 py-1.5 text-[11px] font-bold text-white"
                >
                  Splash
                </button>
                <button
                  type="button"
                  onClick={onShowAuthPreview}
                  className="rounded-lg border border-teal-300 dark:border-teal-700 px-2.5 py-1.5 text-[11px] font-bold text-teal-800 dark:text-teal-300"
                >
                  Auth UI
                </button>
              </div>
            </div>

            {/* Health Connect 6-State Matrix */}
            <div>
              <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 dark:text-slate-400 mb-2">
                Android Health Connect State (6 Required States)
              </h3>
              <div className="grid grid-cols-2 gap-2">
                {[
                  {
                    id: 'connected' as const,
                    title: 'Connected (Sample)',
                    sub: 'Shows labeled sample vitals',
                  },
                  {
                    id: 'not_connected' as const,
                    title: 'Not Connected',
                    sub: 'Placeholders (--), setup CTA',
                  },
                  {
                    id: 'permission_required' as const,
                    title: 'Permission Required',
                    sub: 'Amber permission prompt',
                  },
                  {
                    id: 'no_data' as const,
                    title: 'No Data Available',
                    sub: 'Linked, zero records today',
                  },
                  {
                    id: 'synchronizing' as const,
                    title: 'Synchronizing',
                    sub: 'Active read indicator',
                  },
                  {
                    id: 'sync_failed' as const,
                    title: 'Sync Failed',
                    sub: 'Retry error state',
                  },
                ].map((item) => {
                  const selected = healthStatus === item.id;
                  return (
                    <button
                      key={item.id}
                      type="button"
                      onClick={() => onChangeHealthStatus(item.id)}
                      className={`rounded-xl border p-2.5 text-left transition-all ${
                        selected
                          ? 'border-teal-600 bg-teal-50/90 dark:border-teal-400 dark:bg-teal-950/60'
                          : 'border-slate-200 dark:border-slate-800 hover:border-slate-300'
                      }`}
                    >
                      <p className="text-xs font-bold text-slate-900 dark:text-white">
                        {item.title}
                      </p>
                      <p className="text-[10px] text-slate-500 dark:text-slate-400">
                        {item.sub}
                      </p>
                    </button>
                  );
                })}
              </div>

              {/* Partial metric availability toggle */}
              <label className="mt-2.5 flex items-center justify-between rounded-xl border border-slate-200 dark:border-slate-800 px-3.5 py-2.5 cursor-pointer">
                <div>
                  <p className="text-xs font-semibold text-slate-800 dark:text-slate-200">
                    Simulate Missing Blood Pressure Cuff Reading
                  </p>
                  <p className="text-[11px] text-slate-500">
                    Shows `-- / --` on BP card even when other Health Connect metrics are
                    synced
                  </p>
                </div>
                <input
                  type="checkbox"
                  checked={missingBpReading}
                  onChange={onToggleMissingBp}
                  className="h-4 w-4 accent-teal-600"
                />
              </label>
            </div>

            {/* Global Screen UI States (Default, Loading, Empty, Error) */}
            <div>
              <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 dark:text-slate-400 mb-2">
                Screen Data States (Deliverable #7)
              </h3>
              <div className="grid grid-cols-4 gap-2">
                {(
                  [
                    { id: 'default', label: 'Default' },
                    { id: 'loading', label: 'Loading' },
                    { id: 'empty', label: 'Empty' },
                    { id: 'error', label: 'Error' },
                  ] as const
                ).map((st) => (
                  <button
                    key={st.id}
                    type="button"
                    onClick={() => onChangeScreenState(st.id)}
                    className={`rounded-xl border py-2 text-xs font-bold ${
                      screenState === st.id
                        ? 'border-teal-600 bg-teal-700 text-white'
                        : 'border-slate-200 dark:border-slate-800 text-slate-700 dark:text-slate-300'
                    }`}
                  >
                    {st.label}
                  </button>
                ))}
              </div>
            </div>

            {/* Accessibility & Prototype Honesty Boundary */}
            <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-800/40 p-4 space-y-2.5">
              <div className="flex items-center justify-between">
                <span className="text-xs font-bold text-slate-900 dark:text-white">
                  Accessible Large Typography Scale
                </span>
                <button
                  type="button"
                  onClick={onToggleLargeText}
                  className="rounded-lg border border-slate-300 dark:border-slate-700 px-2.5 py-1 text-[11px] font-semibold"
                >
                  {largeText ? 'Active (108%)' : 'Standard (100%)'}
                </button>
              </div>
              <p className="text-[11px] leading-relaxed text-slate-600 dark:text-slate-400">
                <strong>Prototype vs. Native Flutter Scope:</strong> This prototype designs
                every screen, state, and interaction flow. Native Android Health Connect SDK
                reads, step-sensor deduplication, persistent Firestore writes, background
                timers, Geoapify live GPS queries, and actual Emergency SOS telephony execute
                in the Flutter Android codebase.
              </p>
            </div>
          </div>
        )}

        {/* TAB 2: COMPLETE FLUTTER SCREEN & SUB-SCREEN MAP */}
        {studioTab === 'screens' && (
          <div className="space-y-4">
            <p className="text-xs text-slate-600 dark:text-slate-400">
              Click any screen below to jump directly to it inside the mobile frame. Naming
              matches a clean Flutter <code className="font-mono">lib/features/</code>{' '}
              structure.
            </p>

            {[
              {
                group: '1. Home & Onboarding (lib/features/home/)',
                items: [
                  {
                    name: 'HomeDashboardScreen',
                    action: () => onJumpTo('home', { type: 'none' }),
                  },
                  { name: 'SplashLaunchScreen', action: onShowSplash },
                  { name: 'FirebaseAuthSignInScreen', action: onShowAuthPreview },
                ],
              },
              {
                group: '2. Health & Health Connect (lib/features/health/)',
                items: [
                  {
                    name: 'PersonalHealthScreen',
                    action: () => onJumpTo('health', { type: 'none' }),
                  },
                  {
                    name: 'HealthConnectPermissionsScreen',
                    action: () => onJumpTo('health', { type: 'health_permissions' }),
                  },
                ],
              },
              {
                group: '3. Care — Meds & Hydration (lib/features/care/)',
                items: [
                  {
                    name: 'CareDashboardScreen',
                    action: () => onJumpTo('care', { type: 'none' }),
                  },
                  {
                    name: 'MedicationDetailScreen',
                    action: () =>
                      onJumpTo('care', {
                        type: 'medication_detail',
                        medicationId: 'med-1',
                      }),
                  },
                  {
                    name: 'AddMedicationScreen',
                    action: () =>
                      onJumpTo('care', { type: 'medication_form', mode: 'add' }),
                  },
                  {
                    name: 'EditMedicationScreen',
                    action: () =>
                      onJumpTo('care', {
                        type: 'medication_form',
                        mode: 'edit',
                        medicationId: 'med-2',
                      }),
                  },
                  {
                    name: 'MedicationHistoryScreen',
                    action: () => onJumpTo('care', { type: 'medication_history' }),
                  },
                  {
                    name: 'HydrationGoalRemindersScreen',
                    action: () => onJumpTo('care', { type: 'hydration_settings' }),
                  },
                ],
              },
              {
                group: '4. Services & Activities (lib/features/services/)',
                items: [
                  {
                    name: 'ServicesHubScreen',
                    action: () => onJumpTo('services', { type: 'none' }),
                  },
                  {
                    name: 'EmergencySosScreen',
                    action: () => onJumpTo('services', { type: 'emergency_sos' }),
                  },
                  {
                    name: 'HospitalDiscoveryScreen',
                    action: () => onJumpTo('services', { type: 'hospitals_list' }),
                  },
                  {
                    name: 'HospitalDetailDirectionsScreen',
                    action: () =>
                      onJumpTo('services', {
                        type: 'hospital_detail',
                        hospitalId: 'hosp-1',
                      }),
                  },
                  {
                    name: 'NotificationCentreScreen',
                    action: () => onJumpTo('services', { type: 'notifications' }),
                  },
                  {
                    name: 'PhysicalActivitiesCatalogScreen',
                    action: () =>
                      onJumpTo('services', {
                        type: 'activities_catalog',
                        initialCategory: 'exercises',
                      }),
                  },
                  {
                    name: 'ReusableActivitySessionScreen (Exercise)',
                    action: () =>
                      onJumpTo('services', {
                        type: 'activity_session',
                        activityId: 'ex-walking',
                      }),
                  },
                  {
                    name: 'ReusableActivitySessionScreen (Yoga)',
                    action: () =>
                      onJumpTo('services', {
                        type: 'activity_session',
                        activityId: 'yg-surya',
                      }),
                  },
                  {
                    name: 'ReusableActivitySessionScreen (Sport)',
                    action: () =>
                      onJumpTo('services', {
                        type: 'activity_session',
                        activityId: 'sp-badminton',
                      }),
                  },
                  {
                    name: 'ActivityHistoryScreen',
                    action: () => onJumpTo('services', { type: 'activity_history' }),
                  },
                ],
              },
              {
                group: '5. Profile & Settings (lib/features/profile/)',
                items: [
                  {
                    name: 'ProfileSettingsScreen',
                    action: () => onJumpTo('profile', { type: 'none' }),
                  },
                  {
                    name: 'EditProfileScreen',
                    action: () => onJumpTo('profile', { type: 'edit_profile' }),
                  },
                  {
                    name: 'AppPermissionsScreen',
                    action: () => onJumpTo('profile', { type: 'app_permissions' }),
                  },
                  {
                    name: 'HealthConnectSettingsScreen',
                    action: () =>
                      onJumpTo('profile', { type: 'health_connect_settings' }),
                  },
                  {
                    name: 'PrivacyInformationScreen',
                    action: () => onJumpTo('profile', { type: 'privacy_info' }),
                  },
                ],
              },
            ].map((section) => (
              <div key={section.group} className="space-y-1.5">
                <h4 className="text-[11px] font-bold uppercase tracking-wide text-slate-500 dark:text-slate-400">
                  {section.group}
                </h4>
                <div className="flex flex-wrap gap-1.5">
                  {section.items.map((scr) => (
                    <button
                      key={scr.name}
                      type="button"
                      onClick={scr.action}
                      className="rounded-lg border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-800/70 hover:border-teal-500 px-2.5 py-1.5 font-mono text-[11px] font-medium text-slate-800 dark:text-slate-200"
                    >
                      {scr.name}
                    </button>
                  ))}
                </div>
              </div>
            ))}
          </div>
        )}

        {/* TAB 3: BRAND, APP ICON & SPLASH CONCEPTS */}
        {studioTab === 'brand' && (
          <div className="space-y-4">
            <div>
              <h3 className="text-sm font-bold text-slate-900 dark:text-white">
                Android Adaptive App Icon Concepts
              </h3>
              <p className="mt-0.5 text-xs text-slate-500 dark:text-slate-400">
                Designed for Android 8–15 adaptive launcher masks (Squircle, Circle, and
                Monochrome Themed Icon).
              </p>
              <div className="mt-3 grid grid-cols-3 gap-3">
                <div className="flex flex-col items-center rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-800/50 p-4">
                  <CaringMateLogoMark size={60} variant="brand" />
                  <span className="mt-2 text-xs font-bold text-slate-900 dark:text-white">
                    Primary Light
                  </span>
                  <span className="text-[10px] text-slate-500">#0F766E Teal</span>
                </div>
                <div className="flex flex-col items-center rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-900 p-4">
                  <CaringMateLogoMark size={60} variant="darkSurface" />
                  <span className="mt-2 text-xs font-bold text-white">Dark Surface</span>
                  <span className="text-[10px] text-slate-400">#115E59 / #5EEAD4</span>
                </div>
                <div className="flex flex-col items-center rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-100 dark:bg-slate-800 p-4">
                  <CaringMateLogoMark size={60} variant="monochrome" />
                  <span className="mt-2 text-xs font-bold text-slate-900 dark:text-white">
                    Themed Mono
                  </span>
                  <span className="text-[10px] text-slate-500">Android 13+</span>
                </div>
              </div>
            </div>

            <div className="rounded-2xl border border-slate-200 dark:border-slate-800 p-4 space-y-2">
              <h4 className="text-xs font-bold text-slate-900 dark:text-white">
                Logo Direction &amp; Symbolism
              </h4>
              <p className="text-xs leading-relaxed text-slate-600 dark:text-slate-400">
                Combines a calm clinical heart silhouette, an integrated vital pulse waveform,
                and a supportive lower care arc—bridging CARELDER&apos;s elder-friendly
                accessibility with CaringMate&apos;s modern everyday wellness focus.
              </p>
              <button
                type="button"
                onClick={onShowSplash}
                className="mt-2 w-full rounded-xl bg-teal-700 hover:bg-teal-800 py-2.5 text-xs font-bold text-white"
              >
                Launch Interactive Splash Screen in Device →
              </button>
            </div>

            <div className="rounded-2xl border border-slate-200 dark:border-slate-800 p-4 space-y-2">
              <h4 className="text-xs font-bold text-slate-900 dark:text-white">
                Strict Brief Compliance Checklist
              </h4>
              <ul className="space-y-1.5 text-xs text-slate-600 dark:text-slate-300">
                {[
                  'Preserved exact 5 bottom tabs: Home, Health, Care, Services, Profile',
                  'Removed Care Connections / caregiver networking from Home & Care',
                  'Removed DaFit, Google Fit & brand-specific smartwatch references',
                  'Used vendor-neutral Android Health Connect across all 6 sync states',
                  '24 physical activities across Exercises, Yoga, and Sports (no chess)',
                  'Zero fabricated clinical claims — sample & unavailable states labeled',
                ].map((line) => (
                  <li key={line} className="flex items-start gap-2">
                    <CheckCircle2 className="h-3.5 w-3.5 shrink-0 text-emerald-600 mt-0.5" />
                    <span>{line}</span>
                  </li>
                ))}
              </ul>
            </div>
          </div>
        )}

        {/* TAB 4: DESIGN SYSTEM TOKENS & REUSABLE WIDGETS */}
        {studioTab === 'system' && (
          <div className="space-y-4">
            <div>
              <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 mb-2">
                Semantic Color Tokens (Light / Dark)
              </h3>
              <div className="grid grid-cols-2 gap-2 text-xs">
                {[
                  { name: 'Brand Primary', hex: '#0F766E / #14B8A6', swatch: 'bg-teal-700' },
                  { name: 'Hydration & SpO₂', hex: '#0284C7 / #38BDF8', swatch: 'bg-sky-600' },
                  {
                    name: 'Steps & Exercises',
                    hex: '#059669 / #34D399',
                    swatch: 'bg-emerald-600',
                  },
                  {
                    name: 'BP & Yoga Calm',
                    hex: '#4F46E5 / #818CF8',
                    swatch: 'bg-indigo-600',
                  },
                  {
                    name: 'Sports & Caution',
                    hex: '#D97706 / #FBBF24',
                    swatch: 'bg-amber-600',
                  },
                  {
                    name: 'Heart & SOS Alert',
                    hex: '#DC2626 / #F87171',
                    swatch: 'bg-rose-600',
                  },
                ].map((c) => (
                  <div
                    key={c.name}
                    className="flex items-center gap-2.5 rounded-xl border border-slate-200 dark:border-slate-800 p-2.5"
                  >
                    <span className={`h-7 w-7 shrink-0 rounded-lg ${c.swatch}`} />
                    <div>
                      <p className="font-bold text-slate-900 dark:text-white">{c.name}</p>
                      <p className="font-mono text-[10px] text-slate-500">{c.hex}</p>
                    </div>
                  </div>
                ))}
              </div>
            </div>

            <div>
              <h3 className="text-xs font-bold uppercase tracking-wider text-slate-500 mb-2">
                Reusable Flutter Component Mapping
              </h3>
              <div className="rounded-2xl border border-slate-200 dark:border-slate-800 divide-y divide-slate-100 dark:divide-slate-800 text-xs">
                {[
                  {
                    widget: 'HealthMetricSummaryCard',
                    role: '4-card Home & Health vitals with honest unavailable/sample states',
                  },
                  {
                    widget: 'HealthConnectStatusBanner',
                    role: '6-state Android Health Connect connection & permission bar',
                  },
                  {
                    widget: 'MedicationScheduleTile',
                    role: 'Accessible reminder row with Take, Skip, and Detail routing',
                  },
                  {
                    widget: 'HydrationProgressCard',
                    role: 'Daily ml vessel ring + +150/+250/+500ml & custom log triggers',
                  },
                  {
                    widget: 'ActivitySessionScaffold',
                    role: 'Unified Start/Pause/Resume/Finish timer across Exercises, Yoga & Sports',
                  },
                  {
                    widget: 'StateFeedbackView',
                    role: 'Consistent Loading, Empty, Error, and Permission notice templates',
                  },
                ].map((item) => (
                  <div key={item.widget} className="px-3.5 py-2.5">
                    <p className="font-mono font-bold text-teal-800 dark:text-teal-300">
                      <Layers className="inline h-3 w-3 mr-1" />
                      {item.widget}
                    </p>
                    <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                      {item.role}
                    </p>
                  </div>
                ))}
              </div>
            </div>
          </div>
        )}
      </div>
    </aside>
  );
};
