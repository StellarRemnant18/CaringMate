import React, { useState } from 'react';
import {
  Bell,
  CalendarClock,
  Check,
  CheckCircle2,
  ChevronRight,
  Clock,
  Droplets,
  Edit3,
  History,
  Pill,
  Plus,
  Settings2,
  Trash2,
  XCircle,
} from 'lucide-react';
import {
  HydrationConfig,
  HydrationEntry,
  MedicationFormType,
  MedicationHistoryEntry,
  MedicationItem,
  ScreenDataState,
  SubScreenRoute,
} from '../../types/caringMate';
import { WEEKLY_HYDRATION_PREVIEW } from '../../data/mockPrototypeData';
import {
  AppCard,
  EmptyStateCard,
  ErrorStateCard,
  LoadingStateSkeleton,
  SectionHeading,
  StatusPill,
  SubScreenHeader,
} from '../ui/DesignSystemPrimitives';

interface CareScreenProps {
  medications: MedicationItem[];
  medicationHistory: MedicationHistoryEntry[];
  hydrationEntries: HydrationEntry[];
  hydrationConfig: HydrationConfig;
  screenState: ScreenDataState;
  subScreen: SubScreenRoute;
  onOpenSubScreen: (route: SubScreenRoute) => void;
  onMarkMedicationTaken: (id: string) => void;
  onSkipMedication: (id: string) => void;
  onSaveMedication: (med: MedicationItem, isNew: boolean) => void;
  onDeleteMedication: (id: string) => void;
  onAddWater: (ml: number, label: string) => void;
  onRemoveWaterEntry: (id: string) => void;
  onUpdateHydrationConfig: (cfg: HydrationConfig) => void;
  onResetScreenState: () => void;
}

const FORM_TYPES: MedicationFormType[] = ['Tablet', 'Capsule', 'Liquid', 'Drops', 'Inhaler'];

