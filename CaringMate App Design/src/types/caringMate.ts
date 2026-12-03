export type PrimaryTab = 'home' | 'health' | 'care' | 'services' | 'profile';

export type HealthConnectStatus =
  | 'connected'
  | 'not_connected'
  | 'permission_required'
  | 'no_data'
  | 'synchronizing'
  | 'sync_failed';

export type ScreenDataState = 'default' | 'loading' | 'empty' | 'error';

export type ThemeMode = 'light' | 'dark';

export type TrendPeriod = 'daily' | 'weekly' | 'monthly';

export type HealthMetricKey = 'steps' | 'heartRate' | 'spo2' | 'bloodPressure' | 'distance';

export type SubScreenRoute =
  | { type: 'none' }
  | { type: 'health_permissions' }
  | { type: 'medication_detail'; medicationId: string }
  | { type: 'medication_form'; mode: 'add' | 'edit'; medicationId?: string }
  | { type: 'medication_history' }
  | { type: 'hydration_settings' }
  | { type: 'emergency_sos' }
  | { type: 'hospitals_list' }
  | { type: 'hospital_detail'; hospitalId: string }
  | { type: 'notifications' }
  | { type: 'activities_catalog'; initialCategory?: ActivityCategory }
  | { type: 'activity_session'; activityId: string }
  | { type: 'activity_history' }
  | { type: 'edit_profile' }
  | { type: 'app_permissions' }
  | { type: 'health_connect_settings' }
  | { type: 'privacy_info' }
  | { type: 'auth_preview' };

export type MedicationFormType = 'Tablet' | 'Capsule' | 'Liquid' | 'Drops' | 'Inhaler';

export interface MedicationItem {
  id: string;
  name: string;
  dosage: string;
  form: MedicationFormType;
  frequency: string;
  times: string[];
  instruction: string;
  purpose: string;
  remainingCount: number;
  nextDoseTime: string;
  takenToday: boolean;
  skippedToday?: boolean;
  notes?: string;
}

export interface MedicationHistoryEntry {
  id: string;
  medicationId: string;
  medicationName: string;
  dosage: string;
  scheduledTime: string;
  loggedAt: string;
  dateLabel: string;
  status: 'taken' | 'skipped' | 'missed';
}

export interface HydrationEntry {
  id: string;
  amountMl: number;
  containerLabel: string;
  timestamp: string;
}

export interface HydrationConfig {
  dailyGoalMl: number;
  remindersEnabled: boolean;
  intervalHours: number;
  windowStart: string;
  windowEnd: string;
}

export type ActivityCategory = 'exercises' | 'yoga' | 'sports';

export interface ActivityDefinition {
  id: string;
  name: string;
  category: ActivityCategory;
  subtitle: string;
  recommendedMinutes: number;
  intensity: 'Low' | 'Moderate' | 'Vigorous';
  tracksStepsOrDistance: boolean;
  iconKey: string;
}

export type SessionStatus = 'idle' | 'running' | 'paused' | 'completed';

export interface ActivityHistoryRecord {
  id: string;
  activityId: string;
  activityName: string;
  category: ActivityCategory;
  durationSeconds: number;
  completedAt: string;
  perceivedEffort: 'Light' | 'Moderate' | 'Focused';
  notes?: string;
  isSamplePreview?: boolean;
}

export interface EmergencyContact {
  id: string;
  name: string;
  relationship: string;
  phone: string;
  isPrimary: boolean;
}

export interface HospitalItem {
  id: string;
  name: string;
  type: 'General Hospital' | '24/7 Emergency Center' | 'Specialty Clinic' | 'Community Medical Center';
  distanceKm: number;
  etaMinutes: number;
  address: string;
  phone: string;
  open24Hours: boolean;
  hasEmergencyRoom: boolean;
  departments: string[];
  coordinatesLabel: string;
}

export interface AppNotification {
  id: string;
  title: string;
  body: string;
  timestamp: string;
  category: 'medication' | 'hydration' | 'health' | 'system';
  read: boolean;
  targetTab?: PrimaryTab;
}

export interface UserProfile {
  fullName: string;
  email: string;
  phone: string;
  authProvider: 'Google' | 'GitHub' | 'Email' | 'Guest';
  dateOfBirth: string;
  bloodGroup: string;
  medicalNote: string;
  units: 'Metric (kg, km, ml)' | 'Imperial (lb, mi, oz)';
}

export interface PermissionToggleState {
  notifications: 'granted' | 'prompt' | 'denied';
  location: 'granted' | 'prompt' | 'denied';
  healthConnect: 'granted' | 'prompt' | 'denied';
  activityRecognition: 'granted' | 'prompt' | 'denied';
}
