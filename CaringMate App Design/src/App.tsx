import React, { useEffect, useRef, useState } from 'react';
import {
  Activity,
  Battery,
  CheckCircle2,
  Compass,
  HeartHandshake,
  Home,
  Moon,
  Sliders,
  Sun,
  User,
  Wifi,
} from 'lucide-react';
import {
  ActivityHistoryRecord,
  AppNotification,
  EmergencyContact,
  HealthConnectStatus,
  HydrationConfig,
  HydrationEntry,
  MedicationHistoryEntry,
  MedicationItem,
  PermissionToggleState,
  PrimaryTab,
  ScreenDataState,
  SubScreenRoute,
  ThemeMode,
  UserProfile,
} from './types/caringMate';
import {
  INITIAL_ACTIVITY_HISTORY,
  INITIAL_EMERGENCY_CONTACTS,
  INITIAL_HYDRATION_CONFIG,
  INITIAL_HYDRATION_ENTRIES,
  INITIAL_MEDICATIONS,
  INITIAL_MEDICATION_HISTORY,
  INITIAL_NOTIFICATIONS,
  INITIAL_USER_PROFILE,
} from './data/mockPrototypeData';
import { HomeScreen } from './components/screens/HomeScreen';
import { HealthScreen } from './components/screens/HealthScreen';
import { CareScreen } from './components/screens/CareScreen';
import { ServicesScreen } from './components/screens/ServicesScreen';
import { ProfileScreen } from './components/screens/ProfileScreen';
import {
  AuthSignInPreviewScreen,
  SplashScreenOverlay,
} from './components/screens/SplashScreenOverlay';
import { PrototypeStudioPanel } from './components/studio/PrototypeStudioPanel';

const FIVE_PRIMARY_TABS: {
  id: PrimaryTab;
  label: string;
  icon: React.ComponentType<{ className?: string }>;
}[] = [
  { id: 'home', label: 'Home', icon: Home },
  { id: 'health', label: 'Health', icon: Activity },
  { id: 'care', label: 'Care', icon: HeartHandshake },
  { id: 'services', label: 'Services', icon: Compass },
  { id: 'profile', label: 'Profile', icon: User },
];