const MedicationFormSubScreen: React.FC<{
  mode: 'add' | 'edit';
  existing?: MedicationItem;
  onSave: (med: MedicationItem, isNew: boolean) => void;
  onBack: () => void;
}> = ({ mode, existing, onSave, onBack }) => {
  const [name, setName] = useState(existing?.name ?? '');
  const [dosage, setDosage] = useState(existing?.dosage ?? '');
  const [form, setForm] = useState<MedicationFormType>(existing?.form ?? 'Tablet');
  const [frequency, setFrequency] = useState(existing?.frequency ?? 'Once daily');
  const [timeInput, setTimeInput] = useState(existing?.times.join(', ') ?? '08:30 AM');
  const [instruction, setInstruction] = useState(
    existing?.instruction ?? 'Take after meal with water'
  );
  const [purpose, setPurpose] = useState(existing?.purpose ?? '');
  const [remainingCount, setRemainingCount] = useState(
    String(existing?.remainingCount ?? 30)
  );
  const [notes, setNotes] = useState(existing?.notes ?? '');
  const [errorMsg, setErrorMsg] = useState('');

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!name.trim() || !dosage.trim()) {
      setErrorMsg('Please enter both medication name and dosage.');
      return;
    }
    const parsedTimes = timeInput
      .split(',')
      .map((s) => s.trim())
      .filter(Boolean);
    const med: MedicationItem = {
      id: existing?.id ?? `med-${Date.now()}`,
      name: name.trim(),
      dosage: dosage.trim(),
      form,
      frequency,
      times: parsedTimes.length ? parsedTimes : ['09:00 AM'],
      instruction: instruction.trim() || 'As directed',
      purpose: purpose.trim() || 'Daily routine care',
      remainingCount: Math.max(0, Number(remainingCount) || 0),
      nextDoseTime: parsedTimes[0] || '09:00 AM',
      takenToday: existing?.takenToday ?? false,
      notes: notes.trim(),
    };
    onSave(med, mode === 'add');
    onBack();
  };

  return (
    <div className="pb-8">
      <SubScreenHeader
        title={mode === 'add' ? 'Add Medication' : 'Edit Medication'}
        subtitle="Schedule & reminder configuration"
        onBack={onBack}
      />
      <form onSubmit={handleSubmit} className="p-4 space-y-4">
        {errorMsg && (
          <div className="rounded-xl border border-rose-200 bg-rose-50 dark:bg-rose-950/50 dark:border-rose-900 px-3 py-2 text-xs font-medium text-rose-700 dark:text-rose-300">
            {errorMsg}
          </div>
        )}

        <div className="space-y-1.5">
          <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
            Medication Name *
          </label>
          <input
            type="text"
            value={name}
            onChange={(e) => setName(e.target.value)}
            placeholder="e.g., Metformin or Vitamin B12"
            className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
          />
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div className="space-y-1.5">
            <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
              Dosage *
            </label>
            <input
              type="text"
              value={dosage}
              onChange={(e) => setDosage(e.target.value)}
              placeholder="e.g., 500 mg"
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
            />
          </div>
          <div className="space-y-1.5">
            <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
              Supply Left
            </label>
            <input
              type="number"
              value={remainingCount}
              onChange={(e) => setRemainingCount(e.target.value)}
              min={0}
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
            />
          </div>
        </div>

        <div className="space-y-1.5">
          <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
            Medication Form
          </label>
          <div className="flex flex-wrap gap-1.5">
            {FORM_TYPES.map((t) => (
              <button
                key={t}
                type="button"
                onClick={() => setForm(t)}
                className={`rounded-xl border px-3 py-1.5 text-xs font-semibold ${
                  form === t
                    ? 'border-teal-600 bg-teal-50 text-teal-800 dark:border-teal-400 dark:bg-teal-950/60 dark:text-teal-300'
                    : 'border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-slate-600 dark:text-slate-400'
                }`}
              >
                {t}
              </button>
            ))}
          </div>
        </div>

        <div className="grid grid-cols-2 gap-3">
          <div className="space-y-1.5">
            <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
              Frequency
            </label>
            <select
              value={frequency}
              onChange={(e) => setFrequency(e.target.value)}
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3 py-2.5 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
            >
              <option>Once daily</option>
              <option>Twice daily</option>
              <option>Three times daily</option>
              <option>Weekly</option>
              <option>As needed</option>
            </select>
          </div>
          <div className="space-y-1.5">
            <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
              Reminder Time(s)
            </label>
            <input
              type="text"
              value={timeInput}
              onChange={(e) => setTimeInput(e.target.value)}
              placeholder="08:30 AM, 08:30 PM"
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3 py-2.5 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
            />
          </div>
        </div>

        <div className="space-y-1.5">
          <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
            Intake Instructions
          </label>
          <input
            type="text"
            value={instruction}
            onChange={(e) => setInstruction(e.target.value)}
            placeholder="e.g., Take after food with water"
            className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
          />
        </div>

        <div className="space-y-1.5">
          <label className="block text-xs font-bold text-slate-700 dark:text-slate-200">
            Purpose / Notes (Optional)
          </label>
          <textarea
            rows={2}
            value={notes || purpose}
            onChange={(e) => {
              setNotes(e.target.value);
              if (!purpose) setPurpose(e.target.value);
            }}
            placeholder="Optional doctor instructions or refill notes"
            className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2 text-xs text-slate-900 dark:text-white focus:border-teal-600 focus:outline-none"
          />
        </div>

        <div className="flex gap-2.5 pt-2">
          <button
            type="button"
            onClick={onBack}
            className="rounded-xl border border-slate-200 dark:border-slate-700 px-4 py-3 text-xs font-bold text-slate-700 dark:text-slate-300"
          >
            Cancel
          </button>
          <button
            type="submit"
            className="flex-1 rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 py-3 text-xs font-bold text-white"
          >
            {mode === 'add' ? 'Save Medication & Reminder' : 'Update Medication'}
          </button>
        </div>
      </form>
    </div>
  );
};

