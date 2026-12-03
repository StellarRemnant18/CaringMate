import React, { useState } from 'react';
import {
  AlertTriangle,
  Check,
  CheckCircle2,
  Clock,
  Flame,
  Footprints,
  Gauge,
  Heart,
  Info,
  Link2Off,
  Moon,
  RefreshCw,
  Route,
  ShieldAlert,
  SlidersHorizontal,
  Wind,
} from 'lucide-react';
import {
  HealthConnectStatus,
  HealthMetricKey,
  ScreenDataState,
  SubScreenRoute,
  TrendPeriod,
} from '../../types/caringMate';
import {
  SAMPLE_HEALTH_HISTORY_LOGS,
  SAMPLE_HEALTH_TRENDS,
} from '../../data/mockPrototypeData';
import { HealthConnectBadgeIcon } from '../brand/CaringMateLogo';
import {
  AppCard,
  EmptyStateCard,
  ErrorStateCard,
  LoadingStateSkeleton,
  SampleDataBadge,
  SectionHeading,
  StatusPill,
  SubScreenHeader,
} from '../ui/DesignSystemPrimitives';

interface HealthScreenProps {
  healthStatus: HealthConnectStatus;
  onChangeHealthStatus: (status: HealthConnectStatus) => void;
  lastSyncLabel: string;
  missingBpReading: boolean;
  screenState: ScreenDataState;
  subScreen: SubScreenRoute;
  onOpenSubScreen: (route: SubScreenRoute) => void;
  onTriggerSync: () => void;
  onResetScreenState: () => void;
}

const HC_STATE_OPTIONS: { id: HealthConnectStatus; label: string }[] = [
  { id: 'connected', label: 'Connected' },
  { id: 'not_connected', label: 'Not Connected' },
  { id: 'permission_required', label: 'Permission Req.' },
  { id: 'no_data', label: 'No Data' },
  { id: 'synchronizing', label: 'Synchronizing' },
  { id: 'sync_failed', label: 'Sync Failed' },
];

