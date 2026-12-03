import React, { useState } from 'react';
import {
  Bell,
  Check,
  ChevronRight,
  Edit3,
  Eye,
  Globe,
  Lock,
  LogOut,
  Mail,
  Moon,
  Phone,
  Shield,
  Sliders,
  Sun,
  Type,
} from 'lucide-react';
import {
  HealthConnectStatus,
  PermissionToggleState,
  ScreenDataState,
  SubScreenRoute,
  ThemeMode,
  UserProfile,
} from '../../types/caringMate';
import { HealthConnectBadgeIcon } from '../brand/CaringMateLogo';
import { HealthConnectPermissionsSubScreen } from './HealthScreen';
import {
  AppCard,
  ErrorStateCard,
  LoadingStateSkeleton,
  PermissionNoticeCard,
  SectionHeading,
  StatusPill,
  SubScreenHeader,
} from '../ui/DesignSystemPrimitives';

interface ProfileScreenProps {
  user: UserProfile;
  onUpdateUser: (user: UserProfile) => void;
  theme: ThemeMode;
  onChangeTheme: (mode: ThemeMode) => void;
  largeText: boolean;
  onToggleLargeText: () => void;
  healthStatus: HealthConnectStatus;
  onChangeHealthStatus: (status: HealthConnectStatus) => void;
  permissions: PermissionToggleState;
  onChangePermissions: (perms: PermissionToggleState) => void;
  screenState: ScreenDataState;
  subScreen: SubScreenRoute;
  onOpenSubScreen: (route: SubScreenRoute) => void;
  onSignOut: () => void;
  onResetScreenState: () => void;
}

