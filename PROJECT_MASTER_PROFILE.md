# CaringMate Project Master Profile

> **Scope and evidence.** This profile describes the repository snapshot inspected on 2026-11-28. It distinguishes Flutter implementation from the separate Figma Make web prototype. Code presence is not proof of production readiness or device testing. No application source was changed to produce this document.
>
> **Privacy note.** Firebase configuration files exist, but their values are intentionally not reproduced here. Do not copy secrets, API keys, tokens, or signing values into documentation or source control.

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Product Purpose and Target Users](#2-product-purpose-and-target-users)
3. [Technology Stack](#3-technology-stack)
4. [Complete Directory Structure](#4-complete-directory-structure)
5. [Complete File-by-File Inventory](#5-complete-file-by-file-inventory)
6. [Application Architecture](#6-application-architecture)
7. [Navigation and Screen Hierarchy](#7-navigation-and-screen-hierarchy)
8. [Complete UI Documentation](#8-complete-ui-documentation)
9. [Feature-by-Feature Documentation](#9-feature-by-feature-documentation)
10. [Design System and Theme](#10-design-system-and-theme)
11. [Data Models and Storage](#11-data-models-and-storage)
12. [Firebase and External Integrations](#12-firebase-and-external-integrations)
13. [Android Native Implementation](#13-android-native-implementation)
14. [Permissions, Privacy and Security](#14-permissions-privacy-and-security)
15. [Developer Setup and Commands](#15-developer-setup-and-commands)
16. [Implementation Status Audit](#16-implementation-status-audit)
17. [Known Issues and Incomplete Work](#17-known-issues-and-incomplete-work)
18. [Remaining Development Roadmap](#18-remaining-development-roadmap)
19. [Testing and Release Readiness](#19-testing-and-release-readiness)
20. [Final Technical Handover](#20-final-technical-handover)

---

## 1. Project Overview

CaringMate is a Flutter application for personal health records and everyday-care organization. The repository has an Android-first implementation with Firebase Authentication, Android Health Connect read access, local medication and hydration records, local scheduled reminders, nearby hospital search, SOS utilities, and timed activity logs.

There are **two separate user-interface implementations**:

1. **Flutter app** in `lib/`: the connected application with native integrations and local persistence.
2. **Figma Make/Code Layers prototype** in `CaringMate App Design/`: a React/Vite interactive design preview using seeded mock data and prototype controls. It is not the Flutter runtime and its features must not be assumed to exist in Flutter.

The Flutter package and Android application identifiers retain the legacy name `carelder` / `com.example.carelder`; UI branding uses CaringMate. Firebase options in `lib/firebase_options.dart` support Android only. The repository also contains generated or scaffold platform folders for iOS, macOS, Linux, Windows, and Web, but this audit does not establish those targets as working.

The root `README.md` remains the default Flutter scaffold text. `CARINGMATE_PROJECT_AUDIT.md` also exists, but its full contents were not used as evidence for this profile.

## 2. Product Purpose and Target Users

The implemented product is aimed at people who want one place to review permitted health measurements and organize personal wellness or care routines. The UI also presents support utilities for finding nearby hospitals, opening the emergency dialler, and sharing a location.

The code does **not** make a medical diagnosis, prescribe medication or hydration, automatically contact emergency services, measure exercise intensity, or provide guaranteed emergency response. Multiple screens explicitly disclaim those uses. No formal target-user research, clinical validation, accessibility certification, or product requirements document was inspected; intended audiences beyond general personal-care users are therefore unverified.

## 3. Technology Stack

| Area | Observed technology / version declaration |
|---|---|
| Mobile UI | Flutter and Dart; `pubspec.yaml` declares Dart SDK `^3.13.5`. Installed toolchain version was not independently queried. |
| App state | One `ChangeNotifier` (`AppController`) exposed via `InheritedNotifier` (`AppScope`); screen-local `StatefulWidget` state as needed. |
| Local preferences | `shared_preferences`, JSON encoded values for care, health-goal, notification, and activity data. |
| Authentication | Firebase Auth and Google Sign-In plugin; email/password, anonymous, Google, GitHub, and phone-verification flows are implemented in code. |
| Firebase packages | `firebase_core`, `cloud_firestore`, `firebase_messaging`, `firebase_crashlytics`, `firebase_analytics`, `firebase_app_check`, `firebase_performance`, `firebase_remote_config`, `firebase_auth`, `firebase_storage`. |
| Health | AndroidX Health Connect client `1.1.0`, Kotlin MethodChannel bridge; Flutter does not declare a separate health-connect pub package. |
| Notifications | `flutter_local_notifications ^19.0.0`, `flutter_timezone ^5.1.1`, `timezone ^0.10.1`, Firebase Messaging. |
| Location / maps | `geolocator ^14.1.2`, `flutter_map ^8.3.2`, `latlong2 ^0.10.1`, `http ^1.6.0`, `url_launcher ^6.3.3`, Geoapify Places and tile services; OpenStreetMap attribution is shown. |
| Other plugins | `image_picker ^1.2.1`, `share_plus ^13.3.1`, `cupertino_icons ^1.0.8`. |
| Android | AGP `9.1.0`, Kotlin Gradle plugin `2.4.0`, Gradle wrapper `9.3.1`, Java/JVM target 17, Android Health Connect client `1.1.0`; min SDK 26, target SDK delegated to Flutter's configured value. |
| Tests / lint | `flutter_test`, `flutter_lints ^6.0.0`, analyzer config in `analysis_options.yaml`. |
| Separate prototype | React 19, TypeScript `^5.7.0`, Vite `^8.1.7`, Tailwind CSS 4, lucide-react; package scripts in `CaringMate App Design/package.json`. |

`pubspec.lock` and `CaringMate App Design/pnpm-lock.yaml` are present and pin resolved packages. The web prototype has a different dependency graph and lifecycle from Flutter.

## 4. Complete Directory Structure

This is the meaningful, source-oriented structure (generated build output, IDE caches, and dependency caches are intentionally excluded):

```text
.
├── lib/
│   ├── app.dart
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── config/                 # API configuration
│   ├── core/                   # app state, theme, shell navigation
│   ├── models/                 # auth, health, care and activity data
│   ├── screens/                # 24 Flutter screens/pages
│   ├── services/               # Firebase, Health Connect, location, reminders
│   └── widgets/                # shared UI, brand, hydration components
├── android/
│   ├── app/src/main/
│   │   ├── AndroidManifest.xml
│   │   ├── kotlin/com/example/carelder/MainActivity.kt
│   │   └── res/                # launcher icons and launch/theme resources
│   ├── app/build.gradle.kts
│   ├── build.gradle.kts
│   ├── settings.gradle.kts
│   └── gradle/wrapper/
├── test/                       # four Flutter test files
├── CaringMate App Design/      # independent Figma Make React/Vite prototype
│   ├── .figma/                 # Figma Make config and scripts (not .fig design)
│   ├── public/
│   └── src/
│       ├── components/{brand,screens,studio,ui}/
│       ├── data/
│       └── types/
├── ios/, macos/, linux/, windows/, web/  # Flutter platform scaffolds/generated files
├── firebase.json
├── firestore.rules
├── firestore.indexes.json
├── storage.rules
├── pubspec.yaml / pubspec.lock
├── analysis_options.yaml
├── README.md
└── PROJECT_MASTER_PROFILE.md   # this document
```

No root `assets/` directory was found. Flutter's `pubspec.yaml` does not declare bundled image or font assets. Android launcher raster icons and Flutter-generated/plugin assets exist in platform/build directories. A `CaringMate App Design.zip` archive is present but was not unpacked or audited.

## 5. Complete File-by-File Inventory

The following inventory covers the discovered first-party Flutter source, Android application integration/configuration, tests, key root configuration, and the separate prototype's source entry points. Build outputs, plugin-generated registrants, IDE caches, and platform template files are identified as generated/scaffold rather than enumerated individually.

### 5.1 Flutter entry points, core and configuration

| Relative path | Purpose, main types and behavior | Main relationships / status |
|---|---|---|
| `lib/main.dart` | `main()`: initializes Flutter bindings, creates `AppController`, loads local preferences, initializes Firebase/reminders, runs the app. | Entry to `AppScope`, `CarelderApp`, `FirebaseBootstrap`; active. |
| `lib/app.dart` | `CarelderApp`: MaterialApp, light/dark theme selection, global text scaling, `AuthGate` home. | Uses `AppController`, `AppTheme`; active. |
| `lib/core/app_state.dart` | `AppController`/`AppScope`: central preference-backed state for theme, accessibility text, hydration, medications, notifications, personal details, health permission/readings, goals, milestones, stress; persists/clears records and notifies listeners. | Used by most screens/services; active, broad responsibilities are a maintenance concern. |
| `lib/core/app_navigation.dart` | `AppShellNavigation` inherited API for selecting a primary tab and pushing a page onto a tab's nested Navigator. | Used by dashboard quick actions; active. |
| `lib/core/app_theme.dart` | `AppTheme.light()` / `dark()` and brand color constants; Material 3 themes. | Used by `app.dart`; active. |
| `lib/config/geoapify_config.dart` | Reads `GEOAPIFY_API_KEY` from `String.fromEnvironment`; builds map tile template and exposes configured status. | Used by Geoapify service and hospital maps; active. |
| `lib/firebase_options.dart` | FlutterFire-generated `DefaultFirebaseOptions`; only Android branch is configured, others throw `UnsupportedError`. | Used by bootstrap. Values intentionally omitted from this profile. |

### 5.2 Screens and pages

| Relative path | Main classes / screen behavior | Dependencies and status |
|---|---|---|
| `lib/screens/auth_gate.dart` | `AuthGate`, Firebase-not-available and auth-stream error pages; streams user state, retries Firebase initialization, directs to sign-in or shell. | Auth service/bootstrap/brand; active. |
| `lib/screens/sign_in_page.dart` | `SignInPage`: Google, GitHub, email sign-in/account creation, anonymous guest; inline status/errors. | `AuthService`; active. |
| `lib/screens/account_upgrade_page.dart` | `AccountUpgradePage`: link Google/GitHub/email/phone verification to an existing account. | `AuthService`; no route/reference was found in the inspected app flow; currently likely unused/unconnected. |
| `lib/screens/app_shell.dart` | `AppShell`: five persistent tab Navigators in an `IndexedStack`; custom bottom bar. | Primary pages and `AppShellNavigation`; active. |
| `lib/screens/dashboard_page.dart` | `DashboardPage`: welcome, health metric cards, sync, quick actions, hydration/medication/activity summary, notification access. | App state, navigation, activity history and service pages; active. |
| `lib/screens/health_page.dart` | `HealthPage`: Health Connect status/sync, metrics, weekly custom charts, stress check-in, daily goals and milestones. | Health models/state/settings; active; actual record availability depends on Android device and grants. |
| `lib/screens/care_page.dart` | `CarePage`: Overview/Medications/Hydration segmented content, medication doses/history entry points, water logging and weekly summary. | App state, care models, hydration widgets; active. |
| `lib/screens/services_page.dart` | `ServicesPage`: SOS, hospital search, notifications, exercise/yoga/sports session catalog and Health Connect shortcut. | Related pages and activity history; active. |
| `lib/screens/profile_page.dart` | `ProfilePage`: Firebase account info, edit profile, sign-out, permission/privacy/settings links, dark theme and larger text. | Auth and app state; active. |
| `lib/screens/hydration_page.dart` | `HydrationPage`: total, target, one-tap amounts, entry deletion, seven-day chart, reset confirmation. | `AppController`, hydration summary/settings; active. |
| `lib/screens/hydration_settings_page.dart` | `HydrationSettingsPage`: personal target validation and reminder settings. | `AppController`, `HydrationReminderSettings`; active. |
| `lib/screens/medication_page.dart` | `MedicationPage`, `MedicationFormPage`, `openMedicationForm`: add/edit, schedule notes, reminder time, taken/skip/undo, delete/history. | `AppController`, notification service/scheduler; active. |
| `lib/screens/medication_detail_page.dart` | `MedicationDetailPage`: one medication's entered details, reminder and status; returns edit intent. | `MedicationEntry`; active. |
| `lib/screens/medication_history_page.dart` | `MedicationHistoryPage`: locally recorded taken/skipped/undo history. | `AppController`; active. |
| `lib/screens/notifications_page.dart` | `NotificationsPage`: asks/reads FCM permission, lists persisted foreground messages, filters unread and marks/clears. | Firebase Messaging adapter and app state; active, background delivery flow is incomplete. |
| `lib/screens/activities_page.dart` | `ActivitiesPage`, `ActivitySessionPage`: catalogue/search/filter by category, stopwatch, finish feedback, local session history. | `activity_session.dart`, history service, brand/widgets; active, timer-only. |
| `lib/screens/hospital_search_page.dart` | `HospitalSearchPage`: permission/location lookup, radius chips, map and nearby result cards. | Geoapify, Geolocator, Flutter Map; active with API key required. |
| `lib/screens/hospital_detail_page.dart` | `HospitalDetailPage`: selected place map/address/distance/coordinates and external Google Maps directions. | `HospitalPlace`, map/url launcher; active; listing details can be absent. |
| `lib/screens/sos_page.dart` | `SosPage`: explicit dialler confirmation for 112, current location retrieval, coordinates and share sheet. | Geolocator, `url_launcher`, `share_plus`; active; no automatic dispatch. |
| `lib/screens/health_connect_settings_page.dart` | `HealthConnectSettingsPage`: availability, permission request/refresh, record-type statuses; labels blood oxygen unsupported. | App state and native bridge; active. |
| `lib/screens/app_permissions_page.dart` | `AppPermissionsPage`: reads/request notification and location permissions and links Health Connect settings. | Geolocator, FCM permission adapter; active. |
| `lib/screens/edit_profile_page.dart` | `EditProfilePage`: auth display name/photo plus local DOB, blood group and note. | Photo picker/storage service, AuthService, app state; active. |
| `lib/screens/privacy_page.dart` | `PrivacyPage`: explanatory data-use summary. | Shared UI; active, review against actual photo upload and FCM behavior. |
| `lib/screens/settings_page.dart` | `SettingsPage`: theme, volume units, reminder sound, diagnostics controls and privacy notes. | `AppController`, Firebase bootstrap, reminder scheduler; active. |

### 5.3 Models, services and reusable widgets

| Relative path | Purpose / types | Connections and status |
|---|---|---|
| `lib/models/app_models.dart` | `MedicationEntry`, `HydrationLogEntry`, `MedicationLogEntry`, `AppNotification`; JSON serialization. | App state and care/notification views; active. |
| `lib/models/auth_user.dart` | `AuthUser`, immutable auth identity projection. | Auth interface/implementation and profile UI; active. |
| `lib/models/health_data.dart` | `DailyHealthData`, `HealthData`; native map conversion, weekly/current readings and permission flags. | Kotlin channel payload and health UI; active. |
| `lib/models/health_goal.dart` | `HealthMetric`, metric conversions/aggregates, `GoalDirection`, `HealthGoal`, `HealthMilestone`. | Health page and app state; active. |
| `lib/models/activity_session.dart` | Activity catalog models, `ActivityCategory`, `ActivitySessionRecord`, predefined exercise/yoga/sports catalogue. | Activity screen and history service; active; definitions are curated static data. |
| `lib/models/hospital_place.dart` | `HospitalPlace`, distance label. | Geoapify service and hospital UI; active. |
| `lib/services/auth_service.dart` | `AuthService` interface for supported sign-in, linking, profile and sign-out operations. | Mockable contract for UI/tests; active. |
| `lib/services/firebase_auth_service.dart` | `FirebaseAuthService`, maps Firebase users, provider linking/sign-in and user-friendly `authErrorMessage`. | Firebase Auth and auth screens; active. |
| `lib/services/firebase_bootstrap.dart` | Firebase initialization, diagnostics collection, App Check, Crashlytics, Remote Config, FCM foreground listener, local reminder setup, analytics event. | Called during startup/settings; active but cloud feature flows are not all wired. |
| `lib/services/firebase_messaging_service.dart` | `NotificationPermissionService`, FCM permission status/request adapter. | Notification and permission screens; active. |
| `lib/services/health_connect_service.dart` | `HealthConnectService`, channel calls for availability, grants and data reads. | Kotlin `MainActivity`; active on Android only. |
| `lib/services/local_notification_service.dart` | Timezone setup, plugin initialization, channels, permission request, daily schedule/cancel operations. | `ReminderScheduler`; active. |
| `lib/services/reminder_scheduler.dart` | Stable medication reminder IDs and recurring hydration notification scheduling/synchronization. | Startup, medication and hydration settings; active. |
| `lib/services/geoapify_places_service.dart` | `GeoapifyPlacesService`, HTTP Places query, response parsing, distance sorting/errors. | Hospital search UI; active with key/network. |
| `lib/services/profile_photo_service.dart` | `ProfilePhotoService`: image selection/size limit and upload to per-user Firebase Storage path; returns download URL. | Edit profile and Firebase Storage; active. |
| `lib/services/activity_history_service.dart` | `ActivityHistoryService`: JSON session history in SharedPreferences and revision notifier. | Activity pages/dashboard/services; active. |
| `lib/widgets/app_widgets.dart` | `PageHeader`, `SectionHeading`, `SurfaceCard`, `StatusPill`, `EmptyState`, metric/integration tiles, info dialog. | Reused throughout screens; active. `DemoDataNotice`/`IntegrationTile` appear helper-level and may not be used by primary app screens. |
| `lib/widgets/caring_mate_brand.dart` | `CaringMateLogoMark`, `CaringMateWordmark`, custom canvas logo and category illustrations. | Auth, dashboard, activity screen; active. |
| `lib/widgets/hydration_reminder_settings.dart` | `HydrationReminderSettings`: notification permission, interval and start/end configuration/scheduling. | Hydration settings page; active. |
| `lib/widgets/hydration_week_summary.dart` | `HydrationWeekSummary` and per-day bars for seven-day manually logged totals. | Care/hydration pages; active. |

### 5.4 Android, root configuration, tests and prototype inventory

| Relative path | Purpose and observed state |
|---|---|
| `android/app/src/main/kotlin/com/example/carelder/MainActivity.kt` | Kotlin `FlutterActivity`; implements `caringmate/health_connect` channel and Health Connect permission/read logic. |
| `android/app/src/main/AndroidManifest.xml` | Declares internet, location, notification, boot, activity-recognition and Health Connect read permissions; notification receivers and provider package query. |
| `android/app/build.gradle.kts` | Android app config, Firebase plugins, min SDK 26, Java 17, Health Connect dependency and Firebase Performance. Release currently uses debug signing (not release-ready). |
| `android/build.gradle.kts`, `android/settings.gradle.kts`, `android/gradle/wrapper/gradle-wrapper.properties` | Android Gradle plugin repositories/build location, Flutter plugin loader and Gradle wrapper 9.3.1. |
| `android/app/src/main/res/values/styles.xml`, `values-night/styles.xml`, `drawable/launch_background.xml`, `drawable-v21/launch_background.xml` | Android launch and window theme resources. |
| `android/app/src/main/res/mipmap-*/ic_launcher.png` | Android launcher icon sizes. |
| `android/app/google-services.json` | Android Firebase build configuration exists. Values are intentionally not included; file contents were not reviewed. |
| `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` | Generated plugin registration; not hand-maintained app feature code. |
| `lib/firebase_options.dart` | Android Firebase options generated by FlutterFire; other platform options are unconfigured. |
| `firebase.json`, `firestore.rules`, `firestore.indexes.json`, `storage.rules` | Firebase CLI/rules config. Firestore rules define collections but app Dart source has no Firestore client use; Storage is used for profile photos. |
| `pubspec.yaml`, `pubspec.lock` | Flutter package identity, SDK, dependencies and resolved versions. No declared bundled assets/fonts. |
| `analysis_options.yaml` | `flutter_lints` include; excludes platform/build directories. |
| `.gitignore` | Ignores `.secrets/`, generated caches/build, `.hprof`, etc.; does not establish what is in ignored directories. |
| `README.md` | Default starter text, not an accurate CaringMate setup guide. |
| `test/auth_flow_test.dart` | Widget tests with fake auth/notification services: auth gate/providers, sign-out, notification permission and profile edit behavior. |
| `test/health_features_test.dart` | Health data conversion, local goals/stress/milestones persistence and sign-out clearing, using mocked Health Connect channel. |
| `test/personal_settings_test.dart` | Local personal data/preferences persistence, validation, sign-out clearing and unit selection. |
| `test/widget_test.dart` | Unrelated default Flutter counter smoke test; does not instantiate CaringMate. |
| `CaringMate App Design/package.json`, `pnpm-lock.yaml`, `vite.config.ts`, `tsconfig.json`, `index.html`, `.mise.toml` | Independent React/Vite/Tailwind project and toolchain. |
| `CaringMate App Design/src/main.tsx`, `src/App.tsx`, `src/index.css` | React mount, five-tab prototype/navigation/state and Tailwind/global font setup. |
| `CaringMate App Design/src/types/caringMate.ts`, `src/data/mockPrototypeData.ts` | Prototype route/domain type contracts and seeded sample users, meds, hydration, hospitals, notifications and trends. |
| `CaringMate App Design/src/components/screens/*.tsx` | Prototype screens for Home, Health, Care, Services, Profile, splash/sign-in preview. These are not Flutter screens. |
| `CaringMate App Design/src/components/ui/DesignSystemPrimitives.tsx` | Prototype cards, sample-data badge, status, loading/empty/error/permission components. |
| `CaringMate App Design/src/components/brand/CaringMateLogo.tsx` | Prototype brand graphics. |
| `CaringMate App Design/src/components/studio/PrototypeStudioPanel.tsx` | Prototype state/design preview panel. |
| `CaringMate App Design/.figma/README.md`, `.figma/make/*` | Figma Make deployment/site/tool metadata and scripts. No `.fig` design file was found under this directory. |
| `CARINGMATE_PROJECT_AUDIT.md` | Existing root audit file, not read in full during this pass; treat as a separate document, not independently verified evidence. |

## 6. Application Architecture

### Startup and service composition

`main()` loads SharedPreferences before first render, then calls `FirebaseBootstrap.initialize(controller)`. Bootstrap attempts Firebase Core, initializes local notifications/reminders, and if Firebase Core succeeded configures App Check, Crashlytics, Remote Config and foreground Messaging. `CarelderApp` chooses the theme and starts at `AuthGate`. If Firebase is unavailable, the gate shows a retry/setup page rather than allowing sign-in.

### State and data flow

`AppController` is a singleton-like app-level object (one instance created in `main`, not a static singleton) shared using `AppScope extends InheritedNotifier<AppController>`. Screens read and mutate it directly. It persists most personal feature data to SharedPreferences and calls `notifyListeners`; no external state-management package or repository abstraction is used.

```mermaid
flowchart TD
  M[main.dart] --> P[AppController.loadPreferences]
  M --> B[FirebaseBootstrap.initialize]
  B --> L[LocalNotificationService / ReminderScheduler]
  B --> F[Firebase Auth, App Check, diagnostics, Remote Config, FCM]
  M --> A[CarelderApp]
  A --> G[AuthGate]
  G -->|signed out| SI[SignInPage]
  G -->|signed in| SH[AppShell]
  SH --> T[Home / Health / Care / Services / Profile]
  T <--> C[AppScope / AppController]
  C <--> SP[(SharedPreferences JSON)]
  T --> HC[HealthConnectService]
  HC --> MC[MethodChannel: caringmate/health_connect]
  MC --> K[MainActivity.kt]
  K --> H[Android Health Connect]
  T --> GEO[GeoapifyPlacesService]
  GEO --> API[Geoapify Places + tile API]
  T --> AUTH[FirebaseAuthService / ProfilePhotoService]
  AUTH --> CLOUD[Firebase Auth / Storage]
```

The app's declared `cloud_firestore` dependency and Firestore security rules do not correspond to a Firestore access path in the inspected Dart code. Current health, care, activity and notification models are not saved to Firestore.

### Navigation

`AppShell` hosts each primary tab in its own `Navigator` within an `IndexedStack`, preserving per-tab route stacks and widget state. `AppShellNavigation` provides a cross-tab push helper for selected quick actions. Other page transitions use local `Navigator.push(MaterialPageRoute(...))`; there is no centralized named-route/router package.

### Notifications / background work

`ReminderScheduler` schedules repeating daily local notifications through `flutter_local_notifications`. `LocalNotificationService` sets timezone and Android channels. There is no custom background task/worker implementation in inspected first-party source. FCM only listens to `FirebaseMessaging.onMessage` while the process is in foreground, adds messages to the local list and obtains a token without uploading it. No top-level background message handler, token-registration backend, message-action routing, or app-specific background notification handling was found.

## 7. Navigation and Screen Hierarchy

```text
AuthGate
├── Firebase unavailable / retry
├── Auth stream error / retry
├── SignInPage
│   └── Guest, email sign-in/create, Google, GitHub
└── AppShell (persistent five-tab bottom navigation)
    ├── Home: DashboardPage
    │   ├── NotificationsPage
    │   ├── HospitalSearchPage → HospitalDetailPage
    │   ├── MedicationPage → MedicationFormPage / MedicationDetailPage / MedicationHistoryPage
    │   ├── ActivitiesPage → ActivitySessionPage / history
    │   └── SosPage
    ├── Health: HealthPage
    │   └── HealthConnectSettingsPage
    ├── Care: CarePage (Overview / Medications / Hydration)
    │   ├── MedicationPage → form/detail/history
    │   ├── HydrationPage → HydrationSettingsPage
    │   └── HydrationSettingsPage
    ├── Services: ServicesPage
    │   ├── SosPage
    │   ├── HospitalSearchPage → HospitalDetailPage
    │   ├── NotificationsPage
    │   ├── ActivitiesPage (Exercise / Yoga / Sports / History)
    │   │   └── ActivitySessionPage → feedback dialog
    │   └── HealthConnectSettingsPage
    └── Profile: ProfilePage
        ├── EditProfilePage
        ├── HealthConnectSettingsPage
        ├── AppPermissionsPage
        ├── PrivacyPage
        ├── NotificationsPage
        └── SettingsPage

AccountUpgradePage exists but no navigation connection was found.
```

## 8. Complete UI Documentation

### Shared composition and visual behavior

Most primary pages are scrollable `ListView` or `CustomScrollView` layouts using `PageHeader`, `SectionHeading`, `SurfaceCard`, `HealthMetricCard`, `StatusPill`, and `EmptyState`. Colors are mostly theme-derived, with many health/activity category and warning accents hard-coded. Cards are generally outlined, flat, and rounded. Most feature states show in-line error text, snackbars, progress indicators, or explanatory empty states. There is no centralized localization; labels are English literals.

### Primary navigation screens

| Tab / screen | Layout, content, interactions, data and states |
|---|---|
| **Home — `DashboardPage`** | Scroll view: compact CaringMate wordmark and notification icon/badge; welcome gradient card with time-of-day greeting/name and logo; four metric cards (heart rate, blood oxygen placeholder, blood pressure placeholder, steps); status subtitle and sync action; four quick actions (+250 ml, hospitals, add medication, activity); emergency SOS/location outlined entry; wellness summary with hydration progress, pending medication count and most recent timed activity. Health values come from `AppController.healthData` (Health Connect); hydration/medications from local state; activity summary from `ActivityHistoryService`; unread count from local notification model. Missing metrics render `--`/em dash. Health load shows linear progress and error; no special offline screen beyond empty values. Quick actions push to tab-specific nested routes or log water; notification icon pushes notifications. Responsive metric grid is 2 columns below 800 px and 4 above; quick action grid remains four columns. |
| **Health — `HealthPage`** | Scrollable page header, permission shortcut, Health Connect connection/status card, eight metric cards (steps, heart rate, distance, active calories, sleep, mindfulness, blood pressure), optional heart-rate timestamp, sync button/last sync/loading/error/no-data states, seven-day individual line charts, private daily stress check-in, daily goal and weekly milestone management, non-medical disclaimer. Charts are custom `CustomPainter` line charts. Pull-to-refresh refreshes readings. Dialogs create goals/milestones. Denied/unsupported values remain blank; Health Connect unavailable/update-required and permission states are surfaced. |
| **Care — `CarePage`** | `Everyday Care` header with Add Med; segmented Overview/Medications/Hydration. Overview and Medications show pending/saved medication cards with schedule details, history, mark taken/skip/undo; empty medication action creates an entry. Overview and Hydration show current logged water vs user-selected tracking target, progress, preset amounts (150/250/500 ml), custom volume field, recent three entries with removal, full tracker/settings routes and seven-day chart. Entries and totals are local; data source is `AppController`. Numeric validation and Snackbar errors exist for custom amounts. |
| **Services — `ServicesPage`** | Header, red-tinted Emergency SOS card, two discovery tiles (hospitals and notifications), activity section and session-history action, Exercise/Yoga/Sports category cards, recent activity card with loading/error/empty states, Health Connect status shortcut. Routes push standalone secondary pages. |
| **Profile — `ProfilePage`** | Account card with photo/fallback, display name, guest/registered badge, email, phone, provider and account type; edit profile and sign-out confirmation. Links for Health Connect, app permissions, privacy, notifications, app settings. Dark-theme and larger-text switches are directly exposed. Account identity comes from Firebase auth; settings and health notes are local. Sign-out shows progress/errors and clears controller session data. |

### Secondary screens, dialogs and bottom sheets

| Screen / interaction | User-visible behavior and states |
|---|---|
| **Sign-in** | Centered constrained form with logo, Google/GitHub, email/password fields, visibility control, create-account toggle, guest option and inline error/success messages. Provider operations serialize with busy state. |
| **Firebase unavailable / auth error** | Explicit unavailable message with retry; auth stream errors offer retry and state account remains protected. |
| **Activities / session** | Four tabs (Exercise, Yoga, Sports, History); searchable curated static catalogue, recommendations and timer-only disclosure. Session view has category illustration, elapsed stopwatch, pause/resume, suggested duration progress, finish feedback dialog (Light/Moderate/Focused, optional notes), local history; errors/loading and empty/filter states. Does not measure steps, GPS, distance, or calories. |
| **Hospital search** | Map (300 px), optional hospital-name query, radius chips 2/5/10/20 km, location/search buttons, markers and results sorted by distance. Requests location only on search. Missing API key, location services disabled, denied/permanently denied permission, API errors, loading and no results are surfaced. |
| **Hospital details** | Place map, name/address/distance/coordinates, directions external URL and clear disclosure that phone, hours and service details are not supplied by search. Map fallback when key absent. |
| **Emergency SOS** | Information for Indian emergency number 112; confirmation before opening `tel:112`; location retrieval with service/permission/time-limit errors, displayed accuracy/coordinates, share sheet with map link, app settings link. It does not place a call or send a message automatically. |
| **Medication manager/form/detail/history** | Add/edit form captures reminder name, dosage, form, frequency, schedule text/times, instructions, purpose, supply, notes, optional one-time-selected daily reminder time; validation and safety copy. Detail renders entered data and status. History shows local taken/skipped/undo actions; no generated clinical history. Delete confirms and cancels that medication notification. |
| **Hydration tracker/settings** | Goal setting validates 250–10,000 ml-equivalent, user units, reminder enabled/interval/start/end and reset confirmation. Reminder permission must be granted before scheduling; time range and validation errors surfaced. Target is explicitly described as personal setting, not a medical recommendation. |
| **Health Connect settings** | Availability/retry, supported record types and permission status, permission request. SpO2 explicitly marked unavailable; mindfulness status depends on native feature check. Current connection/status is not an account-cloud connection. |
| **App permissions** | Reads notification and location status, offers notification request and location review/settings, links health access. Activity recognition is explicitly not used for step counting despite manifest declaration. |
| **Notifications** | Permission status/request, all/unread segmented list, mark read on tap, mark-all-read/clear-all menu, empty/unread states. Content persists locally; in-app messages are populated by foreground FCM listener. |
| **Edit profile** | Name and profile photo (gallery, jpg/png and max 5 MB check), read-only phone/email/provider, local date of birth, blood group and note. Date picker range 1900–today; save may succeed for local details before an account/photo update fails, with partial-success message. |
| **Privacy** | Describes current data behavior and permission choices; informational only and explicitly not a formal privacy notice. |
| **Settings** | System/light/dark radio options, metric/US volume units, reminder sound toggle, diagnostics switch updates analytics/crash/performance collection with rollback attempt, privacy guidance and About dialog. |
| **Account upgrade** | Separate linking UI exists for Google/GitHub, email, and SMS verification, but no visible route from active profile/sign-in flow was found. |

Light and dark themes are globally defined; a text-size scaler of 1.12 is applied when enabled. Some secondary screens contain fixed light-surface/black text colors, so complete dark-mode consistency is not established by code inspection.

## 9. Feature-by-Feature Documentation

| Feature | UI and implementation/data flow | Current state |
|---|---|---|
| Authentication/accounts | `AuthGate` listens to `FirebaseAuthService.authStateChanges`; `SignInPage` supports anonymous, email/password, Google and GitHub; provider linking is attempted for anonymous users. `AccountUpgradePage` adds phone OTP and explicit linking UI but is not connected in the inspected routes. | Implemented; provider setup/platform/device behavior unverified. |
| Firebase services | Bootstrap initializes Core; App Check uses Android debug provider in debug and Play Integrity otherwise; Crashlytics fatal Flutter error handler; Analytics, Performance and Crashlytics collection toggled; Remote Config fetch-and-activate; Messaging foreground listener/token request. `ProfilePhotoService` uploads photo to Storage and stores returned URL in Auth profile. | Core/Auth/Storage paths present; integrations not end-to-end/device verified. No app Firestore client data flow found. |
| Health Connect and measurements | Kotlin `MainActivity` requests read permissions and aggregates daily steps, heart rate, distance, active calories, sleep, mindfulness and blood pressure; latest current-day heart-rate sample separately selected. Dart `AppController` checks availability and grants and maps weekly data. Health page and settings render statuses/metrics. | Android implementation present; requires Health Connect provider, permissions and device data; not device-tested. No SpO2 read implementation. |
| Phone step counter | No sensor/pedometer implementation identified. Steps only come from Health Connect; permissions screen says activity recognition is not currently used. Manifest nevertheless declares `ACTIVITY_RECOGNITION`. | Not implemented / manifest permission appears unnecessary unless another dependency requires it. |
| Medication management | `MedicationEntry` and action history in local JSON preferences; care and manager screens create/update/delete/take/skip. Local daily notification scheduled by selected reminder time. | Implemented locally; notifications/device behavior not tested. No medication clinical guidance or dose calculation. |
| Hydration tracking | Local intake logs and totals, user-selected target, 30-day daily-total map (UI charts last seven days), units conversion, preset/custom entry, delete/reset. | Implemented locally; not a medical intake recommendation. |
| Hydration reminders | User-selected interval and daily window; scheduler creates daily repeats using local notification plugin and timezone support. | Implemented in code; OEM battery policy/reboot/permission behavior needs device checks. |
| Emergency SOS/location | Geolocator permission/current position; explicitly confirmed `tel:112` URI; share sheet creates coordinate and Google Maps URL. | UI and integration code present, manual user action only; location and intents need physical-device testing. |
| Hospital search | Geoapify Places HTTP API filtered by coordinate circle and category; current GPS location; map tiles from Geoapify/OSM; results distance-sorted; directions opened externally. Key supplied at compile time via `GEOAPIFY_API_KEY`. | Implemented but requires configured key, network, location permission, and testing. Result completeness is not guaranteed. |
| Notifications | Foreground FCM notification payloads saved into local list; permission UI; local medication/hydration schedules. | Split implementation; foreground FCM and local schedule code present. Background FCM/token registration/actions are not complete. |
| Exercise, Yoga, Sports | Static predefined catalog, stopwatch, elapsed duration and user-entered effort/notes stored as JSON in SharedPreferences. | Implemented as timer/log only; no exercise coaching, sensor tracking, GPS or calorie estimation. |
| Profile management | Auth profile name/photo, Firebase Storage upload, local DOB/blood group/medical note. | Implemented, partial failure possible (local health details may save before Auth/photo operation). Test photo upload and storage rules. |
| Privacy/settings | Local theme, text scale, unit and reminder settings; Firebase diagnostics collection toggle; privacy/settings screens. | Implemented; privacy copy, local persistence protection and cloud behavior need release review. |
| Goals/stress/milestones | Local stress rating 1–5, daily goals, weekly milestones; comparisons and generated milestone entries in `AppController`. | Implemented locally; code is not a medical interpretation. |

## 10. Design System and Theme

### Implemented Flutter design tokens

| Token | Value / usage |
|---|---|
| `brandBlue` (used as teal) | `#0F766E` |
| `brandNavy` | `#163B3A` |
| `pageBackground` | `#F7FAF9` |
| `successGreen` | `#16865B` |
| `warningAmber` | `#9A6A12` |
| Light scaffold/app bar | `#F7FAF9` / white |
| Dark scaffold/app bar/card | `#020617` / `#0F172A` / `#0F172A` |
| Input light fill/border | `#F5F8FC` / `#E5EBF2` |
| Card border light/dark | `#E3ECE9` theme card; shared `SurfaceCard` uses `#E8EEF5` / `#1E293B` |
| Font family | `Plus Jakarta Sans` configured in theme; no font files declared/bundled in Flutter. |
| Inputs/buttons | 14 px radius, 16 px horizontal padding; primary button 50 px high, 14 px radius. |
| Theme cards | 18 px theme card radius; shared `SurfaceCard` uses 20 px radius; zero elevation and 1 px outline. |
| App layout spacing | Common page gutters 16–20 px; shared cards 16 px padding; section headings 12 px bottom spacing. These are recurring values, not a formally centralized spacing scale. |
| Navigation | Five custom destinations, selected primary tint plus light indicator capsule, 11 px labels, safe-area bottom treatment. |
| Icons | Flutter Material Icons/Cupertino dependency; custom CaringMate mark and activity illustrations drawn with `CustomPainter`. |

Light and dark `ThemeData` use Material 3, seed `#0F766E`; app supports system/light/dark. The theme sets input, card, app-bar, button and navigation-bar styles. The actual shell bottom navigation is custom rather than Flutter `NavigationBar`. Some widgets/pages hard-code colors and fail to derive all foreground/background values from the theme, so dark-mode contrast needs visual testing.

### Separate Figma Make prototype

The prototype uses Tailwind slate/teal/emerald/amber/rose/indigo palettes, 2xl rounded cards, Plus Jakarta Sans and JetBrains Mono (imported from Google Fonts in CSS), a simulated mobile frame and design-panel state controls. `mockPrototypeData.ts` provides seeded profiles, health trends, emergency contacts, hospitals, medication and hydration. It includes sample badges and simulated loading/empty/error/permission states. It is a design reference/prototype, **not** live app data, native screen source, or proof of product behavior.

## 11. Data Models and Storage

| Data | Model / storage | Retention and notes |
|---|---|---|
| Account identity | `AuthUser`, Firebase Auth | Provider-managed identity; UID, name, email, photo URL, phone, provider and anonymous state. |
| Medication | `MedicationEntry`, JSON string in SharedPreferences | Device-local, includes text and reminder time/status. On sign-out, controller clears state and writes empty saved records. |
| Medication history | `MedicationLogEntry`, local JSON | Max 500 actions in memory/persisted after operations. |
| Hydration | `HydrationLogEntry`, total, date, recent entries and date-to-total history; SharedPreferences | Current day resets on new date; history trimmed to roughly 30 days. |
| Health Connect | `HealthData`/`DailyHealthData`, returned from native channel | Not saved as an app health history; reads current/granted records when requested. |
| Stress/goals/milestones | `HealthGoal`, `HealthMilestone`, date-keyed rating map in local JSON preferences | Cleared during `clearSessionData`; local to device, not synced. |
| Notifications | `AppNotification`, local JSON preferences | At most 100 shown/stored by controller; FCM foreground messages only. |
| Activity sessions | `ActivitySessionRecord`, SharedPreferences key `caringmate_activity_sessions_v1` | Local session history; persisted catalog records can be read but invalid/malformed data returns an empty list in current service. |
| Personal details | DOB, blood group, medical note in controller JSON preferences | Local; date 1900–today, one of eight blood groups, note capped to 500 characters. |
| Hospital results | `HospitalPlace`, transient page/service state | Fetched from Geoapify; no persistent local or cloud history found. |

SharedPreferences is convenience device storage, not a secure encrypted health-record vault. Records are not account-scoped at the storage-key level. Sign-out explicitly clears feature state in the controller but retains general preferences such as theme, unit selection and other settings. Profile photos are the notable cloud-stored user-content path.

## 12. Firebase and External Integrations

### Firebase configuration and observed use

- `lib/firebase_options.dart` provides Android options; unsupported targets throw. `android/app/google-services.json` exists for the Android Gradle Google Services plugin. Values are omitted.
- `firebase.json` points to `firestore.rules`, `firestore.indexes.json`, `storage.rules`.
- Authentication: Firebase Auth. Provider methods must be enabled/configured in Firebase Console.
- Storage: profile-photo upload to `users/{uid}/profile/{filename}` via `ProfilePhotoService`.
- Firestore: dependency and rules exist, but no use of `FirebaseFirestore`/`cloud_firestore` in app Dart source was found. Do not assume medication or health records are cloud-backed.
- App Check, Crashlytics, Analytics, Performance and Remote Config are initialized in code; configured products, enforcement, collection and live console state were not verified.
- Messaging: foreground listener and token retrieval only. Code comment explicitly says token is not sent to a backend until a secure registration flow exists.

### Geoapify / OpenStreetMap / Google Maps

`GeoapifyPlacesService` requests `https://api.geoapify.com/v2/places` with category `healthcare.hospital`, circular radius filter, proximity bias, optional name, limit and API key. It parses GeoJSON-like `features`, checks coordinates, computes distance with Geolocator and sorts nearest-first. API errors, timeouts and malformed responses are surfaced. Map layers use Geoapify tile template and display OpenStreetMap attribution. Directions open a Google Maps URL. `GEOAPIFY_API_KEY` is a Dart compile-time value. Any client-embedded key is extractable; restrict it to intended APIs/origins/quotas and avoid treating it as a secret.

## 13. Android Native Implementation

`MainActivity.kt` registers a `MethodChannel` named `caringmate/health_connect`. Methods:

- `checkAvailability`: maps Health Connect SDK statuses to `available`, `unavailable`, `update_required`, or `unknown`.
- `requestPermissions`: requests read access for steps, heart rate, distance, active calories, sleep, blood pressure and mindfulness only when feature-supported; only one request can be pending.
- `getGrantedPermissions`: reports current record grants and mindfulness support.
- `readHealthData`: accepts start/end epoch milliseconds, builds daily aggregate buckets for granted types, reads paged heart-rate samples and selects the latest current-day sample, then returns current values, daily history and permission flags. Security and other failures are returned as platform errors.

Manifest declares Health Connect read permissions, location, internet, notifications and boot-related permissions; package visibility includes `com.google.android.apps.healthdata`. Local-notification receivers are declared. Android application ID/namespace is `com.example.carelder`, app label `carelder`, min SDK 26, Java/Kotlin JVM 17. Gradle release build is currently configured with debug signing. This configuration is unsuitable for a store release. Native source and manifest were read; device execution and Gradle release packaging were not tested in this documentation pass.

## 14. Permissions, Privacy and Security

- Location is requested only when hospital search or SOS location is used. Denied and permanently denied cases have UI handling.
- Health records are read-only and gated by Android Health Connect record grants. No phone sensor step counter was found.
- Notification access is requested by FCM permission UI and local notification reminder flow. Android 13+ behavior, OEM restrictions and reboot persistence need device testing.
- Profile photos are sent to Firebase Storage. `storage.rules` restricts reads/writes to owner UID and constrains upload size/content type. Confirm the use of Firebase download URLs in Auth profile and intended access semantics before launch.
- `firestore.rules` defines user/caregiver-related paths, but client app does not currently use Firestore. Review rules against the intended caregiver product model and test them in Firebase Emulator before enabling client writes.
- Personal health details, medication notes, hydration and activity entries are local SharedPreferences data; consider platform backup behavior, device compromise, access through local backups and account switching. No encryption mechanism is visible in the inspected Flutter implementation.
- Geoapify key is compiled into the app; do not treat a client key as secret. Restrict key usage and quota. Never put signing credentials, private OAuth secrets, or service-account credentials in Flutter source.
- Diagnostics default to enabled in `AppController`; Firebase collection code runs when initialized. Confirm consent, privacy notice, Firebase configuration and default behavior with product/legal stakeholders.
- Profile/privacy text says local health data is not sent to Firebase; this broadly matches health/care state code, but the profile-photo upload is a cloud data flow and is not called out in `PrivacyPage`. Review and align privacy disclosures.
- Emergency UI accurately warns that the app does not auto-call or dispatch. Keep this explicit.

## 15. Developer Setup and Commands

### Prerequisites

- Flutter SDK and Dart compatible with the declared Dart SDK `^3.13.5`; Android Studio/SDK and JDK 17 for Android.
- Android device/emulator with Android Health Connect provider (or compatible Health Connect support) for health integration.
- Firebase Android project configuration, including enabled Firebase Auth providers and Storage rules/bucket. Firebase options currently only support Android.
- Geoapify API key with Places and map tile access, supplied as a compile-time Dart define.

### Typical commands

```powershell
flutter pub get
flutter run
flutter run --dart-define=GEOAPIFY_API_KEY=YOUR_RESTRICTED_KEY
flutter analyze
flutter test
flutter build apk --release --dart-define=GEOAPIFY_API_KEY=YOUR_RESTRICTED_KEY
```

Supply keys securely in local shell/CI configuration and do not paste actual key values into documentation. The Android Gradle release signing config must be replaced before distribution. The repository has no full feature setup/run guide at present; `README.md` is starter content.

The separate web prototype uses pnpm lockfile and package scripts: `pnpm install`, `pnpm dev`, `pnpm build`, `pnpm preview`, `pnpm format` from `CaringMate App Design/`. It is independent of `flutter run`.

## 16. Implementation Status Audit

Statuses below describe code evidence, not successful runtime validation. No physical device testing was performed for this profile.

| Capability | Status | Evidence / qualification |
|---|---|---|
| Five primary Flutter tabs and nested navigation | **Implemented and verified** | Direct source trace shows all five tabs wired in `AppShell`; no runtime test executed here. |
| Theme/accessibility preferences | **Implemented but not device-tested** | System/light/dark, larger text and persistence are coded; settings test covers unit preference only. |
| Firebase Android bootstrap | **Implemented but not device-tested** | Code/config present; target app options Android only and runtime Firebase project/provider not validated. |
| Email, anonymous, Google, GitHub Auth | **Implemented but not device-tested** | Methods and UI are wired; tests use fakes, not real provider credentials. |
| Phone sign-in / account upgrade | **Partially implemented** | Phone verification and linking interface exists, but account-upgrade screen has no discovered navigation entry; phone auto-verification callback is a no-op. |
| Firebase Storage profile image | **Implemented but not device-tested** | Gallery upload and Storage path code exists; no upload integration test/device run. |
| Firestore user/health/care persistence | **Planned / not connected** | Package/rules exist; no Firestore client usage in `lib/`. |
| Health Connect access and readings | **Implemented but not device-tested** | Dart/Kotlin channel and permission/read logic exist; one automated test mocks the platform channel. |
| Blood oxygen / SpO2 | **UI only / unsupported** | Home/settings can show the label; settings says Not available; no native permission or record read. |
| Phone step counter | **Unverified / not implemented in inspected source** | No phone sensor service found; steps come from Health Connect. Manifest includes activity-recognition permission despite UI claim. |
| Medication list/history | **Implemented but not device-tested** | Local model/state/forms and unit/widget tests; no physical notifications validation. |
| Medication notification | **Implemented but not device-tested** | Daily scheduler/plugin code present; exact-time/reboot/OEM behavior untested. |
| Hydration log, target and chart | **Implemented but not device-tested** | Local persistence and settings tests; UI/device behavior untested. |
| Hydration reminders | **Implemented but not device-tested** | Schedule generation and permissions present; OS scheduling behavior untested. |
| SOS/location/share/dialler | **Implemented but not device-tested** | Explicit manual action and error handling; actual permission, phone, share targets untested. |
| Geoapify hospital search and maps | **Implemented but not device-tested** | HTTP/map code present, but key, quota, network, attribution and real result quality unvalidated. |
| Hospital detail / directions | **Implemented but not device-tested** | External map link code; no mobile app handler test. |
| Firebase Messaging background delivery | **Broken or incomplete** | No background handler/token-registration backend or notification-action route found; UI explicitly notes setup missing. |
| Exercise/Yoga/Sports | **Implemented but not device-tested** | Catalog, stopwatch, feedback and local history; it is not physiological activity tracking. |
| Health goals/stress/milestones | **Implemented but not device-tested** | Local logic and tests cover persistence and mocked goal achievement; chart/aggregation semantics require product validation. |
| Privacy disclosure | **Partially implemented** | Informational screen exists; profile-photo cloud upload not included in its current summary. |
| Figma Make prototype | **Implemented as a separate prototype** | React screens and mock sample data; not integrated with Flutter backend or persistence. |
| AccountUpgradePage | **Unused or obsolete (likely)** | File exists and is implemented, but no route from active app was found. Confirm before deleting/reusing. |
| Default counter test | **Unused / obsolete for product confidence** | `test/widget_test.dart` tests a standalone counter, not CaringMate. |
| iOS / desktop / Flutter Web app | **Unverified** | Scaffold folders exist; Firebase options explicitly throw for non-Android and Health Connect is Android-only. |

## 17. Known Issues and Incomplete Work

1. **Firebase platform scope:** Firebase options only configure Android; `AuthGate` explicitly warns that other target platforms need configuration.
2. **Firebase products not connected end-to-end:** Firestore is a dependency and has security rules, but no Firestore persistence path is present. Remote Config is fetched but no app feature reads values.
3. **Messaging is partial:** FCM token is fetched but not registered with a trusted backend; no background message handler or tap/deep-link flow is present. The notification page itself describes the limitation.
4. **Account upgrade reachability:** `AccountUpgradePage` is present but no link from profile or guest account flow was found. Phone auth's automatic verification callback does nothing.
5. **Reminder persistence/platform behavior:** Schedules are local and rely on OS/plugin behavior; test Android exact alarms/inexact timing, reboot/update handling, notification permission denial, time zone changes and battery restrictions.
6. **Inconsistent claims:** `PrivacyPage` covers local records but not profile photo upload. Root `README.md` is generic. UI label and identifiers still say `carelder`. Home shows SpO2/blood pressure cards as unavailable rather than live in several cases.
7. **Permission mismatch:** Manifest declares `ACTIVITY_RECOGNITION`, while `AppPermissionsPage` says activity recognition is not used. Reconcile and remove only if not required by a dependency or future feature.
8. **Appearance inconsistency:** Some screens/cards use fixed light colors/text; dark theme is not demonstrably consistent end to end.
9. **State architecture:** Large `AppController` owns multiple feature domains, persistence and scheduling-related state; no per-user storage namespace or repository boundary.
10. **Data edge cases:** Local data is JSON in SharedPreferences; consider malformed-data recovery, device backup and behavior when two accounts use one install. `ActivityHistoryService.load()` treats malformed JSON/type as empty history.
11. **Release config:** Android release variant currently uses debug signing; no verified production signing, app ID, version rollout, Crashlytics mapping upload or store build.
12. **Assets/typography:** No Flutter asset/font bundle declared. `Plus Jakarta Sans` is named in Flutter theme but is not bundled by this repository.
13. **Figma prototype divergence:** Prototype includes mock datasets, simulated permissions and screen states, some of which do not match actual app support (e.g. sample SpO2/emergency contacts). Avoid porting mock assertions as implementation facts.
14. **Unreviewed artifacts/config:** `CaringMate App Design.zip`, `.secrets/` contents, generated build outputs, and complete non-Android native platform configs were not inspected.

## 18. Remaining Development Roadmap

Recommended order:

1. **Make platform and product scope explicit:** Decide Android-only versus supported iOS/web/desktop. Configure FlutterFire for each supported target and align app/package branding and product version.
2. **Close user journeys:** Connect guest account upgrade from Profile; confirm linking behavior and phone OTP states; implement appropriate session/account removal.
3. **Complete notification delivery:** Define backend token registration and authorization, background delivery, tap actions, and privacy/retention. Validate local schedules across permission and OS lifecycle changes.
4. **Set data architecture/privacy boundaries:** Decide which records are local versus cloud, scope local data by authenticated user if necessary, document deletion/export/backup, and avoid moving health data to Firestore without an explicit consent/security design.
5. **Validate Health Connect:** Test installs/provider availability/update-required, partial grants/revocation, empty data, daylight-saving/day-boundary behavior, aggregation units, and real representative records on devices. Resolve the unused activity-recognition permission.
6. **Validate emergency/location/map flows:** Test denied/denied-forever location, low accuracy, no network/API key/quota, external dialler/map/share behavior and local emergency-number suitability.
7. **Privacy/security review:** Align privacy disclosure with Firebase Storage and diagnostics; validate Firebase rules with emulator tests; configure App Check enforcement and API key restrictions; confirm backup/encryption/retention choices.
8. **Accessibility and design QA:** Audit contrast in dark mode, dynamic text/overflow, screen reader semantics, touch targets, orientation and small/large displays; decide whether the Flutter UI should converge with Figma prototype.
9. **Release preparation:** Configure release signing, package ID, app icon/name, version, Firebase release settings, restricted API key, crash reporting, store disclosures, and actual release build/device test.

## 19. Testing and Release Readiness

### Existing tests

- `test/auth_flow_test.dart`: fake auth and notification permission widget tests; tests sign-in routing, provider calls, surfaced provider error, signed-in profile and sign-out clearing, notifications, profile editing.
- `test/health_features_test.dart`: HealthData map round-trip, health goal/stress/milestone persistence and clearing, mocked Health Connect goal achievements.
- `test/personal_settings_test.dart`: local personal details/preferences persistence, validation, cleanup and units widget control.
- `test/widget_test.dart`: standalone counter smoke test, not the application.

Tests were inspected but **not run** in this documentation-only task. No build, static analysis, emulator/device verification, Firebase emulator test, Geoapify live request, notification schedule test, or release build was performed. Therefore there are no fresh pass/fail results to claim.

### Release readiness snapshot

**Not release-ready on available evidence.** The app advertises itself as a development build. Android release signing is debug-configured; platform Firebase setup is Android-only; FCM backend/background behavior is incomplete; device-dependent health/location/notification paths are untested; privacy disclosure requires review. Before release, run at minimum `flutter analyze`, `flutter test`, debug/release Android builds with proper signing, Firebase rules/emulator tests, and a documented physical-device matrix.

## 20. Final Technical Handover

- Start with `lib/main.dart`, then `lib/app.dart`, `lib/screens/auth_gate.dart` and `lib/core/app_state.dart`.
- Use `AppScope.of(context)` for current shared state. App tabs are wired in `lib/screens/app_shell.dart`; `AppShellNavigation` handles cross-tab quick routes.
- Health Connect behavior crosses the Dart `HealthConnectService` channel into `android/app/src/main/kotlin/com/example/carelder/MainActivity.kt`; keep the method names and payload keys synchronized with `HealthData`.
- Care and activity records are local preferences, not Firestore data. Profile photos are uploaded to Firebase Storage.
- Geoapify configuration is compile-time `GEOAPIFY_API_KEY`; do not commit a live key and restrict its allowed services/quota.
- Treat the Figma Make project as a mock reference only. Reconcile discrepancies with Flutter behavior before porting UI or feature assumptions.
- Preserve user/local work when editing. The repository had numerous modified and untracked application/configuration files at inspection time; this handover created only `PROJECT_MASTER_PROFILE.md`.
- Remaining uncertainties: actual Firebase Console/provider/rules state; contents/validity of Google services config and ignored secrets; live Geoapify key/quota; Android device/API behavior; full iOS/macOS/Linux/Windows/Web native setup; whether account-upgrade UI is intentionally pending; and whether `CaringMate App Design.zip` contains additional design materials.

### Inspection disclosure

Inspected all 51 discovered Dart files under `lib/` at source level, all four Flutter test files, the Android application manifest/Kotlin Health Connect implementation/Gradle files and relevant launch resources, Flutter dependency/configuration declarations, Firebase rules/index references, and the primary source/configuration files for `CaringMate App Design/` including `.figma/` inventory. No Figma `.fig` file was present in the inspected `.figma` folder.

Not fully inspected: the contents of `CaringMate App Design.zip`, ignored `.secrets/`, `android/app/google-services.json` values, `CARINGMATE_PROJECT_AUDIT.md` in full, build/generated caches, and complete native project files for iOS/macOS/Linux/Windows/Web. These were excluded or left unread to avoid copying private configuration and because they are generated/outside the Android-first feature paths. No claims about their detailed contents or runtime behavior are made here.