export const CareScreen: React.FC<CareScreenProps> = ({
  medications,
  medicationHistory,
  hydrationEntries,
  hydrationConfig,
  screenState,
  subScreen,
  onOpenSubScreen,
  onMarkMedicationTaken,
  onSkipMedication,
  onSaveMedication,
  onDeleteMedication,
  onAddWater,
  onRemoveWaterEntry,
  onUpdateHydrationConfig,
  onResetScreenState,
}) => {
  const [activeSection, setActiveSection] = useState<'all' | 'medications' | 'hydration'>('all');
  const [customWaterMl, setCustomWaterMl] = useState('');

  // Sub-screen 1: Add / Edit Medication
  if (subScreen.type === 'medication_form') {
    const existing = subScreen.medicationId
      ? medications.find((m) => m.id === subScreen.medicationId)
      : undefined;
    return (
      <MedicationFormSubScreen
        mode={subScreen.mode}
        existing={existing}
        onSave={onSaveMedication}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  // Sub-screen 2: Medication Details
  if (subScreen.type === 'medication_detail') {
    const med = medications.find((m) => m.id === subScreen.medicationId);
    if (!med) {
      return (
        <div className="p-4">
          <EmptyStateCard
            title="Medication not found"
            description="This item was removed."
            actionLabel="Back to Care"
            onAction={() => onOpenSubScreen({ type: 'none' })}
          />
        </div>
      );
    }
    const relatedLogs = medicationHistory.filter((h) => h.medicationId === med.id);

    return (
      <div className="pb-6">
        <SubScreenHeader
          title={med.name}
          subtitle={`${med.dosage} · ${med.form}`}
          onBack={() => onOpenSubScreen({ type: 'none' })}
          rightSlot={
            <button
              type="button"
              onClick={() =>
                onOpenSubScreen({
                  type: 'medication_form',
                  mode: 'edit',
                  medicationId: med.id,
                })
              }
              className="inline-flex items-center gap-1 rounded-xl border border-slate-200 dark:border-slate-700 px-2.5 py-1.5 text-xs font-semibold text-teal-700 dark:text-teal-300"
            >
              <Edit3 className="h-3.5 w-3.5" />
              Edit
            </button>
          }
        />
        <div className="p-4 space-y-4">
          <AppCard className="p-4 space-y-3">
            <div className="flex items-start justify-between">
              <div>
                <StatusPill tone={med.takenToday ? 'emerald' : 'amber'}>
                  {med.takenToday ? 'Taken Today' : `Next at ${med.nextDoseTime}`}
                </StatusPill>
                <h2 className="mt-2 text-base font-bold text-slate-900 dark:text-white">
                  {med.name} — {med.dosage}
                </h2>
                <p className="text-xs text-slate-500 dark:text-slate-400">{med.purpose}</p>
              </div>
              <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
                <Pill className="h-5 w-5" />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-2.5 border-t border-slate-100 dark:border-slate-800 pt-3 text-xs">
              <div className="rounded-xl bg-slate-50 dark:bg-slate-800/60 p-2.5">
                <span className="text-[10px] font-semibold uppercase text-slate-400">
                  Schedule
                </span>
                <p className="mt-0.5 font-bold text-slate-900 dark:text-white">
                  {med.frequency}
                </p>
                <p className="font-mono text-[11px] text-teal-700 dark:text-teal-400">
                  {med.times.join(', ')}
                </p>
              </div>
              <div className="rounded-xl bg-slate-50 dark:bg-slate-800/60 p-2.5">
                <span className="text-[10px] font-semibold uppercase text-slate-400">
                  Remaining Supply
                </span>
                <p className="mt-0.5 font-mono font-bold text-slate-900 dark:text-white">
                  {med.remainingCount} {med.form.toLowerCase()}s
                </p>
                <p className="text-[11px] text-slate-500">
                  {med.remainingCount <= 7 ? 'Refill soon' : 'In stock'}
                </p>
              </div>
            </div>

            <div className="rounded-xl bg-slate-50 dark:bg-slate-800/60 p-3 text-xs">
              <p className="font-bold text-slate-800 dark:text-slate-200">Instructions</p>
              <p className="mt-0.5 text-slate-600 dark:text-slate-400">{med.instruction}</p>
              {med.notes && (
                <p className="mt-1.5 text-[11px] text-slate-500 dark:text-slate-400">
                  Note: {med.notes}
                </p>
              )}
            </div>

            {!med.takenToday && (
              <div className="flex gap-2 pt-1">
                <button
                  type="button"
                  onClick={() => onMarkMedicationTaken(med.id)}
                  className="flex-1 rounded-xl bg-teal-700 hover:bg-teal-800 py-2.5 text-xs font-bold text-white"
                >
                  Mark Dose Taken
                </button>
                <button
                  type="button"
                  onClick={() => onSkipMedication(med.id)}
                  className="rounded-xl border border-slate-200 dark:border-slate-700 px-3.5 py-2.5 text-xs font-semibold text-slate-600 dark:text-slate-300"
                >
                  Skip
                </button>
              </div>
            )}
          </AppCard>

          <div>
            <SectionHeading title="Dose History for this Medication" />
            {relatedLogs.length > 0 ? (
              <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-100 dark:divide-slate-800">
                {relatedLogs.map((log) => (
                  <div
                    key={log.id}
                    className="flex items-center justify-between px-4 py-3 text-xs"
                  >
                    <div>
                      <p className="font-semibold text-slate-900 dark:text-white">
                        {log.dateLabel} · Scheduled {log.scheduledTime}
                      </p>
                      <p className="text-[11px] text-slate-500">Logged at {log.loggedAt}</p>
                    </div>
                    <StatusPill tone={log.status === 'taken' ? 'emerald' : 'amber'}>
                      {log.status}
                    </StatusPill>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-xs text-slate-500">No earlier logs recorded yet.</p>
            )}
          </div>

          <button
            type="button"
            onClick={() => {
              onDeleteMedication(med.id);
              onOpenSubScreen({ type: 'none' });
            }}
            className="flex w-full items-center justify-center gap-1.5 rounded-xl border border-rose-200 dark:border-rose-900/60 bg-rose-50/70 dark:bg-rose-950/30 py-2.5 text-xs font-bold text-rose-700 dark:text-rose-300"
          >
            <Trash2 className="h-3.5 w-3.5" />
            Remove Medication
          </button>
        </div>
      </div>
    );
  }

  // Sub-screen 3: Full Medication History
  if (subScreen.type === 'medication_history') {
    return (
      <div className="pb-6">
        <SubScreenHeader
          title="Medication History"
          subtitle="Logged doses & adherence timeline"
          onBack={() => onOpenSubScreen({ type: 'none' })}
        />
        <div className="p-4">
          <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-100 dark:divide-slate-800">
            {medicationHistory.map((item) => (
              <div
                key={item.id}
                className="flex items-center justify-between gap-2 px-4 py-3"
              >
                <div>
                  <p className="text-xs font-bold text-slate-900 dark:text-white">
                    {item.medicationName}{' '}
                    <span className="font-normal text-slate-500">({item.dosage})</span>
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                    {item.dateLabel} · Scheduled {item.scheduledTime} · Logged {item.loggedAt}
                  </p>
                </div>
                <StatusPill
                  tone={
                    item.status === 'taken'
                      ? 'emerald'
                      : item.status === 'skipped'
                      ? 'amber'
                      : 'rose'
                  }
                >
                  {item.status === 'taken' ? 'Taken' : 'Skipped'}
                </StatusPill>
              </div>
            ))}
          </div>
        </div>
      </div>
    );
  }

  // Sub-screen 4: Hydration Goal & Reminder Settings
  if (subScreen.type === 'hydration_settings') {
    return (
      <div className="pb-6">
        <SubScreenHeader
          title="Hydration Goal & Reminders"
          subtitle="Daily water target and notification schedule"
          onBack={() => onOpenSubScreen({ type: 'none' })}
        />
        <div className="p-4 space-y-4">
          <AppCard className="p-4 space-y-3">
            <label className="block text-xs font-bold text-slate-900 dark:text-white">
              Daily Hydration Goal (ml)
            </label>
            <div className="flex items-center justify-between gap-3">
              <span className="font-mono text-2xl font-bold text-sky-700 dark:text-sky-400 tabular-nums">
                {hydrationConfig.dailyGoalMl} ml
              </span>
              <div className="flex gap-1.5">
                {[1750, 2000, 2250, 2500, 3000].map((preset) => (
                  <button
                    key={preset}
                    type="button"
                    onClick={() =>
                      onUpdateHydrationConfig({
                        ...hydrationConfig,
                        dailyGoalMl: preset,
                      })
                    }
                    className={`rounded-lg px-2 py-1 text-[11px] font-semibold ${
                      hydrationConfig.dailyGoalMl === preset
                        ? 'bg-sky-600 text-white'
                        : 'bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300'
                    }`}
                  >
                    {(preset / 1000).toFixed(2).replace(/\.?0+$/, '')}L
                  </button>
                ))}
              </div>
            </div>
          </AppCard>

          <AppCard className="p-4 space-y-3">
            <div className="flex items-center justify-between">
              <div>
                <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                  Hydration Reminders
                </h3>
                <p className="text-[11px] text-slate-500 dark:text-slate-400">
                  Local &amp; FCM gentle water intake nudges
                </p>
              </div>
              <button
                type="button"
                role="switch"
                aria-checked={hydrationConfig.remindersEnabled}
                onClick={() =>
                  onUpdateHydrationConfig({
                    ...hydrationConfig,
                    remindersEnabled: !hydrationConfig.remindersEnabled,
                  })
                }
                className={`relative h-6 w-11 rounded-full transition-colors ${
                  hydrationConfig.remindersEnabled
                    ? 'bg-sky-600'
                    : 'bg-slate-300 dark:bg-slate-700'
                }`}
              >
                <span
                  className={`block h-5 w-5 rounded-full bg-white transition-transform ${
                    hydrationConfig.remindersEnabled ? 'translate-x-5.5' : 'translate-x-0.5'
                  }`}
                />
              </button>
            </div>

            <div className="grid grid-cols-3 gap-2 pt-2 border-t border-slate-100 dark:border-slate-800">
              {[1, 2, 3].map((hr) => (
                <button
                  key={hr}
                  type="button"
                  onClick={() =>
                    onUpdateHydrationConfig({ ...hydrationConfig, intervalHours: hr })
                  }
                  className={`rounded-xl border py-2 text-xs font-semibold ${
                    hydrationConfig.intervalHours === hr
                      ? 'border-sky-600 bg-sky-50 text-sky-800 dark:bg-sky-950/60 dark:text-sky-300'
                      : 'border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-400'
                  }`}
                >
                  Every {hr} {hr === 1 ? 'hr' : 'hrs'}
                </button>
              ))}
            </div>
            <p className="text-[11px] text-slate-500 dark:text-slate-400">
              Active window: {hydrationConfig.windowStart} – {hydrationConfig.windowEnd}
            </p>
          </AppCard>

          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'none' })}
            className="w-full rounded-xl bg-teal-700 hover:bg-teal-800 py-3 text-xs font-bold text-white"
          >
            Done
          </button>
        </div>
      </div>
    );
  }

  if (screenState === 'loading') {
    return <LoadingStateSkeleton label="Loading Medication & Hydration Care..." />;
  }

  if (screenState === 'error') {
    return (
      <div className="p-4">
        <ErrorStateCard
          title="Could not load Care schedules"
          description="Simulated error state for Care dashboard."
          onRetry={onResetScreenState}
        />
      </div>
    );
  }

  const totalWaterMl = hydrationEntries.reduce((s, e) => s + e.amountMl, 0);
  const waterPercent = Math.min(
    100,
    Math.round((totalWaterMl / hydrationConfig.dailyGoalMl) * 100)
  );
  const upcomingMeds = medications.filter((m) => !m.takenToday && !m.skippedToday);

  return (
    <div className="space-y-5 px-4 pt-3 pb-6">
      {/* Header */}
      <div className="flex items-start justify-between gap-2">
        <div>
          <h1 className="text-lg font-bold tracking-tight text-slate-900 dark:text-white">
            Everyday Care
          </h1>
          <p className="text-xs text-slate-500 dark:text-slate-400">
            Medication reminders &amp; daily hydration tracking
          </p>
        </div>
        <button
          type="button"
          onClick={() => onOpenSubScreen({ type: 'medication_form', mode: 'add' })}
          className="inline-flex items-center gap-1.5 rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 px-3 py-2 text-xs font-bold text-white"
        >
          <Plus className="h-3.5 w-3.5" />
          Add Med
        </button>
      </div>

      {/* Segmented Filter */}
      <div className="grid grid-cols-3 rounded-xl bg-slate-200/70 dark:bg-slate-900 p-1">
        {[
          { id: 'all' as const, label: 'Overview' },
          { id: 'medications' as const, label: 'Medications' },
          { id: 'hydration' as const, label: 'Hydration' },
        ].map((seg) => (
          <button
            key={seg.id}
            type="button"
            onClick={() => setActiveSection(seg.id)}
            className={`rounded-lg py-1.5 text-xs font-semibold transition-colors ${
              activeSection === seg.id
                ? 'bg-white dark:bg-slate-800 text-teal-800 dark:text-teal-300 shadow-xs'
                : 'text-slate-600 dark:text-slate-400'
            }`}
          >
            {seg.label}
          </button>
        ))}
      </div>

      {screenState === 'empty' ? (
        <EmptyStateCard
          title="No medications or water logs yet"
          description="Add your daily prescriptions, supplements, or log your first glass of water."
          actionLabel="Restore Sample Care Plan"
          onAction={onResetScreenState}
        />
      ) : (
        <>
          {/* MEDICATION MANAGEMENT SECTION */}
          {(activeSection === 'all' || activeSection === 'medications') && (
            <section aria-label="Medication Management" className="space-y-3">
              <SectionHeading
                title="Upcoming Medication Reminders"
                subtitle={`${upcomingMeds.length} remaining today`}
                actionLabel="Dose History"
                onAction={() => onOpenSubScreen({ type: 'medication_history' })}
              />

              {upcomingMeds.length > 0 ? (
                <div className="space-y-2.5">
                  {upcomingMeds.map((med) => (
                    <AppCard
                      key={med.id}
                      className="border-l-4 border-l-teal-600 dark:border-l-teal-500 p-3.5"
                    >
                      <div className="flex items-start justify-between gap-2">
                        <button
                          type="button"
                          onClick={() =>
                            onOpenSubScreen({
                              type: 'medication_detail',
                              medicationId: med.id,
                            })
                          }
                          className="text-left min-w-0 flex-1"
                        >
                          <div className="flex items-center gap-2">
                            <span className="inline-flex items-center gap-1 font-mono text-[11px] font-bold text-teal-700 dark:text-teal-400">
                              <Clock className="h-3 w-3" />
                              {med.nextDoseTime}
                            </span>
                            <span className="text-[10px] text-slate-400">· {med.form}</span>
                          </div>
                          <h3 className="mt-0.5 text-sm font-bold text-slate-900 dark:text-white">
                            {med.name}{' '}
                            <span className="font-semibold text-slate-500">
                              ({med.dosage})
                            </span>
                          </h3>
                          <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                            {med.instruction}
                          </p>
                        </button>
                        <div className="flex shrink-0 items-center gap-1.5">
                          <button
                            type="button"
                            onClick={() => onSkipMedication(med.id)}
                            aria-label={`Skip ${med.name}`}
                            className="rounded-xl border border-slate-200 dark:border-slate-700 p-2 text-slate-500 hover:bg-slate-100 dark:hover:bg-slate-800"
                          >
                            <XCircle className="h-4 w-4" />
                          </button>
                          <button
                            type="button"
                            onClick={() => onMarkMedicationTaken(med.id)}
                            className="inline-flex items-center gap-1 rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 px-3 py-2 text-xs font-bold text-white"
                          >
                            <Check className="h-3.5 w-3.5" />
                            Take
                          </button>
                        </div>
                      </div>
                    </AppCard>
                  ))}
                </div>
              ) : (
                <div className="flex items-center gap-2 rounded-2xl border border-emerald-200 dark:border-emerald-900/50 bg-emerald-50/70 dark:bg-emerald-950/30 p-3.5 text-xs font-semibold text-emerald-800 dark:text-emerald-300">
                  <CheckCircle2 className="h-4 w-4 shrink-0" />
                  All scheduled medication reminders for today are complete!
                </div>
              )}

              {/* Full Medication List */}
              <div className="pt-2">
                <SectionHeading
                  title="All Active Medications"
                  subtitle="Tap any medication for details, schedule, or editing"
                />
                <div className="space-y-2">
                  {medications.map((med) => (
                    <AppCard
                      key={med.id}
                      onClick={() =>
                        onOpenSubScreen({
                          type: 'medication_detail',
                          medicationId: med.id,
                        })
                      }
                      className="flex items-center justify-between gap-3 p-3.5"
                    >
                      <div className="flex items-center gap-3 min-w-0">
                        <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
                          <Pill className="h-4 w-4" />
                        </div>
                        <div className="min-w-0">
                          <p className="truncate text-xs font-bold text-slate-900 dark:text-white">
                            {med.name} · {med.dosage}
                          </p>
                          <p className="truncate text-[11px] text-slate-500 dark:text-slate-400">
                            {med.frequency} ({med.times.join(', ')})
                          </p>
                        </div>
                      </div>
                      <div className="flex items-center gap-2 shrink-0">
                        {med.takenToday ? (
                          <StatusPill tone="emerald">Taken</StatusPill>
                        ) : med.skippedToday ? (
                          <StatusPill tone="slate">Skipped</StatusPill>
                        ) : (
                          <StatusPill tone="amber">{med.nextDoseTime}</StatusPill>
                        )}
                        <ChevronRight className="h-4 w-4 text-slate-400" />
                      </div>
                    </AppCard>
                  ))}
                </div>
              </div>
            </section>
          )}

          {/* HYDRATION MANAGEMENT SECTION */}
          {(activeSection === 'all' || activeSection === 'hydration') && (
            <section aria-label="Hydration Management" className="space-y-3 pt-1">
              <SectionHeading
                title="Hydration Tracker"
                subtitle="Daily water-intake goal & reminders"
                actionLabel="Goal & Alerts"
                onAction={() => onOpenSubScreen({ type: 'hydration_settings' })}
              />

              <AppCard className="p-4">
                <div className="flex items-center justify-between gap-3">
                  <div>
                    <span className="text-[11px] font-semibold uppercase tracking-wide text-sky-700 dark:text-sky-400">
                      Today&apos;s Water Intake
                    </span>
                    <div className="mt-1 flex items-baseline gap-1.5">
                      <span className="font-mono text-2xl font-bold tabular-nums text-slate-900 dark:text-white">
                        {totalWaterMl.toLocaleString()}
                      </span>
                      <span className="font-mono text-xs text-slate-500 dark:text-slate-400">
                        / {hydrationConfig.dailyGoalMl.toLocaleString()} ml
                      </span>
                    </div>
                    <p className="mt-1 flex items-center gap-1 text-[11px] text-slate-500 dark:text-slate-400">
                      <Bell className="h-3 w-3 text-sky-600" />
                      {hydrationConfig.remindersEnabled
                        ? `Reminders every ${hydrationConfig.intervalHours}h (${hydrationConfig.windowStart}–${hydrationConfig.windowEnd})`
                        : 'Hydration reminders paused'}
                    </p>
                  </div>

                  {/* Visual Vessel Ring */}
                  <div className="flex h-16 w-16 shrink-0 flex-col items-center justify-center rounded-2xl bg-sky-50 dark:bg-sky-950/60 border border-sky-200 dark:border-sky-800">
                    <Droplets className="h-4 w-4 text-sky-600 dark:text-sky-400" />
                    <span className="mt-0.5 font-mono text-sm font-bold text-sky-800 dark:text-sky-300 tabular-nums">
                      {waterPercent}%
                    </span>
                  </div>
                </div>

                <div className="mt-3 h-2.5 w-full overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
                  <div
                    className="h-full rounded-full bg-sky-600 dark:bg-sky-500 transition-all duration-300"
                    style={{ width: `${waterPercent}%` }}
                  />
                </div>

                {/* Quick Add Water Intake Buttons */}
                <div className="mt-4 grid grid-cols-3 gap-2">
                  {[
                    { ml: 150, label: 'Small Cup' },
                    { ml: 250, label: 'Glass' },
                    { ml: 500, label: 'Bottle' },
                  ].map((btn) => (
                    <button
                      key={btn.ml}
                      type="button"
                      onClick={() => onAddWater(btn.ml, btn.label)}
                      className="flex flex-col items-center rounded-xl border border-sky-200 dark:border-sky-800/80 bg-sky-50/60 dark:bg-sky-950/35 py-2 px-2 hover:bg-sky-100/70 active:scale-[0.98]"
                    >
                      <span className="font-mono text-xs font-bold text-sky-800 dark:text-sky-300">
                        +{btn.ml} ml
                      </span>
                      <span className="text-[10px] text-slate-500 dark:text-slate-400">
                        {btn.label}
                      </span>
                    </button>
                  ))}
                </div>

                {/* Custom ml Input */}
                <div className="mt-2.5 flex gap-2">
                  <input
                    type="number"
                    min={50}
                    max={1500}
                    value={customWaterMl}
                    onChange={(e) => setCustomWaterMl(e.target.value)}
                    placeholder="Custom amount (ml)..."
                    className="flex-1 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800/60 px-3 py-2 text-xs text-slate-900 dark:text-white focus:border-sky-500 focus:outline-none"
                  />
                  <button
                    type="button"
                    onClick={() => {
                      const val = Number(customWaterMl);
                      if (val > 0) {
                        onAddWater(val, 'Custom Intake');
                        setCustomWaterMl('');
                      }
                    }}
                    className="rounded-xl bg-sky-600 hover:bg-sky-700 px-3.5 py-2 text-xs font-bold text-white"
                  >
                    Log Water
                  </button>
                </div>
              </AppCard>

              {/* Water-Intake History (Today + 7-Day Bar Summary) */}
              <AppCard className="p-4 space-y-3">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-1.5">
                    <History className="h-3.5 w-3.5 text-sky-600" />
                    <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                      Today&apos;s Water History
                    </h3>
                  </div>
                  <button
                    type="button"
                    onClick={() => onOpenSubScreen({ type: 'hydration_settings' })}
                    className="inline-flex items-center gap-1 text-[11px] font-semibold text-sky-700 dark:text-sky-400"
                  >
                    <Settings2 className="h-3 w-3" />
                    Configure
                  </button>
                </div>

                {hydrationEntries.length > 0 ? (
                  <div className="divide-y divide-slate-100 dark:divide-slate-800">
                    {hydrationEntries.slice(0, 5).map((entry) => (
                      <div
                        key={entry.id}
                        className="flex items-center justify-between py-2 text-xs"
                      >
                        <div>
                          <span className="font-mono font-bold text-slate-900 dark:text-white">
                            {entry.amountMl} ml
                          </span>{' '}
                          <span className="text-slate-500">· {entry.containerLabel}</span>
                        </div>
                        <div className="flex items-center gap-2">
                          <span className="font-mono text-[11px] text-slate-400">
                            {entry.timestamp}
                          </span>
                          <button
                            type="button"
                            onClick={() => onRemoveWaterEntry(entry.id)}
                            aria-label="Remove entry"
                            className="text-slate-400 hover:text-rose-600 p-0.5"
                          >
                            <Trash2 className="h-3.5 w-3.5" />
                          </button>
                        </div>
                      </div>
                    ))}
                  </div>
                ) : (
                  <p className="text-xs text-slate-500">No water logged today yet.</p>
                )}

                {/* 7-Day Mini Trend */}
                <div className="border-t border-slate-100 dark:border-slate-800 pt-3">
                  <p className="text-[11px] font-semibold text-slate-500 dark:text-slate-400 mb-2">
                    7-Day Hydration Consistency (Sample Preview)
                  </p>
                  <div className="flex h-16 items-end justify-between gap-1.5">
                    {WEEKLY_HYDRATION_PREVIEW.map((d) => {
                      const val = d.day === 'Today' ? totalWaterMl : d.ml;
                      const h = Math.min(100, Math.max(15, Math.round((val / d.goal) * 100)));
                      return (
                        <div
                          key={d.day}
                          className="flex flex-1 flex-col items-center justify-end h-full gap-1"
                        >
                          <div className="flex w-full max-w-[18px] flex-1 items-end">
                            <div
                              className={`w-full rounded-t ${
                                d.day === 'Today'
                                  ? 'bg-sky-600 dark:bg-sky-400'
                                  : 'bg-sky-200 dark:bg-sky-900'
                              }`}
                              style={{ height: `${h}%` }}
                            />
                          </div>
                          <span className="text-[9px] font-medium text-slate-500">
                            {d.day}
                          </span>
                        </div>
                      );
                    })}
                  </div>
                </div>
              </AppCard>

              <button
                type="button"
                onClick={() => onOpenSubScreen({ type: 'medication_history' })}
                className="flex w-full items-center justify-between rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-4 py-3 text-left"
              >
                <div className="flex items-center gap-2.5">
                  <CalendarClock className="h-4 w-4 text-teal-600 dark:text-teal-400" />
                  <span className="text-xs font-bold text-slate-800 dark:text-slate-200">
                    View Complete Medication Log
                  </span>
                </div>
                <ChevronRight className="h-4 w-4 text-slate-400" />
              </button>
            </section>
          )}
        </>
      )}
    </div>
  );
};