export const HealthConnectPermissionsSubScreen: React.FC<{
  healthStatus: HealthConnectStatus;
  onChangeHealthStatus: (status: HealthConnectStatus) => void;
  onBack: () => void;
}> = ({ healthStatus, onChangeHealthStatus, onBack }) => {
  const [permissions, setPermissions] = useState({
    stepsAndDistance: true,
    heartRate: true,
    bloodOxygen: true,
    bloodPressure: true,
    sleepAndEnergy: true,
  });

  const toggle = (key: keyof typeof permissions) =>
    setPermissions((prev) => ({ ...prev, [key]: !prev[key] }));

  const allDisabled = Object.values(permissions).every((v) => !v);

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Health Connect Access"
        subtitle="Android System Health Data Integration"
        onBack={onBack}
      />
      <div className="p-4 space-y-4">
        <AppCard className="p-4">
          <div className="flex items-start gap-3">
            <HealthConnectBadgeIcon size={38} />
            <div>
              <h2 className="text-sm font-bold text-slate-900 dark:text-white">
                Vendor-Neutral Android Health Connect
              </h2>
              <p className="mt-1 text-xs leading-relaxed text-slate-600 dark:text-slate-400">
                CaringMate uses Android Health Connect as a unified, privacy-controlled bridge
                for compatible health apps and wearables—without requiring any brand-specific
                companion app.
              </p>
            </div>
          </div>
        </AppCard>

        <div>
          <SectionHeading
            title="Permitted Record Types (Read-Only)"
            subtitle="Prototype UI preview — native Android permission sheet runs in Flutter"
          />
          <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-100 dark:divide-slate-800">
            {[
              {
                key: 'stepsAndDistance' as const,
                label: 'Steps & Walking/Running Distance',
                desc: 'StepsRecord, DistanceRecord',
              },
              {
                key: 'heartRate' as const,
                label: 'Heart Rate & Resting Heart Rate',
                desc: 'HeartRateRecord, RestingHeartRateRecord',
              },
              {
                key: 'bloodOxygen' as const,
                label: 'Blood Oxygen Saturation (SpO₂)',
                desc: 'OxygenSaturationRecord',
              },
              {
                key: 'bloodPressure' as const,
                label: 'Blood Pressure',
                desc: 'BloodPressureRecord (Systolic / Diastolic)',
              },
              {
                key: 'sleepAndEnergy' as const,
                label: 'Sleep Session & Active Energy',
                desc: 'SleepSessionRecord, ActiveCaloriesBurnedRecord',
              },
            ].map((item) => {
              const active = permissions[item.key];
              return (
                <div
                  key={item.key}
                  className="flex items-center justify-between gap-3 px-4 py-3"
                >
                  <div>
                    <p className="text-xs font-bold text-slate-900 dark:text-white">
                      {item.label}
                    </p>
                    <p className="font-mono text-[10px] text-slate-500 dark:text-slate-400">
                      {item.desc}
                    </p>
                  </div>
                  <button
                    type="button"
                    role="switch"
                    aria-checked={active}
                    onClick={() => toggle(item.key)}
                    className={`relative h-6 w-11 shrink-0 rounded-full transition-colors ${
                      active ? 'bg-teal-600' : 'bg-slate-300 dark:bg-slate-700'
                    }`}
                  >
                    <span
                      className={`block h-5 w-5 rounded-full bg-white shadow-xs transition-transform ${
                        active ? 'translate-x-5.5' : 'translate-x-0.5'
                      }`}
                    />
                  </button>
                </div>
              );
            })}
          </div>
        </div>

        <div className="rounded-xl border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-900/70 p-3 text-[11px] leading-relaxed text-slate-600 dark:text-slate-400">
          <strong className="font-semibold text-slate-800 dark:text-slate-200">
            Unsupported measurements policy:
          </strong>{' '}
          ECG waveforms, continuous cuffless blood glucose, and core body temperature are not
          requested or shown as available in CaringMate.
        </div>

        <div className="flex gap-2.5 pt-1">
          <button
            type="button"
            onClick={() => {
              onChangeHealthStatus(allDisabled ? 'permission_required' : 'connected');
              onBack();
            }}
            className="flex-1 rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 py-3 text-xs font-bold text-white"
          >
            Save Permission State
          </button>
          {healthStatus !== 'not_connected' && (
            <button
              type="button"
              onClick={() => {
                onChangeHealthStatus('not_connected');
                onBack();
              }}
              className="rounded-xl border border-rose-200 dark:border-rose-900/60 bg-rose-50 dark:bg-rose-950/40 px-4 py-3 text-xs font-bold text-rose-700 dark:text-rose-300"
            >
              Disconnect
            </button>
          )}
        </div>
      </div>
    </div>
  );
};

