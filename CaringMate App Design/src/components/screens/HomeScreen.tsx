import React from 'react';
import {
  Activity,
  AlertCircle,
  Bell,
  Building2,
  CheckCircle2,
  ChevronRight,
  Droplets,
  Footprints,
  Gauge,
  Heart,
  PhoneCall,
  Pill,
  Play,
  RefreshCw,
  Wind,
} from 'lucide-react';
import {
  ActivityHistoryRecord,
  HealthConnectStatus,
  HydrationConfig,
  HydrationEntry,
  MedicationItem,
  PrimaryTab,
  ScreenDataState,
  SubScreenRoute,
  UserProfile,
} from '../../types/caringMate';
import { CaringMateWordmark, HealthConnectBadgeIcon } from '../brand/CaringMateLogo';
import {
  AppCard,
  EmptyStateCard,
  ErrorStateCard,
  LoadingStateSkeleton,
  SampleDataBadge,
  SectionHeading,
  StatusPill,
} from '../ui/DesignSystemPrimitives';

interface HomeScreenProps {
  user: UserProfile;
  healthStatus: HealthConnectStatus;
  lastSyncLabel: string;
  missingBpReading: boolean;
  screenState: ScreenDataState;
  medications: MedicationItem[];
  hydrationEntries: HydrationEntry[];
  hydrationConfig: HydrationConfig;
  activityHistory: ActivityHistoryRecord[];
  unreadNotifications: number;
  onNavigateTab: (tab: PrimaryTab) => void;
  onOpenSubScreen: (route: SubScreenRoute) => void;
  onQuickAddWater: (ml: number, label: string) => void;
  onMarkMedicationTaken: (id: string) => void;
  onTriggerSync: () => void;
  onResetScreenState: () => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  user,
  healthStatus,
  lastSyncLabel,
  missingBpReading,
  screenState,
  medications,
  hydrationEntries,
  hydrationConfig,
  activityHistory,
  unreadNotifications,
  onNavigateTab,
  onOpenSubScreen,
  onQuickAddWater,
  onMarkMedicationTaken,
  onTriggerSync,
  onResetScreenState,
}) => {
  const firstName = user.fullName.split(' ')[0] || 'There';
  const totalWaterMl = hydrationEntries.reduce((sum, e) => sum + e.amountMl, 0);
  const waterPercent = Math.min(
    100,
    Math.round((totalWaterMl / hydrationConfig.dailyGoalMl) * 100)
  );
  const takenMedsCount = medications.filter((m) => m.takenToday).length;
  const nextPendingMed = medications.find((m) => !m.takenToday && !m.skippedToday);
  const latestActivity = activityHistory[0];

  const hasSampleVitals = healthStatus === 'connected';

  const renderStatusSummary = () => {
    switch (healthStatus) {
      case 'connected':
        return {
          tone: 'teal' as const,
          label: 'Health Connect · Sample Preview',
          helper: `Last sync: ${lastSyncLabel}. Values below are clearly labeled prototype sample records.`,
        };
      case 'synchronizing':
        return {
          tone: 'sky' as const,
          label: 'Synchronizing...',
          helper: 'Reading permitted records from Android Health Connect...',
        };
      case 'permission_required':
        return {
          tone: 'amber' as const,
          label: 'Permission Required',
          helper: 'Grant Android Health Connect read access to display vitals and steps.',
        };
      case 'no_data':
        return {
          tone: 'slate' as const,
          label: 'Connected · No Readings Yet',
          helper: 'Health Connect is linked, but no measurements were recorded today.',
        };
      case 'sync_failed':
        return {
          tone: 'rose' as const,
          label: 'Sync Interrupted',
          helper: 'Could not refresh Health Connect records. Tap Health to retry.',
        };
      case 'not_connected':
      default:
        return {
          tone: 'slate' as const,
          label: 'Health Connect Not Linked',
          helper: 'Connect Android Health Connect to view synced vitals and daily steps.',
        };
    }
  };

  const statusMeta = renderStatusSummary();

  if (screenState === 'loading') {
    return (
      <div className="pb-6">
        <div className="px-4 pt-3 pb-2">
          <CaringMateWordmark showLegacyTag size="sm" />
        </div>
        <LoadingStateSkeleton label="Loading CaringMate home summary..." />
      </div>
    );
  }

  if (screenState === 'error') {
    return (
      <div className="p-4 space-y-4">
        <CaringMateWordmark showLegacyTag size="sm" />
        <ErrorStateCard
          title="Could not load daily dashboard"
          description="Simulated error state for Flutter error-boundary testing. Local care schedules remain safe."
          onRetry={onResetScreenState}
        />
      </div>
    );
  }

  return (
    <div className="space-y-5 px-4 pt-3 pb-6">
      {/* Top Brand & Welcome Header */}
      <div className="flex items-center justify-between gap-2">
        <CaringMateWordmark showLegacyTag size="sm" />
        <button
          type="button"
          onClick={() => onOpenSubScreen({ type: 'notifications' })}
          aria-label="Open Notification Centre"
          className="relative flex h-10 w-10 items-center justify-center rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-slate-700 dark:text-slate-200 hover:border-teal-500/50"
        >
          <Bell className="h-4 w-4" />
          {unreadNotifications > 0 && (
            <span className="absolute -top-1 -right-1 flex h-4 min-w-4 items-center justify-center rounded-full bg-rose-600 px-1 text-[10px] font-bold text-white">
              {unreadNotifications}
            </span>
          )}
        </button>
      </div>

      {/* Greeting & Honest Health Overview Banner */}
      <div className="rounded-2xl border border-teal-200/80 dark:border-teal-900/60 bg-gradient-to-br from-teal-50/90 via-white to-slate-50 dark:from-teal-950/40 dark:via-slate-900 dark:to-slate-900 p-4">
        <div className="flex items-start justify-between gap-2">
          <div>
            <p className="text-xs font-medium text-teal-800 dark:text-teal-300">
              Good morning, {firstName}
            </p>
            <h1 className="mt-0.5 text-lg font-bold tracking-tight text-slate-900 dark:text-white">
              Your Daily Health Overview
            </h1>
          </div>
          <HealthConnectBadgeIcon size={32} />
        </div>

        <div className="mt-3 flex flex-wrap items-center justify-between gap-2 border-t border-teal-200/60 dark:border-slate-800 pt-2.5">
          <StatusPill tone={statusMeta.tone}>
            {healthStatus === 'synchronizing' && (
              <RefreshCw className="h-3 w-3 animate-spin" />
            )}
            {statusMeta.label}
          </StatusPill>
          <button
            type="button"
            onClick={() =>
              healthStatus === 'connected'
                ? onTriggerSync()
                : onNavigateTab('health')
            }
            className="inline-flex items-center gap-1 text-xs font-semibold text-teal-700 dark:text-teal-400 hover:underline"
          >
            {healthStatus === 'connected' ? 'Refresh' : 'Setup Health Connect'}
            <ChevronRight className="h-3.5 w-3.5" />
          </button>
        </div>
        <p className="mt-1.5 text-[11px] leading-relaxed text-slate-600 dark:text-slate-400">
          {statusMeta.helper}
        </p>
      </div>

      {/* 4 Required Health Summary Cards: Heart Rate, SpO2, Steps, Blood Pressure */}
      <section aria-label="Health Summary Cards">
        <SectionHeading
          title="Health Vitals & Movement"
          subtitle={
            hasSampleVitals
              ? 'Synced via Android Health Connect (Sample)'
              : 'No invented readings — connect to populate'
          }
          actionLabel="Open Health"
          onAction={() => onNavigateTab('health')}
        />

        {screenState === 'empty' ? (
          <EmptyStateCard
            title="No health metrics recorded yet"
            description="Connect Android Health Connect or wear a compatible sensor to populate Heart Rate, SpO₂, Steps, and Blood Pressure."
            actionLabel="Restore Sample Preview"
            onAction={onResetScreenState}
          />
        ) : (
          <div className="grid grid-cols-2 gap-3">
            {/* 1. Heart Rate */}
            <AppCard onClick={() => onNavigateTab('health')} className="p-3.5">
              <div className="flex items-center justify-between">
                <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-rose-50 dark:bg-rose-950/60 text-rose-600 dark:text-rose-400">
                  <Heart className="h-4 w-4" />
                </div>
                {hasSampleVitals ? (
                  <span className="text-[10px] font-semibold text-teal-700 dark:text-teal-400">
                    Sample
                  </span>
                ) : (
                  <span className="text-[10px] font-medium text-slate-400">Unavailable</span>
                )}
              </div>
              <p className="mt-2.5 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Heart Rate
              </p>
              {hasSampleVitals ? (
                <div className="mt-1 flex items-baseline gap-1">
                  <span className="font-mono text-xl font-bold tabular-nums text-slate-900 dark:text-white">
                    72
                  </span>
                  <span className="text-xs font-medium text-slate-500">bpm</span>
                </div>
              ) : (
                <div className="mt-1">
                  <span className="font-mono text-lg font-bold text-slate-400 dark:text-slate-600">
                    -- bpm
                  </span>
                </div>
              )}
              <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400 truncate">
                {hasSampleVitals ? 'Resting · 09:40 AM' : 'No synced reading'}
              </p>
            </AppCard>

            {/* 2. Blood Oxygen (SpO2) */}
            <AppCard onClick={() => onNavigateTab('health')} className="p-3.5">
              <div className="flex items-center justify-between">
                <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-sky-50 dark:bg-sky-950/60 text-sky-600 dark:text-sky-400">
                  <Wind className="h-4 w-4" />
                </div>
                {hasSampleVitals ? (
                  <span className="text-[10px] font-semibold text-teal-700 dark:text-teal-400">
                    Sample
                  </span>
                ) : (
                  <span className="text-[10px] font-medium text-slate-400">Unavailable</span>
                )}
              </div>
              <p className="mt-2.5 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Blood Oxygen (SpO₂)
              </p>
              {hasSampleVitals ? (
                <div className="mt-1 flex items-baseline gap-1">
                  <span className="font-mono text-xl font-bold tabular-nums text-slate-900 dark:text-white">
                    98
                  </span>
                  <span className="text-xs font-medium text-slate-500">%</span>
                </div>
              ) : (
                <div className="mt-1">
                  <span className="font-mono text-lg font-bold text-slate-400 dark:text-slate-600">
                    -- %
                  </span>
                </div>
              )}
              <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400 truncate">
                {hasSampleVitals ? 'Spot check · 08:15 AM' : 'No synced reading'}
              </p>
            </AppCard>

            {/* 3. Steps */}
            <AppCard onClick={() => onNavigateTab('health')} className="p-3.5">
              <div className="flex items-center justify-between">
                <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-emerald-50 dark:bg-emerald-950/60 text-emerald-600 dark:text-emerald-400">
                  <Footprints className="h-4 w-4" />
                </div>
                {hasSampleVitals ? (
                  <span className="text-[10px] font-semibold text-teal-700 dark:text-teal-400">
                    Sample
                  </span>
                ) : (
                  <span className="text-[10px] font-medium text-slate-400">Unavailable</span>
                )}
              </div>
              <p className="mt-2.5 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Steps
              </p>
              {hasSampleVitals ? (
                <>
                  <div className="mt-1 flex items-baseline gap-1">
                    <span className="font-mono text-xl font-bold tabular-nums text-slate-900 dark:text-white">
                      6,420
                    </span>
                    <span className="text-[11px] font-medium text-slate-500">/ 8k</span>
                  </div>
                  <div className="mt-1.5 h-1.5 w-full overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
                    <div className="h-full w-[80%] rounded-full bg-emerald-600 dark:bg-emerald-500" />
                  </div>
                </>
              ) : (
                <>
                  <div className="mt-1">
                    <span className="font-mono text-lg font-bold text-slate-400 dark:text-slate-600">
                      -- steps
                    </span>
                  </div>
                  <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400 truncate">
                    Connect step source
                  </p>
                </>
              )}
            </AppCard>

            {/* 4. Blood Pressure */}
            <AppCard onClick={() => onNavigateTab('health')} className="p-3.5">
              <div className="flex items-center justify-between">
                <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-indigo-50 dark:bg-indigo-950/60 text-indigo-600 dark:text-indigo-400">
                  <Gauge className="h-4 w-4" />
                </div>
                {hasSampleVitals && !missingBpReading ? (
                  <span className="text-[10px] font-semibold text-teal-700 dark:text-teal-400">
                    Sample
                  </span>
                ) : (
                  <span className="text-[10px] font-medium text-amber-600 dark:text-amber-400">
                    No cuff data
                  </span>
                )}
              </div>
              <p className="mt-2.5 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Blood Pressure
              </p>
              {hasSampleVitals && !missingBpReading ? (
                <div className="mt-1 flex items-baseline gap-1">
                  <span className="font-mono text-lg font-bold tabular-nums text-slate-900 dark:text-white">
                    121/78
                  </span>
                  <span className="text-[11px] font-medium text-slate-500">mmHg</span>
                </div>
              ) : (
                <div className="mt-1">
                  <span className="font-mono text-lg font-bold text-slate-400 dark:text-slate-600">
                    -- / --
                  </span>
                </div>
              )}
              <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400 truncate">
                {hasSampleVitals && !missingBpReading
                  ? 'Morning · 08:05 AM'
                  : 'No recent BP record'}
              </p>
            </AppCard>
          </div>
        )}
      </section>

      {/* Quick-Access Actions */}
      <section aria-label="Quick Actions">
        <SectionHeading title="Quick Actions" subtitle="Everyday care & assistance" />
        <div className="grid grid-cols-4 gap-2">
          <button
            type="button"
            onClick={() => onQuickAddWater(250, 'Quick 250ml Glass')}
            className="flex flex-col items-center justify-center gap-1.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-2 py-3 text-center hover:border-sky-500/50 active:scale-[0.98]"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-sky-50 dark:bg-sky-950/60 text-sky-600 dark:text-sky-400">
              <Droplets className="h-4 w-4" />
            </div>
            <span className="text-[11px] font-semibold text-slate-800 dark:text-slate-200 leading-tight">
              +250 ml
            </span>
          </button>

          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'medication_form', mode: 'add' })}
            className="flex flex-col items-center justify-center gap-1.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-2 py-3 text-center hover:border-teal-500/50 active:scale-[0.98]"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
              <Pill className="h-4 w-4" />
            </div>
            <span className="text-[11px] font-semibold text-slate-800 dark:text-slate-200 leading-tight">
              Add Med
            </span>
          </button>

          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'activities_catalog' })}
            className="flex flex-col items-center justify-center gap-1.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-2 py-3 text-center hover:border-emerald-500/50 active:scale-[0.98]"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-emerald-50 dark:bg-emerald-950/60 text-emerald-600 dark:text-emerald-400">
              <Play className="h-4 w-4" />
            </div>
            <span className="text-[11px] font-semibold text-slate-800 dark:text-slate-200 leading-tight">
              Activity
            </span>
          </button>

          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'hospitals_list' })}
            className="flex flex-col items-center justify-center gap-1.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-2 py-3 text-center hover:border-indigo-500/50 active:scale-[0.98]"
          >
            <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-indigo-50 dark:bg-indigo-950/60 text-indigo-600 dark:text-indigo-400">
              <Building2 className="h-4 w-4" />
            </div>
            <span className="text-[11px] font-semibold text-slate-800 dark:text-slate-200 leading-tight">
              Hospitals
            </span>
          </button>
        </div>

        {/* Calm Emergency Assistance Quick Strip */}
        <button
          type="button"
          onClick={() => onOpenSubScreen({ type: 'emergency_sos' })}
          className="mt-2.5 flex w-full items-center justify-between rounded-2xl border border-rose-200 dark:border-rose-900/70 bg-rose-50/80 dark:bg-rose-950/35 px-3.5 py-2.5 text-left hover:bg-rose-100/70 dark:hover:bg-rose-950/55"
        >
          <div className="flex items-center gap-2.5">
            <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-rose-600 text-white">
              <PhoneCall className="h-4 w-4" />
            </div>
            <div>
              <p className="text-xs font-bold text-rose-950 dark:text-rose-200">
                Emergency SOS & Contacts
              </p>
              <p className="text-[11px] text-rose-800/80 dark:text-rose-300/80">
                Quick access to emergency assistance & medical ID
              </p>
            </div>
          </div>
          <ChevronRight className="h-4 w-4 text-rose-700 dark:text-rose-400" />
        </button>
      </section>

      {/* Daily Health & Wellness Summaries (Medication, Hydration, Movement — NO Caregiver Network) */}
      <section aria-label="Daily Care & Wellness Summaries" className="space-y-3">
        <SectionHeading
          title="Daily Wellness Summary"
          subtitle="Medications, hydration, and active sessions"
          actionLabel="Care Hub"
          onAction={() => onNavigateTab('care')}
        />

        {/* Medication Summary Card */}
        <AppCard className="p-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
                <Pill className="h-4 w-4" />
              </div>
              <div>
                <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                  Medication Schedule
                </h3>
                <p className="text-[11px] text-slate-500 dark:text-slate-400">
                  {takenMedsCount} of {medications.length} scheduled doses taken today
                </p>
              </div>
            </div>
            <button
              type="button"
              onClick={() => onNavigateTab('care')}
              className="text-xs font-semibold text-teal-700 dark:text-teal-400 hover:underline"
            >
              View All
            </button>
          </div>

          {nextPendingMed ? (
            <div className="mt-3 flex items-center justify-between gap-2 rounded-xl border border-slate-200/80 dark:border-slate-800 bg-slate-50/80 dark:bg-slate-800/50 p-2.5">
              <div className="min-w-0">
                <div className="flex items-center gap-1.5">
                  <AlertCircle className="h-3.5 w-3.5 text-amber-600 dark:text-amber-400 shrink-0" />
                  <span className="truncate text-xs font-bold text-slate-900 dark:text-white">
                    Next: {nextPendingMed.name} ({nextPendingMed.dosage})
                  </span>
                </div>
                <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                  {nextPendingMed.nextDoseTime} · {nextPendingMed.instruction}
                </p>
              </div>
              <button
                type="button"
                onClick={() => onMarkMedicationTaken(nextPendingMed.id)}
                className="shrink-0 rounded-lg bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 px-3 py-1.5 text-[11px] font-semibold text-white"
              >
                Mark Taken
              </button>
            </div>
          ) : (
            <div className="mt-3 flex items-center gap-2 rounded-xl bg-emerald-50/80 dark:bg-emerald-950/30 px-3 py-2 text-xs font-medium text-emerald-800 dark:text-emerald-300">
              <CheckCircle2 className="h-4 w-4 shrink-0" />
              All scheduled medications completed for today.
            </div>
          )}
        </AppCard>

        {/* Hydration Summary Card */}
        <AppCard onClick={() => onNavigateTab('care')} className="p-4">
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-sky-50 dark:bg-sky-950/60 text-sky-600 dark:text-sky-400">
                <Droplets className="h-4 w-4" />
              </div>
              <div>
                <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                  Hydration Progress
                </h3>
                <p className="font-mono text-[11px] text-slate-500 dark:text-slate-400 tabular-nums">
                  {totalWaterMl.toLocaleString()} / {hydrationConfig.dailyGoalMl.toLocaleString()} ml ({waterPercent}%)
                </p>
              </div>
            </div>
            <span className="rounded-lg bg-sky-50 dark:bg-sky-950/60 px-2.5 py-1 text-[11px] font-bold text-sky-700 dark:text-sky-300 tabular-nums">
              {waterPercent}%
            </span>
          </div>
          <div className="mt-3 h-2 w-full overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
            <div
              className="h-full rounded-full bg-sky-600 dark:bg-sky-500 transition-all duration-300"
              style={{ width: `${waterPercent}%` }}
            />
          </div>
        </AppCard>

        {/* Recent Physical Activity Summary Card */}
        <AppCard
          onClick={() => onOpenSubScreen({ type: 'activity_history' })}
          className="p-4"
        >
          <div className="flex items-center justify-between gap-2">
            <div className="flex items-center gap-2.5">
              <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-emerald-50 dark:bg-emerald-950/60 text-emerald-600 dark:text-emerald-400">
                <Activity className="h-4 w-4" />
              </div>
              <div>
                <div className="flex items-center gap-2">
                  <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                    Recent Movement
                  </h3>
                  {latestActivity?.isSamplePreview && (
                    <SampleDataBadge label="Sample" />
                  )}
                </div>
                <p className="text-[11px] text-slate-500 dark:text-slate-400">
                  {latestActivity
                    ? `${latestActivity.activityName} · ${Math.round(
                        latestActivity.durationSeconds / 60
                      )} min (${latestActivity.completedAt})`
                    : 'No sessions logged yet today'}
                </p>
              </div>
            </div>
            <ChevronRight className="h-4 w-4 text-slate-400" />
          </div>
        </AppCard>
      </section>
    </div>
  );
};
