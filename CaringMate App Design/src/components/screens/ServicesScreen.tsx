import React, { useEffect, useState } from 'react';
import {
  Activity,
  AlertOctagon,
  Bell,
  Building2,
  CheckCheck,
  ChevronRight,
  Clock,
  Compass,
  Dumbbell,
  FastForward,
  History,
  Info,
  MapPin,
  Navigation,
  Pause,
  Phone,
  PhoneCall,
  Play,
  Plus,
  RefreshCw,
  Search,
  ShieldAlert,
  Sparkles,
  Square,
  Trophy,
  UserPlus,
} from 'lucide-react';
import {
  ActivityCategory,
  ActivityHistoryRecord,
  AppNotification,
  EmergencyContact,
  HealthConnectStatus,
  HospitalItem,
  PrimaryTab,
  ScreenDataState,
  SessionStatus,
  SubScreenRoute,
  UserProfile,
} from '../../types/caringMate';
import { PHYSICAL_ACTIVITIES, SAMPLE_HOSPITALS } from '../../data/mockPrototypeData';
import {
  ActivitySessionIllustration,
  HealthConnectBadgeIcon,
} from '../brand/CaringMateLogo';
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

interface ServicesScreenProps {
  user: UserProfile;
  healthStatus: HealthConnectStatus;
  lastSyncLabel: string;
  screenState: ScreenDataState;
  subScreen: SubScreenRoute;
  notifications: AppNotification[];
  emergencyContacts: EmergencyContact[];
  activityHistory: ActivityHistoryRecord[];
  onOpenSubScreen: (route: SubScreenRoute) => void;
  onNavigateTab: (tab: PrimaryTab) => void;
  onTriggerSync: () => void;
  onToggleNotificationRead: (id: string) => void;
  onMarkAllNotificationsRead: () => void;
  onAddEmergencyContact: (c: EmergencyContact) => void;
  onRecordCompletedActivity: (record: ActivityHistoryRecord) => void;
  onResetScreenState: () => void;
}

const formatDuration = (totalSeconds: number) => {
  const hrs = Math.floor(totalSeconds / 3600);
  const mins = Math.floor((totalSeconds % 3600) / 60);
  const secs = totalSeconds % 60;
  const pad = (n: number) => String(n).padStart(2, '0');
  return hrs > 0
    ? `${pad(hrs)}:${pad(mins)}:${pad(secs)}`
    : `${pad(mins)}:${pad(secs)}`;
};