export const HealthScreen: React.FC<HealthScreenProps> = ({
  healthStatus,
  onChangeHealthStatus,
  lastSyncLabel,
  missingBpReading,
  screenState,
  subScreen,
  onOpenSubScreen,
  onTriggerSync,
  onResetScreenState,
}) => {
  const [selectedMetric, setSelectedMetric] = useState<HealthMetricKey>('steps');
  const [trendPeriod, setTrendPeriod] = useState<TrendPeriod>('weekly');

  if (subScreen.type === 'health_permissions') {
    return (
      <HealthConnectPermissionsSubScreen
        healthStatus={healthStatus}
        onChangeHealthStatus={onChangeHealthStatus}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  if (screenState === 'loading') {
    return <LoadingStateSkeleton label="Loading Health Connect dashboard..." />;
  }

  if (screenState === 'error') {
    return (
      <div className="p-4">
        <ErrorStateCard
          title="Health dashboard failed to render"
          description="Simulated screen-level error state. Retry to restore the Health Connect interface."
          onRetry={onResetScreenState}
        />
      </div>
    );
  }

  const hasData = healthStatus === 'connected' && screenState !== 'empty';
  const currentTrendSet = SAMPLE_HEALTH_TRENDS[selectedMetric];
  const chartPoints = currentTrendSet[trendPeriod];
  const maxVal = Math.max(...chartPoints.map((d) => d.value), 1);

  return (
    <div className="space-y-5 px-4 pt-3 pb-6">
      {/* Header */}
      <div className="flex items-start justify-between gap-2">
        <div>
          <h1 className="text-lg font-bold tracking-tight text-slate-900 dark:text-white">
            Personal Health
          </h1>
          <p className="text-xs text-slate-500 dark:text-slate-400">
            Android Health Connect · Vitals, Steps &amp; Trends
          </p>
        </div>
        <button
          type="button"
          onClick={() => onOpenSubScreen({ type: 'health_permissions' })}
          className="inline-flex items-center gap-1.5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-3 py-2 text-xs font-semibold text-slate-700 dark:text-slate-200 hover:border-teal-500/50"
        >
          <SlidersHorizontal className="h-3.5 w-3.5 text-teal-600 dark:text-teal-400" />
          Permissions
        </button>
      </div>

      {/* Interactive 6-State Simulator Strip for Prototype Review */}
      <div className="rounded-2xl border border-slate-200/90 dark:border-slate-800 bg-slate-100/80 dark:bg-slate-900/70 p-2.5">
        <div className="mb-1.5 flex items-center justify-between px-1">
          <span className="text-[10px] font-bold tracking-wider uppercase text-slate-500 dark:text-slate-400">
            Prototype State Switcher · Health Connect
          </span>
          <span className="text-[10px] font-medium text-teal-700 dark:text-teal-400">
            6 Required States
          </span>
        </div>
        <div className="flex gap-1.5 overflow-x-auto pb-1 mobile-scroll">
          {HC_STATE_OPTIONS.map((opt) => {
            const active = healthStatus === opt.id;
            return (
              <button
                key={opt.id}
                type="button"
                onClick={() => onChangeHealthStatus(opt.id)}
                className={`shrink-0 rounded-lg px-2.5 py-1.5 text-[11px] font-semibold transition-colors ${
                  active
                    ? 'bg-teal-700 text-white shadow-xs dark:bg-teal-600'
                    : 'bg-white dark:bg-slate-800 text-slate-600 dark:text-slate-300 hover:bg-slate-50'
                }`}
              >
                {opt.label}
              </button>
            );
          })}
        </div>
      </div>

      {/* Health Connect Connection & Synchronization Status Card */}
      <AppCard className="p-4">
        <div className="flex items-start justify-between gap-3">
          <div className="flex items-start gap-3">
            <HealthConnectBadgeIcon size={36} />
            <div>
              <div className="flex flex-wrap items-center gap-2">
                <h2 className="text-sm font-bold text-slate-900 dark:text-white">
                  Health Connect
                </h2>
                {healthStatus === 'connected' && (
                  <StatusPill tone="emerald">
                    <Check className="h-3 w-3" /> Connected
                  </StatusPill>
                )}
                {healthStatus === 'not_connected' && (
                  <StatusPill tone="slate">
                    <Link2Off className="h-3 w-3" /> Not Connected
                  </StatusPill>
                )}
                {healthStatus === 'permission_required' && (
                  <StatusPill tone="amber">
                    <ShieldAlert className="h-3 w-3" /> Permission Required
                  </StatusPill>
                )}
                {healthStatus === 'no_data' && (
                  <StatusPill tone="slate">No Data Available</StatusPill>
                )}
                {healthStatus === 'synchronizing' && (
                  <StatusPill tone="sky">
                    <RefreshCw className="h-3 w-3 animate-spin" /> Synchronizing
                  </StatusPill>
                )}
                {healthStatus === 'sync_failed' && (
                  <StatusPill tone="rose">
                    <AlertTriangle className="h-3 w-3" /> Sync Failed
                  </StatusPill>
                )}
              </div>
              <p className="mt-1 flex items-center gap-1.5 text-[11px] text-slate-500 dark:text-slate-400">
                <Clock className="h-3 w-3" />
                <span>
                  Last sync:{' '}
                  {healthStatus === 'not_connected' ? 'Never connected' : lastSyncLabel}
                </span>
              </p>
            </div>
          </div>
        </div>

        {/* Contextual State Body & Actions */}
        <div className="mt-3 border-t border-slate-100 dark:border-slate-800 pt-3">
          {healthStatus === 'connected' && (
            <div className="flex items-center justify-between gap-2">
              <div className="flex items-center gap-1.5">
                <SampleDataBadge label="Sample Preview Records" />
              </div>
              <button
                type="button"
                onClick={onTriggerSync}
                className="inline-flex items-center gap-1.5 rounded-xl bg-teal-50 dark:bg-teal-950/60 px-3 py-1.5 text-xs font-semibold text-teal-800 dark:text-teal-300 hover:bg-teal-100"
              >
                <RefreshCw className="h-3.5 w-3.5" />
                Sync Now
              </button>
            </div>
          )}

          {healthStatus === 'not_connected' && (
            <div className="space-y-2.5">
              <p className="text-xs text-slate-600 dark:text-slate-400">
                Link Android Health Connect to synchronize steps, distance, heart rate, blood
                oxygen, and blood pressure from any compatible sensor or health app.
              </p>
              <button
                type="button"
                onClick={() => onChangeHealthStatus('connected')}
                className="w-full rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 py-2.5 text-xs font-bold text-white"
              >
                Connect Health Connect
              </button>
            </div>
          )}

          {healthStatus === 'permission_required' && (
            <div className="space-y-2.5">
              <p className="text-xs text-amber-800 dark:text-amber-300">
                Health Connect is installed, but read permissions for vitals and activity have
                not been granted yet.
              </p>
              <button
                type="button"
                onClick={() => onOpenSubScreen({ type: 'health_permissions' })}
                className="w-full rounded-xl bg-amber-600 hover:bg-amber-700 py-2.5 text-xs font-bold text-white"
              >
                Review &amp; Grant Permissions
              </button>
            </div>
          )}

          {healthStatus === 'no_data' && (
            <div className="flex items-center justify-between gap-2">
              <p className="text-xs text-slate-600 dark:text-slate-400">
                Connected with read access, but zero measurements exist in the selected window.
              </p>
              <button
                type="button"
                onClick={onTriggerSync}
                className="shrink-0 rounded-xl border border-slate-200 dark:border-slate-700 px-3 py-1.5 text-xs font-semibold text-slate-700 dark:text-slate-200"
              >
                Check Again
              </button>
            </div>
          )}

          {healthStatus === 'synchronizing' && (
            <div className="space-y-2">
              <p className="text-xs text-sky-800 dark:text-sky-300">
                Querying permitted Android Health Connect record buckets...
              </p>
              <div className="h-1.5 w-full overflow-hidden rounded-full bg-sky-100 dark:bg-sky-950">
                <div className="h-full w-2/3 animate-pulse rounded-full bg-sky-600 dark:bg-sky-400" />
              </div>
            </div>
          )}

          {healthStatus === 'sync_failed' && (
            <div className="flex items-center justify-between gap-3">
              <p className="text-xs text-rose-700 dark:text-rose-300">
                Health Connect query timed out or service is temporarily unavailable.
              </p>
              <button
                type="button"
                onClick={onTriggerSync}
                className="shrink-0 rounded-xl bg-rose-600 hover:bg-rose-700 px-3.5 py-2 text-xs font-bold text-white"
              >
                Retry Sync
              </button>
            </div>
          )}
        </div>
      </AppCard>

      {/* Core Measurements Grid */}
      <section aria-label="Core Health Measurements">
        <SectionHeading
          title="Core Measurements"
          subtitle={
            hasData
              ? 'Tap any metric to inspect trend curves below'
              : 'Measurements remain blank until synced'
          }
        />

        {screenState === 'empty' ? (
          <EmptyStateCard
            title="Empty health view"
            description="No measurements loaded in this preview state."
            actionLabel="Restore Default View"
            onAction={onResetScreenState}
          />
        ) : (
          <div className="grid grid-cols-2 gap-2.5">
            {/* Heart Rate */}
            <AppCard
              onClick={() => setSelectedMetric('heartRate')}
              className={`p-3.5 ${
                selectedMetric === 'heartRate'
                  ? 'ring-2 ring-teal-600 dark:ring-teal-400'
                  : ''
              }`}
            >
              <div className="flex items-center justify-between">
                <Heart className="h-4 w-4 text-rose-600 dark:text-rose-400" />
                <span className="text-[10px] font-medium text-slate-400">
                  {hasData ? '09:40 AM' : '--'}
                </span>
              </div>
              <p className="mt-2 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Heart Rate
              </p>
              <p className="mt-0.5 font-mono text-lg font-bold tabular-nums text-slate-900 dark:text-white">
                {hasData ? '72 bpm' : '-- bpm'}
              </p>
            </AppCard>

            {/* SpO2 */}
            <AppCard
              onClick={() => setSelectedMetric('spo2')}
              className={`p-3.5 ${
                selectedMetric === 'spo2'
                  ? 'ring-2 ring-teal-600 dark:ring-teal-400'
                  : ''
              }`}
            >
              <div className="flex items-center justify-between">
                <Wind className="h-4 w-4 text-sky-600 dark:text-sky-400" />
                <span className="text-[10px] font-medium text-slate-400">
                  {hasData ? '08:15 AM' : '--'}
                </span>
              </div>
              <p className="mt-2 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Blood Oxygen (SpO₂)
              </p>
              <p className="mt-0.5 font-mono text-lg font-bold tabular-nums text-slate-900 dark:text-white">
                {hasData ? '98 %' : '-- %'}
              </p>
            </AppCard>

            {/* Blood Pressure */}
            <AppCard
              onClick={() => setSelectedMetric('bloodPressure')}
              className={`p-3.5 ${
                selectedMetric === 'bloodPressure'
                  ? 'ring-2 ring-teal-600 dark:ring-teal-400'
                  : ''
              }`}
            >
              <div className="flex items-center justify-between">
                <Gauge className="h-4 w-4 text-indigo-600 dark:text-indigo-400" />
                <span className="text-[10px] font-medium text-slate-400">
                  {hasData && !missingBpReading ? '08:05 AM' : 'No record'}
                </span>
              </div>
              <p className="mt-2 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Blood Pressure
              </p>
              <p className="mt-0.5 font-mono text-lg font-bold tabular-nums text-slate-900 dark:text-white">
                {hasData && !missingBpReading ? '121/78' : '-- / --'}
              </p>
            </AppCard>

            {/* Steps */}
            <AppCard
              onClick={() => setSelectedMetric('steps')}
              className={`p-3.5 ${
                selectedMetric === 'steps'
                  ? 'ring-2 ring-teal-600 dark:ring-teal-400'
                  : ''
              }`}
            >
              <div className="flex items-center justify-between">
                <Footprints className="h-4 w-4 text-emerald-600 dark:text-emerald-400" />
                <span className="text-[10px] font-medium text-slate-400">
                  {hasData ? '80% goal' : '--'}
                </span>
              </div>
              <p className="mt-2 text-xs font-semibold text-slate-600 dark:text-slate-400">
                Steps
              </p>
              <p className="mt-0.5 font-mono text-lg font-bold tabular-nums text-slate-900 dark:text-white">
                {hasData ? '6,420' : '--'}
              </p>
            </AppCard>

            {/* Walking & Running Distance (Full Width) */}
            <AppCard
              onClick={() => setSelectedMetric('distance')}
              className={`col-span-2 p-3.5 ${
                selectedMetric === 'distance'
                  ? 'ring-2 ring-teal-600 dark:ring-teal-400'
                  : ''
              }`}
            >
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-2.5">
                  <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
                    <Route className="h-4 w-4" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-slate-900 dark:text-white">
                      Walking &amp; Running Distance
                    </p>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      Health Connect DistanceRecord
                    </p>
                  </div>
                </div>
                <div className="text-right">
                  <p className="font-mono text-lg font-bold tabular-nums text-slate-900 dark:text-white">
                    {hasData ? '4.6 km' : '-- km'}
                  </p>
                  {hasData && (
                    <p className="text-[10px] text-teal-700 dark:text-teal-400 font-semibold">
                      Sample Preview
                    </p>
                  )}
                </div>
              </div>
            </AppCard>
          </div>
        )}
      </section>

      {/* Daily, Weekly, and Monthly Trends */}
      <section aria-label="Health Trends">
        <SectionHeading
          title="Health Trends"
          subtitle="Daily, weekly, and monthly progression"
        />
        <AppCard className="p-4">
          {/* Period Selector */}
          <div className="flex items-center justify-between gap-2 mb-3">
            <div className="inline-flex rounded-xl bg-slate-100 dark:bg-slate-800 p-1">
              {(['daily', 'weekly', 'monthly'] as TrendPeriod[]).map((period) => (
                <button
                  key={period}
                  type="button"
                  onClick={() => setTrendPeriod(period)}
                  className={`rounded-lg px-3 py-1 text-xs font-semibold capitalize transition-colors ${
                    trendPeriod === period
                      ? 'bg-white dark:bg-slate-900 text-teal-700 dark:text-teal-300 shadow-xs'
                      : 'text-slate-600 dark:text-slate-400'
                  }`}
                >
                  {period}
                </button>
              ))}
            </div>
            {hasData && <SampleDataBadge label="Sample" />}
          </div>

          {/* Metric Pills */}
          <div className="flex gap-1.5 overflow-x-auto pb-2 mobile-scroll">
            {[
              { key: 'steps' as const, label: 'Steps' },
              { key: 'heartRate' as const, label: 'Heart Rate' },
              { key: 'spo2' as const, label: 'SpO₂' },
              { key: 'bloodPressure' as const, label: 'Blood Pressure' },
              { key: 'distance' as const, label: 'Distance' },
            ].map((m) => (
              <button
                key={m.key}
                type="button"
                onClick={() => setSelectedMetric(m.key)}
                className={`shrink-0 rounded-full border px-2.5 py-1 text-[11px] font-semibold ${
                  selectedMetric === m.key
                    ? 'border-teal-600 bg-teal-50 text-teal-800 dark:border-teal-500 dark:bg-teal-950/60 dark:text-teal-300'
                    : 'border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-400'
                }`}
              >
                {m.label}
              </button>
            ))}
          </div>

          {hasData && !(selectedMetric === 'bloodPressure' && missingBpReading) ? (
            <div className="mt-3">
              <div className="flex items-baseline justify-between mb-3">
                <div>
                  <p className="text-xs font-bold text-slate-900 dark:text-white">
                    {currentTrendSet.label}
                  </p>
                  <p className="text-[11px] text-slate-500 dark:text-slate-400">
                    Range: {currentTrendSet.summaryRange}
                  </p>
                </div>
                <span className="font-mono text-xs font-bold text-teal-700 dark:text-teal-400">
                  {currentTrendSet.summaryAvg}
                </span>
              </div>

              {/* Accessible Bar Visualization */}
              <div className="flex h-36 items-end justify-between gap-2 rounded-xl bg-slate-50 dark:bg-slate-800/50 px-3 pt-5 pb-2">
                {chartPoints.map((pt) => {
                  const pct = Math.max(16, Math.round((pt.value / maxVal) * 100));
                  return (
                    <div
                      key={pt.label}
                      className="flex flex-1 flex-col items-center justify-end h-full gap-1.5"
                    >
                      <span className="font-mono text-[9px] font-semibold text-slate-500 dark:text-slate-400 tabular-nums">
                        {pt.secondary ? `${pt.value}/${pt.secondary}` : pt.value}
                      </span>
                      <div className="flex w-full max-w-[26px] items-end justify-center flex-1">
                        <div
                          className="w-full rounded-t-md bg-teal-600 dark:bg-teal-500 transition-all duration-300"
                          style={{ height: `${pct}%` }}
                        />
                      </div>
                      <span className="text-[10px] font-medium text-slate-500 dark:text-slate-400">
                        {pt.label}
                      </span>
                    </div>
                  );
                })}
              </div>
            </div>
          ) : (
            <div className="mt-3 rounded-xl border border-dashed border-slate-200 dark:border-slate-800 py-8 px-4 text-center">
              <p className="text-xs font-semibold text-slate-700 dark:text-slate-300">
                No trend points available
              </p>
              <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400">
                {healthStatus === 'connected' && missingBpReading
                  ? 'Blood pressure cuff readings have not been recorded in this period.'
                  : 'Connect and sync Android Health Connect to plot daily, weekly, and monthly trends.'}
              </p>
            </div>
          )}
        </AppCard>
      </section>

      {/* Additional Supported Health Connect Measurements (Strict: No unsupported claims, no vendor branding) */}
      <section aria-label="Additional Health Connect Records">
        <SectionHeading
          title="Other Health Connect Records"
          subtitle="Standard Android record types supported by CaringMate"
        />
        <div className="space-y-2">
          {[
            {
              icon: Moon,
              label: 'Sleep Duration',
              recordType: 'SleepSessionRecord',
              val: hasData ? '7h 18m' : '--',
              sub: hasData ? 'Last night · Sample' : 'No synced session',
            },
            {
              icon: Flame,
              label: 'Active Calories Burned',
              recordType: 'ActiveCaloriesBurnedRecord',
              val: hasData ? '310 kcal' : '--',
              sub: hasData ? 'Today · Sample' : 'No synced record',
            },
            {
              icon: Heart,
              label: 'Resting Heart Rate',
              recordType: 'RestingHeartRateRecord',
              val: hasData ? '65 bpm' : '--',
              sub: hasData ? '7-day baseline · Sample' : 'No synced record',
            },
          ].map((item) => {
            const Icon = item.icon;
            return (
              <AppCard key={item.label} className="flex items-center justify-between p-3.5">
                <div className="flex items-center gap-3">
                  <div className="flex h-9 w-9 items-center justify-center rounded-xl bg-slate-100 dark:bg-slate-800 text-slate-700 dark:text-slate-300">
                    <Icon className="h-4 w-4" />
                  </div>
                  <div>
                    <p className="text-xs font-bold text-slate-900 dark:text-white">
                      {item.label}
                    </p>
                    <p className="font-mono text-[10px] text-slate-500 dark:text-slate-400">
                      {item.recordType}
                    </p>
                  </div>
                </div>
                <div className="text-right">
                  <p className="font-mono text-sm font-bold text-slate-900 dark:text-white tabular-nums">
                    {item.val}
                  </p>
                  <p className="text-[10px] text-slate-500 dark:text-slate-400">{item.sub}</p>
                </div>
              </AppCard>
            );
          })}
        </div>

        <div className="mt-2.5 flex items-start gap-2 rounded-xl bg-slate-100 dark:bg-slate-900 px-3 py-2.5 text-[11px] text-slate-600 dark:text-slate-400">
          <Info className="h-4 w-4 shrink-0 text-teal-600 dark:text-teal-400 mt-0.5" />
          <span>
            Vendor-neutral architecture: CaringMate syncs exclusively via Android Health
            Connect without brand-specific smartwatch dependencies.
          </span>
        </div>
      </section>

      {/* Health History */}
      <section aria-label="Health History">
        <SectionHeading
          title="Health History"
          subtitle="Recent measurement log"
        />
        {hasData ? (
          <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-100 dark:divide-slate-800">
            {SAMPLE_HEALTH_HISTORY_LOGS.filter(
              (item) => !(missingBpReading && item.metric === 'Blood Pressure')
            ).map((log) => (
              <div
                key={log.id}
                className="flex items-center justify-between gap-2 px-4 py-3"
              >
                <div>
                  <div className="flex items-center gap-1.5">
                    <CheckCircle2 className="h-3.5 w-3.5 text-teal-600 dark:text-teal-400" />
                    <p className="text-xs font-bold text-slate-900 dark:text-white">
                      {log.metric}
                    </p>
                  </div>
                  <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                    {log.note} · {log.source}
                  </p>
                </div>
                <div className="text-right shrink-0">
                  <p className="font-mono text-xs font-bold text-slate-900 dark:text-white tabular-nums">
                    {log.value}
                  </p>
                  <p className="text-[10px] text-slate-400">{log.timestamp}</p>
                </div>
              </div>
            ))}
          </div>
        ) : (
          <EmptyStateCard
            title="No synced health history"
            description="Measurement history will appear here once Android Health Connect is connected and records are available."
            actionLabel="Simulate Connected Sample"
            onAction={() => onChangeHealthStatus('connected')}
          />
        )}
      </section>
    </div>
  );
};