export const ProfileScreen: React.FC<ProfileScreenProps> = ({
  user,
  onUpdateUser,
  theme,
  onChangeTheme,
  largeText,
  onToggleLargeText,
  healthStatus,
  onChangeHealthStatus,
  permissions,
  onChangePermissions,
  screenState,
  subScreen,
  onOpenSubScreen,
  onSignOut,
  onResetScreenState,
}) => {
  const [confirmSignOut, setConfirmSignOut] = useState(false);
  const [soundEnabled, setSoundEnabled] = useState(true);
  const [crashReportsEnabled, setCrashReportsEnabled] = useState(true);

  // Edit Profile form local state
  const [editForm, setEditForm] = useState<UserProfile>(user);

  // Sub-screen 1: Edit Profile
  if (subScreen.type === 'edit_profile') {
    return (
      <div className="pb-6">
        <SubScreenHeader
          title="Edit Personal Profile"
          subtitle="Contact & emergency medical details"
          onBack={() => onOpenSubScreen({ type: 'none' })}
        />
        <form
          onSubmit={(e) => {
            e.preventDefault();
            onUpdateUser(editForm);
            onOpenSubScreen({ type: 'none' });
          }}
          className="p-4 space-y-3.5"
        >
          <div className="space-y-1">
            <label className="text-xs font-bold text-slate-700 dark:text-slate-300">
              Full Name
            </label>
            <input
              type="text"
              value={editForm.fullName}
              onChange={(e) => setEditForm({ ...editForm, fullName: e.target.value })}
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs"
            />
          </div>
          <div className="space-y-1">
            <label className="text-xs font-bold text-slate-700 dark:text-slate-300">
              Phone Number
            </label>
            <input
              type="tel"
              value={editForm.phone}
              onChange={(e) => setEditForm({ ...editForm, phone: e.target.value })}
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs"
            />
          </div>
          <div className="space-y-1">
            <label className="text-xs font-bold text-slate-700 dark:text-slate-300">
              Email Address
            </label>
            <input
              type="email"
              value={editForm.email}
              onChange={(e) => setEditForm({ ...editForm, email: e.target.value })}
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2.5 text-xs"
            />
          </div>
          <div className="grid grid-cols-2 gap-3">
            <div className="space-y-1">
              <label className="text-xs font-bold text-slate-700 dark:text-slate-300">
                Date of Birth
              </label>
              <input
                type="text"
                value={editForm.dateOfBirth}
                onChange={(e) =>
                  setEditForm({ ...editForm, dateOfBirth: e.target.value })
                }
                className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3 py-2.5 text-xs"
              />
            </div>
            <div className="space-y-1">
              <label className="text-xs font-bold text-slate-700 dark:text-slate-300">
                Blood Group
              </label>
              <input
                type="text"
                value={editForm.bloodGroup}
                onChange={(e) =>
                  setEditForm({ ...editForm, bloodGroup: e.target.value })
                }
                className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3 py-2.5 text-xs"
              />
            </div>
          </div>
          <div className="space-y-1">
            <label className="text-xs font-bold text-slate-700 dark:text-slate-300">
              Medical Note (Shown in Emergency SOS)
            </label>
            <textarea
              rows={3}
              value={editForm.medicalNote}
              onChange={(e) => setEditForm({ ...editForm, medicalNote: e.target.value })}
              className="w-full rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-900 px-3.5 py-2 text-xs"
            />
          </div>
          <button
            type="submit"
            className="w-full rounded-xl bg-teal-700 hover:bg-teal-800 py-3 text-xs font-bold text-white"
          >
            Save Profile Changes
          </button>
        </form>
      </div>
    );
  }

  // Sub-screen 2: App Permissions (Interactive Permission Request States)
  if (subScreen.type === 'app_permissions') {
    const cyclePerm = (key: keyof PermissionToggleState) => {
      const next =
        permissions[key] === 'granted'
          ? 'prompt'
          : permissions[key] === 'prompt'
          ? 'denied'
          : 'granted';
      onChangePermissions({ ...permissions, [key]: next });
    };

    return (
      <div className="pb-6">
        <SubScreenHeader
          title="App Permissions"
          subtitle="Android runtime permission states"
          onBack={() => onOpenSubScreen({ type: 'none' })}
        />
        <div className="p-4 space-y-4">
          {permissions.location !== 'granted' && (
            <PermissionNoticeCard
              title="Location Permission Needed for Hospital Discovery"
              description="Grant foreground location access when using Find Hospitals so Geoapify can list the closest emergency centers."
              actionLabel="Grant Location Access"
              onGrant={() => onChangePermissions({ ...permissions, location: 'granted' })}
            />
          )}

          <AppCard className="divide-y divide-slate-100 dark:divide-slate-800 p-0 overflow-hidden">
            {[
              {
                key: 'notifications' as const,
                label: 'Notifications (POST_NOTIFICATIONS)',
                desc: 'Medication dose alarms & hydration nudges via FCM / local notifications.',
              },
              {
                key: 'healthConnect' as const,
                label: 'Android Health Connect',
                desc: 'Read permitted vitals, steps, and sleep records.',
              },
              {
                key: 'location' as const,
                label: 'Approximate & Precise Location',
                desc: 'Used only when searching nearby hospitals or during SOS.',
              },
              {
                key: 'activityRecognition' as const,
                label: 'Physical Activity Recognition',
                desc: 'Supports step and movement sessions on Android.',
              },
            ].map((item) => {
              const st = permissions[item.key];
              return (
                <div
                  key={item.key}
                  className="flex items-center justify-between gap-3 p-4"
                >
                  <div className="min-w-0">
                    <p className="text-xs font-bold text-slate-900 dark:text-white">
                      {item.label}
                    </p>
                    <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                      {item.desc}
                    </p>
                  </div>
                  <button
                    type="button"
                    onClick={() => cyclePerm(item.key)}
                    className="shrink-0"
                  >
                    <StatusPill
                      tone={
                        st === 'granted' ? 'emerald' : st === 'prompt' ? 'amber' : 'rose'
                      }
                    >
                      {st === 'granted'
                        ? 'Allowed'
                        : st === 'prompt'
                        ? 'Ask / Prompt'
                        : 'Denied'}
                    </StatusPill>
                  </button>
                </div>
              );
            })}
          </AppCard>

          <p className="text-[11px] text-slate-500 dark:text-slate-400">
            Tip: Tap any permission pill above to cycle between{' '}
            <strong>Allowed</strong>, <strong>Ask / Prompt</strong>, and{' '}
            <strong>Denied</strong> UI states.
          </p>
        </div>
      </div>
    );
  }

  // Sub-screen 3: Health Connect Settings inside Profile
  if (subScreen.type === 'health_connect_settings') {
    return (
      <HealthConnectPermissionsSubScreen
        healthStatus={healthStatus}
        onChangeHealthStatus={onChangeHealthStatus}
        onBack={() => onOpenSubScreen({ type: 'none' })}
      />
    );
  }

  // Sub-screen 4: Privacy Information
  if (subScreen.type === 'privacy_info') {
    return (
      <div className="pb-6">
        <SubScreenHeader
          title="Privacy & Data Protection"
          subtitle="How CaringMate handles personal health data"
          onBack={() => onOpenSubScreen({ type: 'none' })}
        />
        <div className="p-4 space-y-3.5">
          <AppCard className="p-4 space-y-2.5">
            <h2 className="text-sm font-bold text-slate-900 dark:text-white">
              1. Android Health Connect Privacy
            </h2>
            <p className="text-xs leading-relaxed text-slate-600 dark:text-slate-400">
              Health measurements synced through Android Health Connect are read only for the
              record types you explicitly authorize. CaringMate never fabricates clinical
              values when sensors are disconnected.
            </p>
          </AppCard>
          <AppCard className="p-4 space-y-2.5">
            <h2 className="text-sm font-bold text-slate-900 dark:text-white">
              2. Firebase Security &amp; Authentication
            </h2>
            <p className="text-xs leading-relaxed text-slate-600 dark:text-slate-400">
              Account sign-in uses Firebase Authentication (Google, GitHub, Email/Password, or
              Guest) guarded by Firebase App Check and scoped Firestore security rules.
            </p>
          </AppCard>
          <AppCard className="p-4 space-y-2.5">
            <h2 className="text-sm font-bold text-slate-900 dark:text-white">
              3. Location &amp; Emergency Data
            </h2>
            <p className="text-xs leading-relaxed text-slate-600 dark:text-slate-400">
              Location coordinates are used on-demand for Geoapify nearby hospital lookup and
              user-initiated Emergency SOS assistance—never sold or shared for advertising.
            </p>
          </AppCard>
        </div>
      </div>
    );
  }

  if (screenState === 'loading') {
    return <LoadingStateSkeleton label="Loading Profile & Settings..." />;
  }

  if (screenState === 'error') {
    return (
      <div className="p-4">
        <ErrorStateCard
          title="Profile settings unavailable"
          description="Simulated error state for Profile."
          onRetry={onResetScreenState}
        />
      </div>
    );
  }

  const initials = user.fullName
    .split(' ')
    .map((p) => p[0])
    .join('')
    .slice(0, 2)
    .toUpperCase();

  return (
    <div className="space-y-5 px-4 pt-3 pb-6">
      <div>
        <h1 className="text-lg font-bold tracking-tight text-slate-900 dark:text-white">
          Profile &amp; Settings
        </h1>
        <p className="text-xs text-slate-500 dark:text-slate-400">
          Account details, permissions, theme &amp; app preferences
        </p>
      </div>

      {/* Personal Information Card */}
      <AppCard className="p-4">
        <div className="flex items-start justify-between gap-3">
          <div className="flex items-center gap-3.5">
            <div className="flex h-14 w-14 shrink-0 items-center justify-center rounded-2xl bg-teal-700 dark:bg-teal-600 text-lg font-bold text-white shadow-xs">
              {initials}
            </div>
            <div>
              <div className="flex flex-wrap items-center gap-1.5">
                <h2 className="text-base font-bold text-slate-900 dark:text-white">
                  {user.fullName}
                </h2>
                <StatusPill tone="teal">{user.authProvider}</StatusPill>
              </div>
              <p className="mt-0.5 text-[11px] text-slate-500 dark:text-slate-400">
                DOB: {user.dateOfBirth} · Blood Group: {user.bloodGroup}
              </p>
            </div>
          </div>
          <button
            type="button"
            onClick={() => {
              setEditForm(user);
              onOpenSubScreen({ type: 'edit_profile' });
            }}
            className="inline-flex items-center gap-1 rounded-xl border border-slate-200 dark:border-slate-700 px-2.5 py-1.5 text-xs font-semibold text-teal-700 dark:text-teal-300"
          >
            <Edit3 className="h-3.5 w-3.5" />
            Edit
          </button>
        </div>

        {/* Contact Info Rows: Phone & Email */}
        <div className="mt-4 space-y-2 border-t border-slate-100 dark:border-slate-800 pt-3 text-xs">
          <div className="flex items-center justify-between">
            <span className="inline-flex items-center gap-2 text-slate-500 dark:text-slate-400">
              <Phone className="h-3.5 w-3.5 text-teal-600" />
              Phone Number
            </span>
            <span className="font-mono font-semibold text-slate-900 dark:text-white">
              {user.phone}
            </span>
          </div>
          <div className="flex items-center justify-between">
            <span className="inline-flex items-center gap-2 text-slate-500 dark:text-slate-400">
              <Mail className="h-3.5 w-3.5 text-teal-600" />
              Email Address
            </span>
            <span className="font-medium text-slate-900 dark:text-white truncate max-w-[190px]">
              {user.email}
            </span>
          </div>
        </div>
      </AppCard>

      {/* Display & Theme Settings */}
      <section aria-label="Display and Theme">
        <SectionHeading title="Display & Theme" />
        <AppCard className="p-4 space-y-3.5">
          <div>
            <p className="text-xs font-bold text-slate-900 dark:text-white mb-2">
              Appearance Theme
            </p>
            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={() => onChangeTheme('light')}
                className={`flex items-center justify-center gap-2 rounded-xl border py-2.5 text-xs font-bold transition-colors ${
                  theme === 'light'
                    ? 'border-teal-600 bg-teal-50 text-teal-900'
                    : 'border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-400'
                }`}
              >
                <Sun className="h-4 w-4" />
                Light Theme
                {theme === 'light' && <Check className="h-3.5 w-3.5 text-teal-700" />}
              </button>
              <button
                type="button"
                onClick={() => onChangeTheme('dark')}
                className={`flex items-center justify-center gap-2 rounded-xl border py-2.5 text-xs font-bold transition-colors ${
                  theme === 'dark'
                    ? 'border-teal-500 bg-teal-950/60 text-teal-300'
                    : 'border-slate-200 dark:border-slate-800 text-slate-600 dark:text-slate-400'
                }`}
              >
                <Moon className="h-4 w-4" />
                Dark Theme
                {theme === 'dark' && <Check className="h-3.5 w-3.5 text-teal-400" />}
              </button>
            </div>
          </div>

          <div className="flex items-center justify-between border-t border-slate-100 dark:border-slate-800 pt-3">
            <div className="flex items-center gap-2.5">
              <Type className="h-4 w-4 text-teal-600 dark:text-teal-400" />
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  Larger Accessible Text
                </p>
                <p className="text-[11px] text-slate-500 dark:text-slate-400">
                  Increases comfort for everyday reading
                </p>
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={largeText}
              onClick={onToggleLargeText}
              className={`relative h-6 w-11 rounded-full transition-colors ${
                largeText ? 'bg-teal-600' : 'bg-slate-300 dark:bg-slate-700'
              }`}
            >
              <span
                className={`block h-5 w-5 rounded-full bg-white transition-transform ${
                  largeText ? 'translate-x-5.5' : 'translate-x-0.5'
                }`}
              />
            </button>
          </div>
        </AppCard>
      </section>

      {/* Health Connect, Permissions & Privacy Navigation */}
      <section aria-label="Permissions and Privacy">
        <SectionHeading title="Health Data, Permissions & Privacy" />
        <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-100 dark:divide-slate-800 overflow-hidden">
          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'health_connect_settings' })}
            className="flex w-full items-center justify-between gap-3 px-4 py-3.5 text-left hover:bg-slate-50 dark:hover:bg-slate-800/60"
          >
            <div className="flex items-center gap-3">
              <HealthConnectBadgeIcon size={28} />
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  Health Connect Settings
                </p>
                <p className="text-[11px] text-slate-500 capitalize">
                  Status: {healthStatus.replace('_', ' ')}
                </p>
              </div>
            </div>
            <ChevronRight className="h-4 w-4 text-slate-400" />
          </button>

          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'app_permissions' })}
            className="flex w-full items-center justify-between gap-3 px-4 py-3.5 text-left hover:bg-slate-50 dark:hover:bg-slate-800/60"
          >
            <div className="flex items-center gap-3">
              <div className="flex h-7 w-7 items-center justify-center rounded-lg bg-amber-50 dark:bg-amber-950/60 text-amber-700 dark:text-amber-400">
                <Shield className="h-4 w-4" />
              </div>
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  App Permissions
                </p>
                <p className="text-[11px] text-slate-500">
                  Notifications, Location, Activity &amp; Health access
                </p>
              </div>
            </div>
            <ChevronRight className="h-4 w-4 text-slate-400" />
          </button>

          <button
            type="button"
            onClick={() => onOpenSubScreen({ type: 'privacy_info' })}
            className="flex w-full items-center justify-between gap-3 px-4 py-3.5 text-left hover:bg-slate-50 dark:hover:bg-slate-800/60"
          >
            <div className="flex items-center gap-3">
              <div className="flex h-7 w-7 items-center justify-center rounded-lg bg-teal-50 dark:bg-teal-950/60 text-teal-700 dark:text-teal-400">
                <Lock className="h-4 w-4" />
              </div>
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  Privacy Information
                </p>
                <p className="text-[11px] text-slate-500">
                  Data handling, encryption &amp; Firebase App Check
                </p>
              </div>
            </div>
            <ChevronRight className="h-4 w-4 text-slate-400" />
          </button>
        </div>
      </section>

      {/* General Application Settings */}
      <section aria-label="General Application Settings">
        <SectionHeading title="General Application Settings" />
        <AppCard className="divide-y divide-slate-100 dark:divide-slate-800 p-0 overflow-hidden">
          <div className="flex items-center justify-between px-4 py-3">
            <div className="flex items-center gap-2.5">
              <Bell className="h-4 w-4 text-slate-500" />
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  Reminder Chime &amp; Vibration
                </p>
                <p className="text-[11px] text-slate-500">
                  Play gentle tone on medication schedules
                </p>
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={soundEnabled}
              onClick={() => setSoundEnabled((v) => !v)}
              className={`relative h-6 w-11 rounded-full ${
                soundEnabled ? 'bg-teal-600' : 'bg-slate-300 dark:bg-slate-700'
              }`}
            >
              <span
                className={`block h-5 w-5 rounded-full bg-white transition-transform ${
                  soundEnabled ? 'translate-x-5.5' : 'translate-x-0.5'
                }`}
              />
            </button>
          </div>

          <div className="flex items-center justify-between px-4 py-3">
            <div className="flex items-center gap-2.5">
              <Sliders className="h-4 w-4 text-slate-500" />
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  Measurement Units
                </p>
                <p className="text-[11px] text-slate-500">{user.units}</p>
              </div>
            </div>
            <button
              type="button"
              onClick={() =>
                onUpdateUser({
                  ...user,
                  units:
                    user.units === 'Metric (kg, km, ml)'
                      ? 'Imperial (lb, mi, oz)'
                      : 'Metric (kg, km, ml)',
                })
              }
              className="text-xs font-semibold text-teal-700 dark:text-teal-400"
            >
              Switch
            </button>
          </div>

          <div className="flex items-center justify-between px-4 py-3">
            <div className="flex items-center gap-2.5">
              <Eye className="h-4 w-4 text-slate-500" />
              <div>
                <p className="text-xs font-bold text-slate-900 dark:text-white">
                  Diagnostics &amp; Crashlytics
                </p>
                <p className="text-[11px] text-slate-500">
                  Anonymous stability logs for Flutter Android
                </p>
              </div>
            </div>
            <button
              type="button"
              role="switch"
              aria-checked={crashReportsEnabled}
              onClick={() => setCrashReportsEnabled((v) => !v)}
              className={`relative h-6 w-11 rounded-full ${
                crashReportsEnabled ? 'bg-teal-600' : 'bg-slate-300 dark:bg-slate-700'
              }`}
            >
              <span
                className={`block h-5 w-5 rounded-full bg-white transition-transform ${
                  crashReportsEnabled ? 'translate-x-5.5' : 'translate-x-0.5'
                }`}
              />
            </button>
          </div>

          <div className="flex items-center justify-between px-4 py-3 text-xs">
            <span className="inline-flex items-center gap-2 text-slate-500">
              <Globe className="h-4 w-4" />
              Application Version
            </span>
            <span className="font-mono text-[11px] text-slate-500">
              CaringMate v1.4.0 (Android)
            </span>
          </div>
        </AppCard>
      </section>

      {/* Sign Out Section */}
      {!confirmSignOut ? (
        <button
          type="button"
          onClick={() => setConfirmSignOut(true)}
          className="flex w-full items-center justify-center gap-2 rounded-2xl border border-rose-200 dark:border-rose-900/70 bg-rose-50/70 dark:bg-rose-950/30 py-3 text-xs font-bold text-rose-700 dark:text-rose-300 hover:bg-rose-100/70"
        >
          <LogOut className="h-4 w-4" />
          Sign Out
        </button>
      ) : (
        <AppCard className="border-rose-300 dark:border-rose-800 p-4 space-y-3">
          <p className="text-xs font-bold text-slate-900 dark:text-white">
            Sign out of CaringMate ({user.email})?
          </p>
          <p className="text-[11px] text-slate-500 dark:text-slate-400">
            Opens the Firebase Authentication sign-in preview screen (Google, GitHub, Email,
            Guest).
          </p>
          <div className="flex gap-2">
            <button
              type="button"
              onClick={() => setConfirmSignOut(false)}
              className="flex-1 rounded-xl border border-slate-200 dark:border-slate-700 py-2 text-xs font-semibold text-slate-700 dark:text-slate-300"
            >
              Cancel
            </button>
            <button
              type="button"
              onClick={() => {
                setConfirmSignOut(false);
                onSignOut();
              }}
              className="flex-1 rounded-xl bg-rose-600 hover:bg-rose-700 py-2 text-xs font-bold text-white"
            >
              Confirm Sign Out
            </button>
          </div>
        </AppCard>
      )}
    </div>
  );
};