export default function App() {
  // Theme & Accessibility
  const [theme, setTheme] = useState<ThemeMode>('light');
  const [largeText, setLargeText] = useState(false);

  // Navigation (Strictly 5 Primary Tabs + Sub-screen Stack)
  const [activeTab, setActiveTab] = useState<PrimaryTab>('home');
  const [subScreen, setSubScreen] = useState<SubScreenRoute>({ type: 'none' });
  const [returnTab, setReturnTab] = useState<PrimaryTab | null>(null);
  const [showSplash, setShowSplash] = useState(false);
  const [showMobileStudioDrawer, setShowMobileStudioDrawer] = useState(false);

  // Simulator & Health Connect States
  const [healthStatus, setHealthStatus] = useState<HealthConnectStatus>('connected');
  const [lastSyncLabel, setLastSyncLabel] = useState('Today, 09:42 AM');
  const [missingBpReading, setMissingBpReading] = useState(false);
  const [screenState, setScreenState] = useState<ScreenDataState>('default');

  // Domain State
  const [user, setUser] = useState<UserProfile>(INITIAL_USER_PROFILE);
  const [medications, setMedications] = useState<MedicationItem[]>(INITIAL_MEDICATIONS);
  const [medicationHistory, setMedicationHistory] = useState<MedicationHistoryEntry[]>(
    INITIAL_MEDICATION_HISTORY
  );
  const [hydrationEntries, setHydrationEntries] = useState<HydrationEntry[]>(
    INITIAL_HYDRATION_ENTRIES
  );
  const [hydrationConfig, setHydrationConfig] = useState<HydrationConfig>(
    INITIAL_HYDRATION_CONFIG
  );
  const [activityHistory, setActivityHistory] = useState<ActivityHistoryRecord[]>(
    INITIAL_ACTIVITY_HISTORY
  );
  const [emergencyContacts, setEmergencyContacts] = useState<EmergencyContact[]>(
    INITIAL_EMERGENCY_CONTACTS
  );
  const [notifications, setNotifications] = useState<AppNotification[]>(
    INITIAL_NOTIFICATIONS
  );
  const [permissions, setPermissions] = useState<PermissionToggleState>({
    notifications: 'granted',
    location: 'granted',
    healthConnect: 'granted',
    activityRecognition: 'granted',
  });

  // Subtle In-Frame Toast
  const [toastMessage, setToastMessage] = useState<string | null>(null);
  const scrollContainerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const root = document.documentElement;
    if (theme === 'dark') {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
  }, [theme]);

  useEffect(() => {
    scrollContainerRef.current?.scrollTo({ top: 0, behavior: 'smooth' });
  }, [activeTab, subScreen.type]);

  const showToast = (msg: string) => {
    setToastMessage(msg);
  };

  useEffect(() => {
    if (!toastMessage) return;
    const id = window.setTimeout(() => setToastMessage(null), 2600);
    return () => window.clearTimeout(id);
  }, [toastMessage]);

  // Smart SubScreen Router preserving Back navigation across tabs
  const handleOpenSubScreen = (route: SubScreenRoute) => {
    if (route.type === 'none') {
      setSubScreen({ type: 'none' });
      if (returnTab) {
        setActiveTab(returnTab);
        setReturnTab(null);
      }
      return;
    }

    const routeOwnerTab: Record<Exclude<SubScreenRoute['type'], 'none'>, PrimaryTab> = {
      health_permissions: 'health',
      medication_detail: 'care',
      medication_form: 'care',
      medication_history: 'care',
      hydration_settings: 'care',
      emergency_sos: 'services',
      hospitals_list: 'services',
      hospital_detail: 'services',
      notifications: 'services',
      activities_catalog: 'services',
      activity_session: 'services',
      activity_history: 'services',
      edit_profile: 'profile',
      app_permissions: 'profile',
      health_connect_settings: 'profile',
      privacy_info: 'profile',
      auth_preview: 'profile',
    };

    const targetOwner = routeOwnerTab[route.type];
    if (targetOwner !== activeTab && subScreen.type === 'none') {
      setReturnTab(activeTab);
      setActiveTab(targetOwner);
    }
    setSubScreen(route);
  };

  const handleTabSelect = (tab: PrimaryTab) => {
    setReturnTab(null);
    setSubScreen({ type: 'none' });
    setActiveTab(tab);
  };

  // Domain Actions
  const handleTriggerSync = () => {
    setHealthStatus('synchronizing');
    window.setTimeout(() => {
      setHealthStatus('connected');
      setLastSyncLabel('Just now');
      showToast('Health Connect synchronized (Sample Preview)');
    }, 900);
  };

  const handleAddWater = (ml: number, containerLabel: string) => {
    const now = new Date();
    const timeStr = now.toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
    const entry: HydrationEntry = {
      id: `hyd-${Date.now()}`,
      amountMl: ml,
      containerLabel,
      timestamp: timeStr,
    };
    setHydrationEntries((prev) => [entry, ...prev]);
    showToast(`+${ml} ml water intake logged`);
  };

  const handleRemoveWater = (id: string) => {
    setHydrationEntries((prev) => prev.filter((e) => e.id !== id));
    showToast('Water entry removed');
  };

  const handleMarkMedicationTaken = (id: string) => {
    const target = medications.find((m) => m.id === id);
    if (!target) return;
    setMedications((prev) =>
      prev.map((m) =>
        m.id === id
          ? {
              ...m,
              takenToday: true,
              skippedToday: false,
              remainingCount: Math.max(0, m.remainingCount - 1),
            }
          : m
      )
    );
    const nowStr = new Date().toLocaleTimeString([], {
      hour: '2-digit',
      minute: '2-digit',
    });
    setMedicationHistory((prev) => [
      {
        id: `mh-${Date.now()}`,
        medicationId: target.id,
        medicationName: target.name,
        dosage: target.dosage,
        scheduledTime: target.nextDoseTime,
        loggedAt: nowStr,
        dateLabel: 'Today',
        status: 'taken',
      },
      ...prev,
    ]);
    showToast(`${target.name} marked as taken`);
  };

  const handleSkipMedication = (id: string) => {
    const target = medications.find((m) => m.id === id);
    if (!target) return;
    setMedications((prev) =>
      prev.map((m) => (m.id === id ? { ...m, skippedToday: true } : m))
    );
    const nowStr = new Date().toLocaleTimeString([], {
      hour: '2-digit',
      minute: '2-digit',
    });
    setMedicationHistory((prev) => [
      {
        id: `mh-${Date.now()}`,
        medicationId: target.id,
        medicationName: target.name,
        dosage: target.dosage,
        scheduledTime: target.nextDoseTime,
        loggedAt: nowStr,
        dateLabel: 'Today',
        status: 'skipped',
      },
      ...prev,
    ]);
    showToast(`${target.name} skipped for today`);
  };

  const handleSaveMedication = (med: MedicationItem, isNew: boolean) => {
    if (isNew) {
      setMedications((prev) => [med, ...prev]);
      showToast(`${med.name} added to Care schedule`);
    } else {
      setMedications((prev) => prev.map((m) => (m.id === med.id ? med : m)));
      showToast(`${med.name} updated`);
    }
  };

  const handleDeleteMedication = (id: string) => {
    setMedications((prev) => prev.filter((m) => m.id !== id));
    showToast('Medication removed');
  };

  const handleToggleNotificationRead = (id: string) => {
    setNotifications((prev) =>
      prev.map((n) => (n.id === id ? { ...n, read: !n.read } : n))
    );
  };

  const handleMarkAllNotificationsRead = () => {
    setNotifications((prev) => prev.map((n) => ({ ...n, read: true })));
    showToast('All notifications marked read');
  };

  const unreadNotifications = notifications.filter((n) => !n.read).length;

  return (
    <div
      className={`min-h-screen bg-slate-100 dark:bg-slate-950 text-slate-900 dark:text-slate-100 ${
        largeText ? 'text-[106%]' : ''
      }`}
    >
      {/* Mobile-only top bar to open Simulator */}
      <div className="flex lg:hidden items-center justify-between border-b border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 px-4 py-2.5">
        <span className="text-xs font-bold text-slate-800 dark:text-slate-200">
          CaringMate Prototype
        </span>
        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={() => setTheme(theme === 'light' ? 'dark' : 'light')}
            className="rounded-lg border border-slate-200 dark:border-slate-700 p-1.5"
            aria-label="Toggle theme"
          >
            {theme === 'light' ? (
              <Moon className="h-3.5 w-3.5" />
            ) : (
              <Sun className="h-3.5 w-3.5 text-amber-400" />
            )}
          </button>
          <button
            type="button"
            onClick={() => setShowMobileStudioDrawer((v) => !v)}
            className="inline-flex items-center gap-1 rounded-lg bg-teal-700 px-2.5 py-1.5 text-[11px] font-bold text-white"
          >
            <Sliders className="h-3 w-3" />
            {showMobileStudioDrawer ? 'Close Spec' : 'States & Spec'}
          </button>
        </div>
      </div>

      {showMobileStudioDrawer && (
        <div className="lg:hidden p-3 border-b border-slate-200 dark:border-slate-800">
          <PrototypeStudioPanel
            activeTab={activeTab}
            subScreen={subScreen}
            theme={theme}
            onChangeTheme={setTheme}
            largeText={largeText}
            onToggleLargeText={() => setLargeText((v) => !v)}
            healthStatus={healthStatus}
            onChangeHealthStatus={setHealthStatus}
            missingBpReading={missingBpReading}
            onToggleMissingBp={() => setMissingBpReading((v) => !v)}
            screenState={screenState}
            onChangeScreenState={setScreenState}
            onJumpTo={(tab, sub) => {
              setReturnTab(null);
              setActiveTab(tab);
              setSubScreen(sub || { type: 'none' });
              setShowMobileStudioDrawer(false);
            }}
            onShowSplash={() => {
              setShowSplash(true);
              setShowMobileStudioDrawer(false);
            }}
            onShowAuthPreview={() => {
              setSubScreen({ type: 'auth_preview' });
              setShowMobileStudioDrawer(false);
            }}
          />
        </div>
      )}

      {/* Main Workspace Layout: Centered Android Mobile Device + Architecture Studio */}
      <main className="mx-auto flex max-w-7xl flex-col lg:flex-row items-center lg:items-start justify-center gap-8 px-2 sm:px-6 py-4 lg:py-8">
        {/* ANDROID MOBILE VIEWPORT */}
        <div className="relative flex w-full max-w-[404px] shrink-0 flex-col overflow-hidden rounded-[38px] border-[7px] border-slate-900 dark:border-slate-800 bg-slate-50 dark:bg-slate-950 shadow-2xl h-[832px]">
          {/* Android Status Bar */}
          <div className="flex h-8 shrink-0 items-center justify-between bg-white dark:bg-slate-900 px-5 text-[11px] font-semibold text-slate-700 dark:text-slate-300 select-none border-b border-slate-100 dark:border-slate-800/70">
            <span className="font-mono tabular-nums">09:42</span>
            <div className="h-2.5 w-2.5 rounded-full bg-slate-900 dark:bg-slate-700" />
            <div className="flex items-center gap-1.5">
              <Wifi className="h-3.5 w-3.5" />
              <Battery className="h-3.5 w-3.5" />
            </div>
          </div>

          {/* Optional Splash Screen Overlay */}
          {showSplash && <SplashScreenOverlay onDismiss={() => setShowSplash(false)} />}

          {/* In-Device Toast Notification */}
          {toastMessage && (
            <div className="pointer-events-none absolute top-11 inset-x-4 z-40 flex justify-center">
              <div className="inline-flex items-center gap-1.5 rounded-full bg-slate-900/95 dark:bg-teal-900/95 px-3.5 py-1.5 text-xs font-semibold text-white shadow-md">
                <CheckCircle2 className="h-3.5 w-3.5 text-teal-400" />
                <span>{toastMessage}</span>
              </div>
            </div>
          )}

          {/* Scrollable Screen Viewport */}
          <div
            ref={scrollContainerRef}
            className="flex-1 overflow-y-auto mobile-scroll bg-slate-50/90 dark:bg-slate-950"
          >
            {subScreen.type === 'auth_preview' ? (
              <AuthSignInPreviewScreen
                onSignIn={(provider) => {
                  setUser((prev) => ({
                    ...prev,
                    authProvider: provider,
                    fullName: provider === 'Guest' ? 'Guest User' : 'Aarav Mehta',
                  }));
                  setSubScreen({ type: 'none' });
                  setActiveTab('home');
                  showToast(`Signed in via ${provider}`);
                }}
              />
            ) : (
              <>
                {activeTab === 'home' && (
                  <HomeScreen
                    user={user}
                    healthStatus={healthStatus}
                    lastSyncLabel={lastSyncLabel}
                    missingBpReading={missingBpReading}
                    screenState={screenState}
                    medications={medications}
                    hydrationEntries={hydrationEntries}
                    hydrationConfig={hydrationConfig}
                    activityHistory={activityHistory}
                    unreadNotifications={unreadNotifications}
                    onNavigateTab={handleTabSelect}
                    onOpenSubScreen={handleOpenSubScreen}
                    onQuickAddWater={handleAddWater}
                    onMarkMedicationTaken={handleMarkMedicationTaken}
                    onTriggerSync={handleTriggerSync}
                    onResetScreenState={() => setScreenState('default')}
                  />
                )}

                {activeTab === 'health' && (
                  <HealthScreen
                    healthStatus={healthStatus}
                    onChangeHealthStatus={setHealthStatus}
                    lastSyncLabel={lastSyncLabel}
                    missingBpReading={missingBpReading}
                    screenState={screenState}
                    subScreen={subScreen}
                    onOpenSubScreen={handleOpenSubScreen}
                    onTriggerSync={handleTriggerSync}
                    onResetScreenState={() => setScreenState('default')}
                  />
                )}

                {activeTab === 'care' && (
                  <CareScreen
                    medications={medications}
                    medicationHistory={medicationHistory}
                    hydrationEntries={hydrationEntries}
                    hydrationConfig={hydrationConfig}
                    screenState={screenState}
                    subScreen={subScreen}
                    onOpenSubScreen={handleOpenSubScreen}
                    onMarkMedicationTaken={handleMarkMedicationTaken}
                    onSkipMedication={handleSkipMedication}
                    onSaveMedication={handleSaveMedication}
                    onDeleteMedication={handleDeleteMedication}
                    onAddWater={handleAddWater}
                    onRemoveWaterEntry={handleRemoveWater}
                    onUpdateHydrationConfig={(cfg) => {
                      setHydrationConfig(cfg);
                      showToast('Hydration settings updated');
                    }}
                    onResetScreenState={() => setScreenState('default')}
                  />
                )}

                {activeTab === 'services' && (
                  <ServicesScreen
                    user={user}
                    healthStatus={healthStatus}
                    lastSyncLabel={lastSyncLabel}
                    screenState={screenState}
                    subScreen={subScreen}
                    notifications={notifications}
                    emergencyContacts={emergencyContacts}
                    activityHistory={activityHistory}
                    onOpenSubScreen={handleOpenSubScreen}
                    onNavigateTab={handleTabSelect}
                    onTriggerSync={handleTriggerSync}
                    onToggleNotificationRead={handleToggleNotificationRead}
                    onMarkAllNotificationsRead={handleMarkAllNotificationsRead}
                    onAddEmergencyContact={(contact) => {
                      setEmergencyContacts((prev) => [...prev, contact]);
                      showToast(`${contact.name} added to SOS contacts`);
                    }}
                    onRecordCompletedActivity={(rec) => {
                      setActivityHistory((prev) => [rec, ...prev]);
                      showToast(`${rec.activityName} saved to history`);
                    }}
                    onResetScreenState={() => setScreenState('default')}
                  />
                )}

                {activeTab === 'profile' && (
                  <ProfileScreen
                    user={user}
                    onUpdateUser={(updated) => {
                      setUser(updated);
                      showToast('Profile updated');
                    }}
                    theme={theme}
                    onChangeTheme={setTheme}
                    largeText={largeText}
                    onToggleLargeText={() => setLargeText((v) => !v)}
                    healthStatus={healthStatus}
                    onChangeHealthStatus={setHealthStatus}
                    permissions={permissions}
                    onChangePermissions={setPermissions}
                    screenState={screenState}
                    subScreen={subScreen}
                    onOpenSubScreen={handleOpenSubScreen}
                    onSignOut={() => setSubScreen({ type: 'auth_preview' })}
                    onResetScreenState={() => setScreenState('default')}
                  />
                )}
              </>
            )}
          </div>

          {/* MUST PRESERVE: EXACT FIVE-TAB BOTTOM NAVIGATION BAR */}
          {subScreen.type !== 'auth_preview' && (
            <nav
              aria-label="Primary Bottom Navigation"
              className="shrink-0 border-t border-slate-200/90 dark:border-slate-800 bg-white dark:bg-slate-900 px-2 pt-1.5 pb-3"
            >
              <div className="grid grid-cols-5 gap-1">
                {FIVE_PRIMARY_TABS.map((tab) => {
                  const Icon = tab.icon;
                  const isActive = activeTab === tab.id;
                  return (
                    <button
                      key={tab.id}
                      type="button"
                      onClick={() => handleTabSelect(tab.id)}
                      className={`flex flex-col items-center justify-center gap-1 rounded-xl py-1.5 transition-colors ${
                        isActive
                          ? 'text-teal-700 dark:text-teal-400'
                          : 'text-slate-500 dark:text-slate-400 hover:text-slate-800 dark:hover:text-slate-200'
                      }`}
                    >
                      <div
                        className={`flex h-7 w-12 items-center justify-center rounded-full transition-colors ${
                          isActive
                            ? 'bg-teal-100/90 dark:bg-teal-950/80'
                            : 'bg-transparent'
                        }`}
                      >
                        <Icon className="h-4 w-4" />
                      </div>
                      <span
                        className={`text-[11px] leading-none ${
                          isActive ? 'font-bold' : 'font-medium'
                        }`}
                      >
                        {tab.label}
                      </span>
                    </button>
                  );
                })}
              </div>
              {/* Android Gesture Pill */}
              <div className="mx-auto mt-2 h-1 w-28 rounded-full bg-slate-300 dark:bg-slate-700" />
            </nav>
          )}
        </div>

        {/* DESKTOP PROTOTYPE STUDIO & ARCHITECTURE INSPECTOR */}
        <div className="hidden lg:block flex-1">
          <PrototypeStudioPanel
            activeTab={activeTab}
            subScreen={subScreen}
            theme={theme}
            onChangeTheme={setTheme}
            largeText={largeText}
            onToggleLargeText={() => setLargeText((v) => !v)}
            healthStatus={healthStatus}
            onChangeHealthStatus={setHealthStatus}
            missingBpReading={missingBpReading}
            onToggleMissingBp={() => setMissingBpReading((v) => !v)}
            screenState={screenState}
            onChangeScreenState={setScreenState}
            onJumpTo={(tab, sub) => {
              setReturnTab(null);
              setActiveTab(tab);
              setSubScreen(sub || { type: 'none' });
            }}
            onShowSplash={() => setShowSplash(true)}
            onShowAuthPreview={() => setSubScreen({ type: 'auth_preview' })}
          />
        </div>
      </main>
    </div>
  );
}