/* -------------------------------------------------------------------------- */
/* 1. EMERGENCY SOS SUB-SCREEN                                                */
/* -------------------------------------------------------------------------- */
const EmergencySosSubScreen: React.FC<{
  user: UserProfile;
  contacts: EmergencyContact[];
  onAddContact: (c: EmergencyContact) => void;
  onBack: () => void;
}> = ({ user, contacts, onAddContact, onBack }) => {
  const [sosPhase, setSosPhase] = useState<'standby' | 'countdown' | 'simulated_sent'>(
    'standby'
  );
  const [countdown, setCountdown] = useState(5);
  const [showAddForm, setShowAddForm] = useState(false);
  const [cName, setCName] = useState('');
  const [cRel, setCRel] = useState('');
  const [cPhone, setCPhone] = useState('');

  useEffect(() => {
    if (sosPhase !== 'countdown') return;
    if (countdown <= 0) {
      setSosPhase('simulated_sent');
      return;
    }
    const timer = window.setTimeout(() => setCountdown((c) => c - 1), 1000);
    return () => window.clearTimeout(timer);
  }, [sosPhase, countdown]);

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Emergency SOS"
        subtitle="Immediate assistance & emergency contacts"
        onBack={onBack}
      />
      <div className="p-4 space-y-4">
        <div className="rounded-xl border border-amber-200 dark:border-amber-800/70 bg-amber-50/80 dark:bg-amber-950/35 px-3 py-2 text-[11px] text-amber-900 dark:text-amber-200 flex items-start gap-2">
          <Info className="h-4 w-4 shrink-0 mt-0.5 text-amber-700 dark:text-amber-400" />
          <span>
            <strong>Prototype UI Preview:</strong> Triggering SOS demonstrates the visual
            countdown and alert confirmation flow without placing real emergency calls.
          </span>
        </div>

        {/* Primary SOS Action Card */}
        <div className="rounded-2xl border border-rose-200 dark:border-rose-900/70 bg-rose-50/70 dark:bg-rose-950/30 p-5 text-center">
          {sosPhase === 'standby' && (
            <>
              <button
                type="button"
                onClick={() => {
                  setCountdown(5);
                  setSosPhase('countdown');
                }}
                className="mx-auto flex h-28 w-28 flex-col items-center justify-center rounded-full bg-rose-600 hover:bg-rose-700 text-white shadow-lg ring-8 ring-rose-200/80 dark:ring-rose-900/50 active:scale-95 transition-transform"
              >
                <AlertOctagon className="h-7 w-7" />
                <span className="mt-1 text-base font-extrabold tracking-wide">SOS</span>
                <span className="text-[10px] font-medium text-rose-100">Tap to Test</span>
              </button>
              <h2 className="mt-4 text-sm font-bold text-slate-900 dark:text-white">
                Emergency Alert &amp; Call Entry
              </h2>
              <p className="mt-1 text-xs text-slate-600 dark:text-slate-400">
                Starts a 5-second cancelable countdown before notifying primary contacts and
                preparing the emergency dialer in Flutter.
              </p>
            </>
          )}

          {sosPhase === 'countdown' && (
            <div className="space-y-3 py-2">
              <div className="mx-auto flex h-24 w-24 items-center justify-center rounded-full bg-rose-600 font-mono text-3xl font-extrabold text-white animate-pulse">
                {countdown}
              </div>
              <p className="text-sm font-bold text-rose-900 dark:text-rose-200">
                Preparing Emergency Alert...
              </p>
              <button
                type="button"
                onClick={() => setSosPhase('standby')}
                className="w-full rounded-xl bg-slate-900 dark:bg-white py-2.5 text-xs font-bold text-white dark:text-slate-900"
              >
                Cancel SOS Countdown
              </button>
            </div>
          )}

          {sosPhase === 'simulated_sent' && (
            <div className="space-y-3 py-2">
              <StatusPill tone="rose">Simulated SOS Dispatched (UI Preview)</StatusPill>
              <p className="text-xs text-slate-700 dark:text-slate-300">
                In the native Flutter app, this step invokes emergency dialer intent and shares
                last known location with {contacts[0]?.name || 'Primary Contact'}.
              </p>
              <button
                type="button"
                onClick={() => setSosPhase('standby')}
                className="rounded-xl border border-rose-300 dark:border-rose-800 bg-white dark:bg-slate-900 px-4 py-2 text-xs font-bold text-rose-700 dark:text-rose-300"
              >
                Reset SOS Preview
              </button>
            </div>
          )}
        </div>

        {/* Medical Summary Strip */}
        <AppCard className="p-3.5">
          <div className="flex items-center justify-between">
            <span className="text-[11px] font-bold uppercase tracking-wide text-slate-500">
              Emergency Medical ID Summary
            </span>
            <StatusPill tone="teal">Blood Group: {user.bloodGroup}</StatusPill>
          </div>
          <p className="mt-1.5 text-xs font-semibold text-slate-900 dark:text-white">
            {user.fullName}
          </p>
          <p className="mt-0.5 text-[11px] text-slate-600 dark:text-slate-400">
            {user.medicalNote}
          </p>
        </AppCard>

        {/* Emergency Contacts List */}
        <div>
          <SectionHeading
            title="Emergency Contacts"
            subtitle="Alerted during SOS assistance"
            actionLabel={showAddForm ? 'Close' : '+ Add Contact'}
            onAction={() => setShowAddForm((v) => !v)}
          />

          {showAddForm && (
            <AppCard className="mb-3 p-3.5 space-y-2.5">
              <input
                type="text"
                value={cName}
                onChange={(e) => setCName(e.target.value)}
                placeholder="Contact full name"
                className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 px-3 py-2 text-xs"
              />
              <div className="grid grid-cols-2 gap-2">
                <input
                  type="text"
                  value={cRel}
                  onChange={(e) => setCRel(e.target.value)}
                  placeholder="Relationship"
                  className="rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 px-3 py-2 text-xs"
                />
                <input
                  type="tel"
                  value={cPhone}
                  onChange={(e) => setCPhone(e.target.value)}
                  placeholder="Phone number"
                  className="rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 px-3 py-2 text-xs"
                />
              </div>
              <button
                type="button"
                onClick={() => {
                  if (!cName.trim() || !cPhone.trim()) return;
                  onAddContact({
                    id: `ec-${Date.now()}`,
                    name: cName.trim(),
                    relationship: cRel.trim() || 'Emergency Contact',
                    phone: cPhone.trim(),
                    isPrimary: false,
                  });
                  setCName('');
                  setCRel('');
                  setCPhone('');
                  setShowAddForm(false);
                }}
                className="inline-flex items-center gap-1.5 rounded-xl bg-teal-700 px-3.5 py-2 text-xs font-bold text-white"
              >
                <UserPlus className="h-3.5 w-3.5" />
                Save Emergency Contact
              </button>
            </AppCard>
          )}

          <div className="space-y-2">
            {contacts.map((c) => (
              <AppCard key={c.id} className="flex items-center justify-between gap-3 p-3.5">
                <div>
                  <div className="flex items-center gap-1.5">
                    <p className="text-xs font-bold text-slate-900 dark:text-white">
                      {c.name}
                    </p>
                    {c.isPrimary && <StatusPill tone="rose">Primary</StatusPill>}
                  </div>
                  <p className="text-[11px] text-slate-500 dark:text-slate-400">
                    {c.relationship}
                  </p>
                  <p className="mt-0.5 font-mono text-[11px] font-semibold text-slate-700 dark:text-slate-300">
                    {c.phone}
                  </p>
                </div>
                <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-rose-50 dark:bg-rose-950/60 text-rose-600 dark:text-rose-400">
                  <Phone className="h-4 w-4" />
                </span>
              </AppCard>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 2. FIND HOSPITALS & HOSPITAL DETAILS SUB-SCREENS                           */
/* -------------------------------------------------------------------------- */
const HospitalsFinderSubScreen: React.FC<{
  onSelectHospital: (id: string) => void;
  onBack: () => void;
}> = ({ onSelectHospital, onBack }) => {
  const [query, setQuery] = useState('');
  const [filter, setFilter] = useState<'all' | 'emergency' | '24h'>('all');

  const filtered = SAMPLE_HOSPITALS.filter((h) => {
    const matchesQuery =
      h.name.toLowerCase().includes(query.toLowerCase()) ||
      h.address.toLowerCase().includes(query.toLowerCase()) ||
      h.departments.some((d) => d.toLowerCase().includes(query.toLowerCase()));
    if (!matchesQuery) return false;
    if (filter === 'emergency') return h.hasEmergencyRoom;
    if (filter === '24h') return h.open24Hours;
    return true;
  });

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Nearby Hospitals"
        subtitle="Geoapify Places UI · Sample Location Preview"
        onBack={onBack}
      />
      <div className="p-4 space-y-3.5">
        {/* Search input */}
        <div className="flex items-center gap-2 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-3 py-2.5">
          <Search className="h-4 w-4 text-slate-400" />
          <input
            type="text"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Search hospital, specialty, or area..."
            className="w-full bg-transparent text-xs text-slate-900 dark:text-white focus:outline-none"
          />
        </div>

        {/* Filter chips */}
        <div className="flex items-center justify-between gap-2">
          <div className="flex gap-1.5">
            {[
              { id: 'all' as const, label: 'All Nearby' },
              { id: 'emergency' as const, label: 'ER Trauma' },
              { id: '24h' as const, label: 'Open 24/7' },
            ].map((f) => (
              <button
                key={f.id}
                type="button"
                onClick={() => setFilter(f.id)}
                className={`rounded-full border px-3 py-1 text-[11px] font-semibold ${
                  filter === f.id
                    ? 'border-teal-600 bg-teal-50 text-teal-800 dark:bg-teal-950/60 dark:text-teal-300'
                    : 'border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-slate-600 dark:text-slate-400'
                }`}
              >
                {f.label}
              </button>
            ))}
          </div>
          <SampleDataBadge label="Sample Map" />
        </div>

        {/* Results */}
        {filtered.length > 0 ? (
          <div className="space-y-2.5">
            {filtered.map((hosp) => (
              <AppCard
                key={hosp.id}
                onClick={() => onSelectHospital(hosp.id)}
                className="p-4 space-y-2"
              >
                <div className="flex items-start justify-between gap-2">
                  <div>
                    <div className="flex flex-wrap items-center gap-1.5">
                      <StatusPill tone={hosp.hasEmergencyRoom ? 'rose' : 'teal'}>
                        {hosp.type}
                      </StatusPill>
                      {hosp.open24Hours && <StatusPill tone="emerald">Open 24/7</StatusPill>}
                    </div>
                    <h3 className="mt-1.5 text-sm font-bold text-slate-900 dark:text-white">
                      {hosp.name}
                    </h3>
                  </div>
                  <div className="text-right shrink-0">
                    <span className="font-mono text-xs font-bold text-teal-700 dark:text-teal-400">
                      {hosp.distanceKm} km
                    </span>
                    <p className="text-[10px] text-slate-400">~{hosp.etaMinutes} min</p>
                  </div>
                </div>

                <p className="flex items-center gap-1.5 text-[11px] text-slate-500 dark:text-slate-400">
                  <MapPin className="h-3.5 w-3.5 shrink-0 text-slate-400" />
                  {hosp.address}
                </p>

                <div className="flex flex-wrap gap-1 pt-1">
                  {hosp.departments.slice(0, 3).map((dep) => (
                    <span
                      key={dep}
                      className="rounded-md bg-slate-100 dark:bg-slate-800 px-2 py-0.5 text-[10px] font-medium text-slate-600 dark:text-slate-300"
                    >
                      {dep}
                    </span>
                  ))}
                </div>
              </AppCard>
            ))}
          </div>
        ) : (
          <EmptyStateCard
            title="No matching hospitals"
            description="Adjust your search query or specialty filter."
            actionLabel="Reset Search"
            onAction={() => {
              setQuery('');
              setFilter('all');
            }}
          />
        )}
      </div>
    </div>
  );
};

const HospitalDetailSubScreen: React.FC<{
  hospital: HospitalItem;
  onBack: () => void;
}> = ({ hospital, onBack }) => {
  const [routeTriggered, setRouteTriggered] = useState(false);

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Hospital Details"
        subtitle={hospital.coordinatesLabel}
        onBack={onBack}
      />
      <div className="p-4 space-y-4">
        {/* Schematic Route Map Preview */}
        <div className="relative overflow-hidden rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-100 dark:bg-slate-900 p-4">
          <svg
            viewBox="0 0 320 120"
            className="h-28 w-full"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
          >
            <path
              d="M10 95H310M40 20V110M150 15V110M260 15V110M10 45H310"
              stroke="currentColor"
              className="text-slate-300 dark:text-slate-800"
              strokeWidth="6"
            />
            <path
              d="M48 92C90 92 105 45 150 45H255"
              stroke="#0D9488"
              strokeWidth="4"
              strokeDasharray="6 4"
              strokeLinecap="round"
            />
            <circle cx="48" cy="92" r="6" fill="#0284C7" />
            <circle cx="255" cy="45" r="8" fill="#DC2626" />
          </svg>
          <div className="mt-2 flex items-center justify-between text-[11px]">
            <span className="font-semibold text-slate-700 dark:text-slate-300">
              Estimated Travel: ~{hospital.etaMinutes} mins ({hospital.distanceKm} km)
            </span>
            <SampleDataBadge label="Geoapify UI Preview" />
          </div>
        </div>

        <AppCard className="p-4 space-y-3">
          <div className="flex flex-wrap gap-1.5">
            <StatusPill tone={hospital.hasEmergencyRoom ? 'rose' : 'teal'}>
              {hospital.type}
            </StatusPill>
            <StatusPill tone={hospital.open24Hours ? 'emerald' : 'amber'}>
              {hospital.open24Hours ? 'Open 24 Hours' : 'Daytime Clinic Hours'}
            </StatusPill>
          </div>

          <h2 className="text-base font-bold text-slate-900 dark:text-white">
            {hospital.name}
          </h2>
          <p className="text-xs text-slate-600 dark:text-slate-400">{hospital.address}</p>
          <p className="font-mono text-xs font-semibold text-slate-800 dark:text-slate-200">
            Desk: {hospital.phone}
          </p>

          <div className="border-t border-slate-100 dark:border-slate-800 pt-3">
            <p className="text-xs font-bold text-slate-800 dark:text-slate-200 mb-1.5">
              Departments &amp; Services
            </p>
            <div className="flex flex-wrap gap-1.5">
              {hospital.departments.map((d) => (
                <span
                  key={d}
                  className="rounded-lg border border-slate-200 dark:border-slate-700 px-2.5 py-1 text-[11px] font-medium text-slate-700 dark:text-slate-300"
                >
                  {d}
                </span>
              ))}
            </div>
          </div>

          <div className="grid grid-cols-2 gap-2.5 pt-2">
            <button
              type="button"
              onClick={() => setRouteTriggered(true)}
              className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-teal-700 hover:bg-teal-800 py-2.5 text-xs font-bold text-white"
            >
              <Navigation className="h-3.5 w-3.5" />
              Directions
            </button>
            <button
              type="button"
              onClick={() => setRouteTriggered(true)}
              className="inline-flex items-center justify-center gap-1.5 rounded-xl border border-slate-200 dark:border-slate-700 py-2.5 text-xs font-bold text-slate-800 dark:text-slate-200"
            >
              <Phone className="h-3.5 w-3.5" />
              Call Desk
            </button>
          </div>

          {routeTriggered && (
            <p className="rounded-xl bg-teal-50 dark:bg-teal-950/50 p-2.5 text-[11px] text-teal-800 dark:text-teal-300">
              Prototype preview: Launches native Android Maps / Dialer intent in Flutter.
            </p>
          )}
        </AppCard>
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 3. NOTIFICATION CENTRE SUB-SCREEN                                          */
/* -------------------------------------------------------------------------- */
const NotificationCentreSubScreen: React.FC<{
  notifications: AppNotification[];
  onToggleRead: (id: string) => void;
  onMarkAllRead: () => void;
  onJumpTab: (tab: PrimaryTab) => void;
  onBack: () => void;
}> = ({ notifications, onToggleRead, onMarkAllRead, onJumpTab, onBack }) => {
  const [onlyUnread, setOnlyUnread] = useState(false);
  const list = onlyUnread ? notifications.filter((n) => !n.read) : notifications;

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Notification Centre"
        subtitle="Medication, hydration & Health Connect alerts"
        onBack={onBack}
        rightSlot={
          <button
            type="button"
            onClick={onMarkAllRead}
            className="inline-flex items-center gap-1 rounded-lg px-2 py-1 text-[11px] font-semibold text-teal-700 dark:text-teal-400 hover:bg-teal-50 dark:hover:bg-teal-950/50"
          >
            <CheckCheck className="h-3.5 w-3.5" />
            Mark all read
          </button>
        }
      />
      <div className="p-4 space-y-3">
        <div className="flex gap-2">
          <button
            type="button"
            onClick={() => setOnlyUnread(false)}
            className={`rounded-full px-3 py-1 text-xs font-semibold ${
              !onlyUnread
                ? 'bg-teal-700 text-white'
                : 'bg-slate-200 dark:bg-slate-800 text-slate-600 dark:text-slate-300'
            }`}
          >
            All ({notifications.length})
          </button>
          <button
            type="button"
            onClick={() => setOnlyUnread(true)}
            className={`rounded-full px-3 py-1 text-xs font-semibold ${
              onlyUnread
                ? 'bg-teal-700 text-white'
                : 'bg-slate-200 dark:bg-slate-800 text-slate-600 dark:text-slate-300'
            }`}
          >
            Unread ({notifications.filter((n) => !n.read).length})
          </button>
        </div>

        {list.length > 0 ? (
          <div className="space-y-2">
            {list.map((n) => (
              <AppCard
                key={n.id}
                className={`p-3.5 ${
                  !n.read
                    ? 'border-l-4 border-l-teal-600 bg-teal-50/30 dark:bg-teal-950/20'
                    : ''
                }`}
              >
                <div className="flex items-start justify-between gap-2">
                  <div className="min-w-0">
                    <div className="flex items-center gap-2">
                      {!n.read && (
                        <span className="h-2 w-2 rounded-full bg-teal-600 shrink-0" />
                      )}
                      <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                        {n.title}
                      </h3>
                    </div>
                    <p className="mt-1 text-xs text-slate-600 dark:text-slate-400 leading-relaxed">
                      {n.body}
                    </p>
                    <div className="mt-2 flex items-center gap-3 text-[11px]">
                      <span className="text-slate-400">{n.timestamp}</span>
                      <button
                        type="button"
                        onClick={() => onToggleRead(n.id)}
                        className="font-semibold text-teal-700 dark:text-teal-400 hover:underline"
                      >
                        {n.read ? 'Mark unread' : 'Mark read'}
                      </button>
                      {n.targetTab && (
                        <button
                          type="button"
                          onClick={() => {
                            if (!n.read) onToggleRead(n.id);
                            onJumpTab(n.targetTab!);
                          }}
                          className="font-semibold text-slate-700 dark:text-slate-300 hover:underline"
                        >
                          Open section →
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              </AppCard>
            ))}
          </div>
        ) : (
          <EmptyStateCard
            title="You're all caught up"
            description="No unread notifications right now."
            actionLabel="Show All History"
            onAction={() => setOnlyUnread(false)}
          />
        )}
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 4. PHYSICAL ACTIVITIES CATALOG SUB-SCREEN (Exercises, Yoga, Sports)        */
/* -------------------------------------------------------------------------- */
const ActivitiesCatalogSubScreen: React.FC<{
  initialCategory?: ActivityCategory;
  onSelectActivity: (id: string) => void;
  onOpenHistory: () => void;
  onBack: () => void;
}> = ({ initialCategory = 'exercises', onSelectActivity, onOpenHistory, onBack }) => {
  const [cat, setCat] = useState<ActivityCategory>(initialCategory);
  const [search, setSearch] = useState('');

  const filtered = PHYSICAL_ACTIVITIES.filter(
    (a) =>
      a.category === cat &&
      (a.name.toLowerCase().includes(search.toLowerCase()) ||
        a.subtitle.toLowerCase().includes(search.toLowerCase()))
  );

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Physical Activities"
        subtitle="24 curated Exercises, Yoga & Sports sessions"
        onBack={onBack}
        rightSlot={
          <button
            type="button"
            onClick={onOpenHistory}
            className="inline-flex items-center gap-1 rounded-xl border border-slate-200 dark:border-slate-700 px-2.5 py-1.5 text-[11px] font-semibold text-slate-700 dark:text-slate-200"
          >
            <History className="h-3.5 w-3.5" />
            History
          </button>
        }
      />
      <div className="p-4 space-y-3.5">
        {/* 3 Distinct Category Tabs: A. Exercises, B. Yoga, C. Sports */}
        <div className="grid grid-cols-3 gap-2">
          {[
            {
              id: 'exercises' as const,
              label: 'Exercises',
              count: PHYSICAL_ACTIVITIES.filter((x) => x.category === 'exercises').length,
              icon: Dumbbell,
            },
            {
              id: 'yoga' as const,
              label: 'Yoga',
              count: PHYSICAL_ACTIVITIES.filter((x) => x.category === 'yoga').length,
              icon: Sparkles,
            },
            {
              id: 'sports' as const,
              label: 'Sports',
              count: PHYSICAL_ACTIVITIES.filter((x) => x.category === 'sports').length,
              icon: Trophy,
            },
          ].map((tab) => {
            const Icon = tab.icon;
            const active = cat === tab.id;
            return (
              <button
                key={tab.id}
                type="button"
                onClick={() => setCat(tab.id)}
                className={`flex flex-col items-center rounded-2xl border p-2.5 transition-all ${
                  active
                    ? 'border-teal-600 bg-teal-50 dark:border-teal-400 dark:bg-teal-950/60 text-teal-800 dark:text-teal-200'
                    : 'border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-slate-600 dark:text-slate-400'
                }`}
              >
                <Icon className="h-4 w-4" />
                <span className="mt-1 text-xs font-bold">{tab.label}</span>
                <span className="text-[10px] opacity-75">{tab.count} types</span>
              </button>
            );
          })}
        </div>

        {/* Quick Search */}
        <div className="flex items-center gap-2 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-3 py-2">
          <Search className="h-3.5 w-3.5 text-slate-400" />
          <input
            type="text"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder={`Filter ${cat}...`}
            className="w-full bg-transparent text-xs text-slate-900 dark:text-white focus:outline-none"
          />
        </div>

        {/* Activity List */}
        <div className="space-y-2">
          {filtered.map((act) => (
            <AppCard
              key={act.id}
              onClick={() => onSelectActivity(act.id)}
              className="flex items-center justify-between gap-3 p-3.5"
            >
              <div className="min-w-0">
                <div className="flex items-center gap-2">
                  <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                    {act.name}
                  </h3>
                  <StatusPill
                    tone={
                      act.category === 'exercises'
                        ? 'emerald'
                        : act.category === 'yoga'
                        ? 'indigo'
                        : 'amber'
                    }
                  >
                    {act.intensity}
                  </StatusPill>
                </div>
                <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                  {act.subtitle}
                </p>
                <p className="mt-1 font-mono text-[10px] text-slate-400">
                  Suggested: {act.recommendedMinutes} min
                </p>
              </div>
              <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
                <Play className="h-4 w-4" />
              </div>
            </AppCard>
          ))}
        </div>
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 5. REUSABLE ACTIVITY SESSION SCREEN (Start, Pause, Resume, Finish, Summary)*/
/* -------------------------------------------------------------------------- */
const ReusableActivitySessionSubScreen: React.FC<{
  activityId: string;
  history: ActivityHistoryRecord[];
  onSaveCompleted: (rec: ActivityHistoryRecord) => void;
  onOpenHistory: () => void;
  onBack: () => void;
}> = ({ activityId, history, onSaveCompleted, onOpenHistory, onBack }) => {
  const activity =
    PHYSICAL_ACTIVITIES.find((a) => a.id === activityId) || PHYSICAL_ACTIVITIES[0];
  const [status, setStatus] = useState<SessionStatus>('idle');
  const [seconds, setSeconds] = useState(0);
  const [effort, setEffort] = useState<'Light' | 'Moderate' | 'Focused'>('Moderate');
  const [sessionNote, setSessionNote] = useState('');
  const [savedBanner, setSavedBanner] = useState(false);

  useEffect(() => {
    if (status !== 'running') return;
    const id = window.setInterval(() => setSeconds((s) => s + 1), 1000);
    return () => window.clearInterval(id);
  }, [status]);

  const handleFinish = () => {
    setStatus('completed');
    if (seconds === 0) setSeconds(60); // Ensure at least 1m preview if tapped immediately
  };

  const handleSaveToHistory = () => {
    onSaveCompleted({
      id: `act-hist-${Date.now()}`,
      activityId: activity.id,
      activityName: activity.name,
      category: activity.category,
      durationSeconds: seconds,
      completedAt: 'Just now (Prototype Session)',
      perceivedEffort: effort,
      notes: sessionNote.trim() || `${activity.name} session completed.`,
      isSamplePreview: false,
    });
    setSavedBanner(true);
  };

  const recentForCategory = history.filter((h) => h.category === activity.category).slice(0, 3);

  return (
    <div className="pb-6">
      <SubScreenHeader
        title={activity.name}
        subtitle={`Reusable ${activity.category.toUpperCase()} Session Controller`}
        onBack={onBack}
        rightSlot={
          <button
            type="button"
            onClick={onOpenHistory}
            className="text-xs font-semibold text-teal-700 dark:text-teal-400 hover:underline"
          >
            History
          </button>
        }
      />

      <div className="p-4 space-y-4">
        {/* Bespoke Reusable Illustration */}
        <ActivitySessionIllustration
          category={activity.category}
          isRunning={status === 'running'}
        />

        {/* Session Timer & Current Status Card */}
        <AppCard className="p-5 text-center space-y-3">
          <div className="flex items-center justify-center gap-2">
            <StatusPill
              tone={
                status === 'running'
                  ? 'emerald'
                  : status === 'paused'
                  ? 'amber'
                  : status === 'completed'
                  ? 'teal'
                  : 'slate'
              }
            >
              {status === 'idle' && 'Ready to Start'}
              {status === 'running' && 'Session In Progress'}
              {status === 'paused' && 'Session Paused'}
              {status === 'completed' && 'Completed Session Summary'}
            </StatusPill>
            <span className="text-[11px] text-slate-400 capitalize">
              · {activity.category}
            </span>
          </div>

          <div className="font-mono text-4xl font-extrabold tracking-tight tabular-nums text-slate-900 dark:text-white">
            {formatDuration(seconds)}
          </div>
          <p className="text-xs text-slate-500 dark:text-slate-400">
            {activity.subtitle} · Target {activity.recommendedMinutes} min
          </p>

          {/* Controls: Start / Pause / Resume / Finish */}
          {status === 'idle' && (
            <div className="pt-2">
              <button
                type="button"
                onClick={() => setStatus('running')}
                className="inline-flex w-full items-center justify-center gap-2 rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 py-3.5 text-sm font-bold text-white shadow-xs"
              >
                <Play className="h-4 w-4 fill-current" />
                Start {activity.name}
              </button>
            </div>
          )}

          {status === 'running' && (
            <div className="space-y-2 pt-2">
              <div className="grid grid-cols-2 gap-2.5">
                <button
                  type="button"
                  onClick={() => setStatus('paused')}
                  className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-amber-600 hover:bg-amber-700 py-3 text-xs font-bold text-white"
                >
                  <Pause className="h-4 w-4" />
                  Pause
                </button>
                <button
                  type="button"
                  onClick={handleFinish}
                  className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-rose-600 hover:bg-rose-700 py-3 text-xs font-bold text-white"
                >
                  <Square className="h-3.5 w-3.5 fill-current" />
                  Finish / Stop
                </button>
              </div>
              <button
                type="button"
                onClick={() => setSeconds((s) => s + 300)}
                className="inline-flex items-center gap-1 text-[11px] font-semibold text-slate-500 hover:text-teal-600"
              >
                <FastForward className="h-3 w-3" />
                Prototype helper: +5 min elapsed
              </button>
            </div>
          )}

          {status === 'paused' && (
            <div className="grid grid-cols-2 gap-2.5 pt-2">
              <button
                type="button"
                onClick={() => setStatus('running')}
                className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-teal-700 hover:bg-teal-800 py-3 text-xs font-bold text-white"
              >
                <Play className="h-4 w-4 fill-current" />
                Resume
              </button>
              <button
                type="button"
                onClick={handleFinish}
                className="inline-flex items-center justify-center gap-1.5 rounded-xl bg-rose-600 hover:bg-rose-700 py-3 text-xs font-bold text-white"
              >
                <Square className="h-3.5 w-3.5 fill-current" />
                Finish / Stop
              </button>
            </div>
          )}
        </AppCard>

        {/* Completed Session Summary Card */}
        {status === 'completed' && (
          <AppCard className="p-4 space-y-3 border-teal-300 dark:border-teal-700">
            <h3 className="text-sm font-bold text-slate-900 dark:text-white">
              Session Summary
            </h3>
            <div className="grid grid-cols-2 gap-2.5 text-xs">
              <div className="rounded-xl bg-slate-50 dark:bg-slate-800/70 p-2.5">
                <span className="text-[10px] uppercase text-slate-400 font-semibold">
                  Duration
                </span>
                <p className="mt-0.5 font-mono text-sm font-bold text-slate-900 dark:text-white">
                  {formatDuration(seconds)}
                </p>
              </div>
              <div className="rounded-xl bg-slate-50 dark:bg-slate-800/70 p-2.5">
                <span className="text-[10px] uppercase text-slate-400 font-semibold">
                  Category
                </span>
                <p className="mt-0.5 text-sm font-bold capitalize text-slate-900 dark:text-white">
                  {activity.category}
                </p>
              </div>
            </div>

            <div>
              <label className="block text-xs font-bold text-slate-700 dark:text-slate-300 mb-1.5">
                How did the session feel?
              </label>
              <div className="grid grid-cols-3 gap-2">
                {(['Light', 'Moderate', 'Focused'] as const).map((lvl) => (
                  <button
                    key={lvl}
                    type="button"
                    onClick={() => setEffort(lvl)}
                    className={`rounded-xl border py-1.5 text-xs font-semibold ${
                      effort === lvl
                        ? 'border-teal-600 bg-teal-50 text-teal-800 dark:bg-teal-950/60 dark:text-teal-300'
                        : 'border-slate-200 dark:border-slate-700 text-slate-600 dark:text-slate-400'
                    }`}
                  >
                    {lvl}
                  </button>
                ))}
              </div>
            </div>

            <input
              type="text"
              value={sessionNote}
              onChange={(e) => setSessionNote(e.target.value)}
              placeholder="Optional session note..."
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800/60 px-3 py-2 text-xs"
            />

            {!savedBanner ? (
              <div className="flex gap-2">
                <button
                  type="button"
                  onClick={handleSaveToHistory}
                  className="flex-1 rounded-xl bg-teal-700 hover:bg-teal-800 py-2.5 text-xs font-bold text-white"
                >
                  Save to Activity History
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setSeconds(0);
                    setStatus('idle');
                  }}
                  className="rounded-xl border border-slate-200 dark:border-slate-700 px-3.5 py-2.5 text-xs font-semibold text-slate-600 dark:text-slate-300"
                >
                  Reset
                </button>
              </div>
            ) : (
              <div className="space-y-2">
                <p className="rounded-xl bg-emerald-50 dark:bg-emerald-950/40 p-2.5 text-xs font-semibold text-emerald-800 dark:text-emerald-300">
                  Saved to prototype session history! (Persistent storage runs natively in
                  Flutter/Firestore.)
                </p>
                <button
                  type="button"
                  onClick={onOpenHistory}
                  className="w-full rounded-xl border border-teal-600 py-2 text-xs font-bold text-teal-700 dark:text-teal-300"
                >
                  View Activity History →
                </button>
              </div>
            )}
          </AppCard>
        )}

        {/* Recent Category History */}
        <div>
          <SectionHeading
            title="Recent Activity History"
            actionLabel="All Sessions"
            onAction={onOpenHistory}
          />
          <div className="space-y-2">
            {recentForCategory.map((rec) => (
              <AppCard key={rec.id} className="flex items-center justify-between p-3">
                <div>
                  <p className="text-xs font-bold text-slate-900 dark:text-white">
                    {rec.activityName}
                  </p>
                  <p className="text-[11px] text-slate-500">{rec.completedAt}</p>
                </div>
                <span className="font-mono text-xs font-bold text-teal-700 dark:text-teal-400">
                  {Math.max(1, Math.round(rec.durationSeconds / 60))} min
                </span>
              </AppCard>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* 6. ACTIVITY HISTORY SUB-SCREEN                                             */
/* -------------------------------------------------------------------------- */
const ActivityHistorySubScreen: React.FC<{
  history: ActivityHistoryRecord[];
  onStartNew: () => void;
  onBack: () => void;
}> = ({ history, onStartNew, onBack }) => {
  const [catFilter, setCatFilter] = useState<'all' | ActivityCategory>('all');
  const items =
    catFilter === 'all' ? history : history.filter((h) => h.category === catFilter);

  return (
    <div className="pb-6">
      <SubScreenHeader
        title="Activity History"
        subtitle="Exercises, Yoga & Sports sessions"
        onBack={onBack}
        rightSlot={
          <button
            type="button"
            onClick={onStartNew}
            className="inline-flex items-center gap-1 rounded-xl bg-teal-700 px-2.5 py-1.5 text-[11px] font-bold text-white"
          >
            <Plus className="h-3 w-3" />
            Session
          </button>
        }
      />
      <div className="p-4 space-y-3">
        <div className="flex gap-1.5 overflow-x-auto pb-1">
          {(['all', 'exercises', 'yoga', 'sports'] as const).map((c) => (
            <button
              key={c}
              type="button"
              onClick={() => setCatFilter(c)}
              className={`rounded-full px-3 py-1 text-xs font-semibold capitalize ${
                catFilter === c
                  ? 'bg-teal-700 text-white'
                  : 'bg-slate-200 dark:bg-slate-800 text-slate-600 dark:text-slate-300'
              }`}
            >
              {c}
            </button>
          ))}
        </div>

        {items.length > 0 ? (
          <div className="space-y-2.5">
            {items.map((item) => (
              <AppCard key={item.id} className="p-3.5 space-y-1.5">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-2">
                    <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                      {item.activityName}
                    </h3>
                    <StatusPill
                      tone={
                        item.category === 'exercises'
                          ? 'emerald'
                          : item.category === 'yoga'
                          ? 'indigo'
                          : 'amber'
                      }
                    >
                      {item.category}
                    </StatusPill>
                    {item.isSamplePreview && <SampleDataBadge label="Sample" />}
                  </div>
                  <span className="font-mono text-xs font-bold text-slate-900 dark:text-white">
                    {formatDuration(item.durationSeconds)}
                  </span>
                </div>
                <p className="text-[11px] text-slate-500 dark:text-slate-400">
                  {item.completedAt} · Effort: {item.perceivedEffort}
                </p>
                {item.notes && (
                  <p className="text-[11px] text-slate-600 dark:text-slate-300">
                    {item.notes}
                  </p>
                )}
              </AppCard>
            ))}
          </div>
        ) : (
          <EmptyStateCard
            title="No sessions in this category"
            description="Start an exercise, yoga, or sports session to preview history logging."
            actionLabel="Browse Activities"
            onAction={onStartNew}
          />
        )}
      </div>
    </div>
  );
};

/* -------------------------------------------------------------------------- */
/* MAIN SERVICES HUB SCREEN                                                   */
/* -------------------------------------------------------------------------- */
export const ServicesScreen: React.FC<ServicesScreenProps> = ({
  user,
  healthStatus,
  lastSyncLabel,
  screenState,
  subScreen,
  notifications,
  emergencyContacts,
  activityHistory,
  onOpenSubScreen,
  onNavigateTab,
  onTriggerSync,
  onToggleNotificationRead,
  onMarkAllNotificationsRead,
  onAddEmergencyContact,
  onRecordCompletedActivity,
  onResetScreenState,
}) => {
  // Route sub-screens belonging to Services (or shared Notification Centre)
  if (subScreen.type === 'emergency_sos') {
    return (
      <EmergencySosSubScreen
        user={user}
        contacts={emergencyContacts}
        onAddContact={onAddEmergencyContact}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  if (subScreen.type === 'hospitals_list') {
    return (
      <HospitalsFinderSubScreen
        onSelectHospital={(id) =>
          onOpenSubScreen({ type: 'hospital_detail', hospitalId: id })
        }
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  if (subScreen.type === 'hospital_detail') {
    const hosp =
      SAMPLE_HOSPITALS.find((h) => h.id === subScreen.hospitalId) || SAMPLE_HOSPITALS[0];
    return (
      <HospitalDetailSubScreen
        hospital={hosp}
        onBack={() => onOpenSubScreen({ type: 'hospitals_list' })}
      />
    );
  }

  if (subScreen.type === 'notifications') {
    return (
      <NotificationCentreSubScreen
        notifications={notifications}
        onToggleRead={onToggleNotificationRead}
        onMarkAllRead={onMarkAllNotificationsRead}
        onJumpTab={(tab) => {
          onOpenSubScreen({ type: 'none' });
          onNavigateTab(tab);
        }}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  if (subScreen.type === 'activities_catalog') {
    return (
      <ActivitiesCatalogSubScreen
        initialCategory={subScreen.initialCategory}
        onSelectActivity={(id) =>
          onOpenSubScreen({ type: 'activity_session', activityId: id })
        }
        onOpenHistory={() => onOpenSubScreen({ type: 'activity_history' })}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  if (subScreen.type === 'activity_session') {
    return (
      <ReusableActivitySessionSubScreen
        activityId={subScreen.activityId}
        history={activityHistory}
        onSaveCompleted={onRecordCompletedActivity}
        onOpenHistory={() => onOpenSubScreen({ type: 'activity_history' })}
        onBack={() => onOpenSubScreen({ type: 'activities_catalog' })}
      />
    );
  }

  if (subScreen.type === 'activity_history') {
    return (
      <ActivityHistorySubScreen
        history={activityHistory}
        onStartNew={() => onOpenSubScreen({ type: 'activities_catalog' })}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  if (screenState === 'loading') {
    return <LoadingStateSkeleton label="Loading CaringMate Services..." />;
  }

  if (screenState === 'error') {
    return (
      <div className="p-4">
        <ErrorStateCard
          title="Services directory unavailable"
          description="Simulated error state. Retry to view Emergency SOS, Hospital Finder, and Physical Activities."
          onRetry={onResetScreenState}
        />
      </div>
    );
  }

  const unreadCount = notifications.filter((n) => !n.read).length;

  return (
    <div className="space-y-5 px-4 pt-3 pb-6">
      <div>
        <h1 className="text-lg font-bold tracking-tight text-slate-900 dark:text-white">
          Services &amp; Activities
        </h1>
        <p className="text-xs text-slate-500 dark:text-slate-400">
          Emergency assistance, nearby hospitals, alerts &amp; active sessions
        </p>
      </div>

      {screenState === 'empty' ? (
        <EmptyStateCard
          title="No services pinned"
          description="Restore default service modules."
          actionLabel="Restore Services"
          onAction={onResetScreenState}
        />
      ) : (
        <>
          {/* 1. Emergency SOS Prominent Card */}
          <section aria-label="Emergency SOS">
            <button
              type="button"
              onClick={() => onOpenSubScreen({ type: 'emergency_sos' })}
              className="w-full rounded-2xl border border-rose-200 dark:border-rose-900/70 bg-rose-50/90 dark:bg-rose-950/35 p-4 text-left hover:bg-rose-100/80 transition-colors"
            >
              <div className="flex items-start justify-between gap-3">
                <div className="flex items-start gap-3">
                  <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-rose-600 text-white shadow-xs">
                    <PhoneCall className="h-5 w-5" />
                  </div>
                  <div>
                    <div className="flex items-center gap-2">
                      <h2 className="text-sm font-bold text-rose-950 dark:text-rose-100">
                        Emergency SOS
                      </h2>
                      <StatusPill tone="rose">
                        {emergencyContacts.length} Contacts Ready
                      </StatusPill>
                    </div>
                    <p className="mt-1 text-xs leading-relaxed text-rose-900/80 dark:text-rose-200/80">
                      Immediate emergency assistance trigger, primary family contact info, and
                      medical ID summary.
                    </p>
                  </div>
                </div>
                <ChevronRight className="h-4 w-4 shrink-0 text-rose-700 dark:text-rose-400 mt-1" />
              </div>
            </button>
          </section>

          {/* 2. Find Hospitals & Notification Centre Grid */}
          <section aria-label="Care Discovery & Alerts" className="grid grid-cols-2 gap-3">
            <AppCard
              onClick={() => onOpenSubScreen({ type: 'hospitals_list' })}
              className="p-4"
            >
              <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-indigo-50 dark:bg-indigo-950/60 text-indigo-600 dark:text-indigo-400">
                <Building2 className="h-5 w-5" />
              </div>
              <h3 className="mt-3 text-sm font-bold text-slate-900 dark:text-white">
                Find Hospitals
              </h3>
              <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400">
                {SAMPLE_HOSPITALS.length} nearby centers · ER &amp; directions
              </p>
              <span className="mt-2.5 inline-flex items-center gap-1 text-[11px] font-semibold text-indigo-700 dark:text-indigo-400">
                Search nearby <ChevronRight className="h-3 w-3" />
              </span>
            </AppCard>

            <AppCard
              onClick={() => onOpenSubScreen({ type: 'notifications' })}
              className="p-4"
            >
              <div className="flex items-center justify-between">
                <div className="flex h-10 w-10 items-center justify-center rounded-xl bg-amber-50 dark:bg-amber-950/60 text-amber-700 dark:text-amber-400">
                  <Bell className="h-5 w-5" />
                </div>
                {unreadCount > 0 && (
                  <StatusPill tone="rose">{unreadCount} unread</StatusPill>
                )}
              </div>
              <h3 className="mt-3 text-sm font-bold text-slate-900 dark:text-white">
                Notifications
              </h3>
              <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400">
                Alert centre, reminders &amp; read history
              </p>
              <span className="mt-2.5 inline-flex items-center gap-1 text-[11px] font-semibold text-teal-700 dark:text-teal-400">
                Open centre <ChevronRight className="h-3 w-3" />
              </span>
            </AppCard>
          </section>

          {/* 3. Physical Activities: Exercises, Yoga, Sports (24 curated activities, NO chess) */}
          <section aria-label="Physical Activities" className="space-y-3">
            <SectionHeading
              title="Physical Activities"
              subtitle="Exercises, Yoga, and Sports with session timer"
              actionLabel="Session History"
              onAction={() => onOpenSubScreen({ type: 'activity_history' })}
            />

            <div className="space-y-2.5">
              {/* A. Exercises */}
              <AppCard
                onClick={() =>
                  onOpenSubScreen({
                    type: 'activities_catalog',
                    initialCategory: 'exercises',
                  })
                }
                className="p-4"
              >
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-3">
                    <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-emerald-50 dark:bg-emerald-950/60 text-emerald-700 dark:text-emerald-400">
                      <Dumbbell className="h-5 w-5" />
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="text-sm font-bold text-slate-900 dark:text-white">
                          Exercises
                        </h3>
                        <StatusPill tone="emerald">9 Activities</StatusPill>
                      </div>
                      <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                        Walking, Running, Jogging, Treadmill, Stretching, Strength, Jump Rope
                      </p>
                    </div>
                  </div>
                  <ChevronRight className="h-4 w-4 shrink-0 text-slate-400" />
                </div>
              </AppCard>

              {/* B. Yoga */}
              <AppCard
                onClick={() =>
                  onOpenSubScreen({ type: 'activities_catalog', initialCategory: 'yoga' })
                }
                className="p-4"
              >
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-3">
                    <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-indigo-50 dark:bg-indigo-950/60 text-indigo-700 dark:text-indigo-400">
                      <Sparkles className="h-5 w-5" />
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="text-sm font-bold text-slate-900 dark:text-white">
                          Yoga &amp; Mindfulness
                        </h3>
                        <StatusPill tone="indigo">6 Sessions</StatusPill>
                      </div>
                      <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                        Basic Yoga, Surya Namaskar, Meditation, Breathing, Flexibility, Guided
                      </p>
                    </div>
                  </div>
                  <ChevronRight className="h-4 w-4 shrink-0 text-slate-400" />
                </div>
              </AppCard>

              {/* C. Sports (Strictly NO chess) */}
              <AppCard
                onClick={() =>
                  onOpenSubScreen({ type: 'activities_catalog', initialCategory: 'sports' })
                }
                className="p-4"
              >
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-3">
                    <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-2xl bg-amber-50 dark:bg-amber-950/60 text-amber-700 dark:text-amber-400">
                      <Trophy className="h-5 w-5" />
                    </div>
                    <div>
                      <div className="flex items-center gap-2">
                        <h3 className="text-sm font-bold text-slate-900 dark:text-white">
                          Sports
                        </h3>
                        <StatusPill tone="amber">9 Sports</StatusPill>
                      </div>
                      <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                        Badminton, Volleyball, Swimming, Football, Basketball, Cricket, Cycling,
                        Tennis, Table Tennis
                      </p>
                    </div>
                  </div>
                  <ChevronRight className="h-4 w-4 shrink-0 text-slate-400" />
                </div>
              </AppCard>
            </div>

            {/* Quick Start Popular Chips */}
            <div className="flex items-center gap-1.5 overflow-x-auto pt-1 pb-1 mobile-scroll">
              {['ex-walking', 'yg-surya', 'yg-breathing', 'sp-badminton', 'sp-swimming'].map(
                (id) => {
                  const act = PHYSICAL_ACTIVITIES.find((a) => a.id === id)!;
                  return (
                    <button
                      key={id}
                      type="button"
                      onClick={() =>
                        onOpenSubScreen({ type: 'activity_session', activityId: id })
                      }
                      className="inline-flex shrink-0 items-center gap-1.5 rounded-full border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-3 py-1.5 text-[11px] font-semibold text-slate-700 dark:text-slate-200 hover:border-teal-500"
                    >
                      <Play className="h-3 w-3 text-teal-600" />
                      {act.name}
                    </button>
                  );
                }
              )}
            </div>
          </section>

          {/* 4. Health Connect Synchronization Shortcut in Services */}
          <section aria-label="Health Connect Shortcut">
            <SectionHeading title="Device & Health Data Sync" />
            <AppCard className="p-4">
              <div className="flex items-center justify-between gap-3">
                <div className="flex items-center gap-3">
                  <HealthConnectBadgeIcon size={36} />
                  <div>
                    <h3 className="text-xs font-bold text-slate-900 dark:text-white">
                      Health Connect Sync Shortcut
                    </h3>
                    <p className="text-[11px] text-slate-500 dark:text-slate-400">
                      Status:{' '}
                      <span className="font-semibold capitalize">
                        {healthStatus.replace('_', ' ')}
                      </span>{' '}
                      · {lastSyncLabel}
                    </p>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={onTriggerSync}
                  className="inline-flex shrink-0 items-center gap-1.5 rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 px-3 py-2 text-xs font-bold text-white"
                >
                  <RefreshCw
                    className={`h-3.5 w-3.5 ${
                      healthStatus === 'synchronizing' ? 'animate-spin' : ''
                    }`}
                  />
                  Sync
                </button>
              </div>
            </AppCard>
          </section>
        </>
      )}
    </div>
  );
};
