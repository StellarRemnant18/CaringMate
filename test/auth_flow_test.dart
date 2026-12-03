import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:carelder/core/app_state.dart';
import 'package:carelder/models/app_models.dart';
import 'package:carelder/models/auth_user.dart';
import 'package:carelder/screens/app_shell.dart';
import 'package:carelder/screens/auth_gate.dart';
import 'package:carelder/screens/notifications_page.dart';
import 'package:carelder/screens/profile_page.dart';
import 'package:carelder/screens/sign_in_page.dart';
import 'package:carelder/services/auth_service.dart';
import 'package:carelder/services/firebase_messaging_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const signedInUser = AuthUser(
    displayName: 'Ada Care',
    email: 'ada@example.com',
    photoUrl: null,
    providerId: 'google.com',
  );
    setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Authentication flow', () {
    testWidgets('signed-out users see provider sign-in, not the app shell', (
      tester,
    ) async {
      final controller = AppController();
      final authService = _FakeAuthService();

      await tester.pumpWidget(
        MaterialApp(
          home: AppScope(
            controller: controller,
            child: AuthGate(
              authService: authService,
              firebaseInitialized: true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Continue with GitHub'), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);

      await authService.dispose();
    });

    testWidgets('provider buttons invoke their matching auth operations', (
      tester,
    ) async {
      final authService = _FakeAuthService();

      await tester.pumpWidget(
        MaterialApp(home: SignInPage(authService: authService)),
      );

      await tester.tap(find.text('Continue with Google'));
      await tester.pumpAndSettle();

      expect(authService.googleSignIns, 1);
      expect(find.text('Signed in successfully.'), findsOneWidget);

      await tester.tap(find.text('Continue with GitHub'));
      await tester.pumpAndSettle();

      expect(authService.githubSignIns, 1);

      await authService.dispose();
    });

    testWidgets(
      'provider setup failures are shown without exposing raw errors',
      (tester) async {
        final authService = _FakeAuthService()
          ..googleError = FirebaseAuthException(
            code: 'operation-not-allowed',
            message: 'private provider diagnostic',
          );

        await tester.pumpWidget(
          MaterialApp(home: SignInPage(authService: authService)),
        );

        await tester.tap(find.text('Continue with Google'));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('not enabled for the Firebase project'),
          findsOneWidget,
        );
        expect(
          find.textContaining('private provider diagnostic'),
          findsNothing,
        );

        await authService.dispose();
      },
    );

    testWidgets(
      'authenticated users enter protected tabs and see their account',
      (tester) async {
        final controller = AppController();
        final authService = _FakeAuthService(initialUser: signedInUser);

        await tester.pumpWidget(
          MaterialApp(
            home: AppScope(
              controller: controller,
              child: AuthGate(
                authService: authService,
                firebaseInitialized: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(AppShell), findsOneWidget);

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        expect(find.text('Ada Care'), findsOneWidget);
        expect(find.text('Sign out'), findsOneWidget);

        await authService.dispose();
      },
    );

    testWidgets('sign-out clears in-memory user data after confirmation', (
      tester,
    ) async {
      final controller = AppController()
        ..addWater(250)
        ..addMedication(
          const MedicationEntry(id: 'm1', name: 'Medicine', schedule: 'Daily'),
        )
        ..addNotification(
          AppNotification(
            id: 'n1',
            title: 'Reminder',
            body: 'Test',
            receivedAt: DateTime(2026),
          ),
        );

      final authService = _FakeAuthService(initialUser: signedInUser);

      await tester.pumpWidget(
        MaterialApp(
          home: AppScope(
            controller: controller,
            child: Scaffold(
              body: ProfilePage(user: signedInUser, authService: authService),
            ),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(OutlinedButton, 'Sign out'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
      await tester.pumpAndSettle();

      expect(authService.signOuts, 1);
      expect(controller.waterIntakeMl, 0);
      expect(controller.medications, isEmpty);
      expect(controller.notifications, isEmpty);

      await authService.dispose();
    });
  });

  group('Notification permissions', () {
    testWidgets('notifications page requests permission and reports status', (
      tester,
    ) async {
      final controller = AppController();
      final permissionService = _FakeNotificationPermissionService();

      await tester.pumpWidget(
        MaterialApp(
          home: AppScope(
            controller: controller,
            child: Scaffold(
              body: NotificationsPage(permissionService: permissionService),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Not requested'), findsOneWidget);

      await tester.tap(find.text('Enable notifications'));
      await tester.pumpAndSettle();

      expect(permissionService.requests, 1);
      expect(find.text('Allowed'), findsOneWidget);
      expect(find.text('Notification permission enabled.'), findsOneWidget);
    });
  });

  group('Profile management', () {
    testWidgets(
      'editing display name supports cancel and save without widget assertions',
      (tester) async {
        addTearDown(tester.view.resetViewInsets);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Provide enough vertical space for the profile controls.
        tester.view.physicalSize = const Size(1000, 1600);
        tester.view.devicePixelRatio = 1.0;

        final controller = AppController();
        final authService = _FakeAuthService(
          initialUser: signedInUser,
          emitUpdates: true,
        );

        await tester.pumpWidget(
          AppScope(
            controller: controller,
            child: MaterialApp(
              home: AuthGate(
                authService: authService,
                firebaseInitialized: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();

        final editProfileButton = find.widgetWithText(
          OutlinedButton,
          'Edit profile',
        );

        // Confirm the edit control is present before interacting.
        expect(editProfileButton, findsOneWidget);

        // Cancel path.
        await tester.ensureVisible(editProfileButton);
        await tester.pumpAndSettle();

        await tester.tap(editProfileButton);
        await tester.pumpAndSettle();

        expect(find.byType(TextField), findsNWidgets(2));

        await tester.pageBack();
        await tester.pumpAndSettle();

        expect(find.text('Ada Care'), findsOneWidget);

        // Save path.
        await tester.ensureVisible(editProfileButton);
        await tester.pumpAndSettle();

        await tester.tap(editProfileButton);
        await tester.pumpAndSettle();

        expect(find.byType(TextField), findsNWidgets(2));

        // Simulate the keyboard opening.
        tester.view.viewInsets = const FakeViewPadding(bottom: 600);
        await tester.pump();

        await tester.enterText(find.byType(TextField).first, 'New Name');

        await tester.tap(find.widgetWithText(TextButton, 'Save'));
        await tester.pump();

// Simulate the keyboard closing.
tester.view.viewInsets = FakeViewPadding.zero;

await tester.pump(const Duration(milliseconds: 50));

// Allow the asynchronous save operation to complete.
await tester.pump();
await tester.pump(const Duration(milliseconds: 300));
await tester.pump();
await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('New Name'), findsOneWidget);
        expect(find.text('Profile changes saved.'), findsOneWidget);

        await authService.dispose();
      },
    );
  });
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({this.initialUser, this.emitUpdates = false})
    : _currentUser = initialUser;

  final AuthUser? initialUser;
  final bool emitUpdates;

  AuthUser? _currentUser;

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  Object? googleError;

  int googleSignIns = 0;
  int githubSignIns = 0;
  int signOuts = 0;
  int anonymousSignIns = 0;
  int emailSignIns = 0;
  int emailAccountCreations = 0;
  int phoneCodeRequests = 0;
  int phoneVerifications = 0;

  @override
  Stream<AuthUser?> get authStateChanges {
    if (!emitUpdates) {
      return Stream<AuthUser?>.value(initialUser);
    }

    return Stream<AuthUser?>.multi((controller) {
      controller.add(_currentUser);

      final subscription = _controller.stream.listen(
        controller.add,
        onError: controller.addError,
        onDone: controller.close,
      );

      controller.onCancel = subscription.cancel;
    });
  }

  @override
  Future<AuthUser> signInAnonymously() async {
    anonymousSignIns++;

    return const AuthUser(
      displayName: 'Guest',
      email: null,
      photoUrl: null,
      providerId: null,
      isAnonymous: true,
    );
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    googleSignIns++;

    if (googleError != null) {
      throw googleError!;
    }

    return signedInUserForTest;
  }

  @override
  Future<AuthUser> signInWithGitHub() async {
    githubSignIns++;
    return signedInUserForTest;
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    emailSignIns++;
    return signedInUserForTest;
  }

  @override
  Future<AuthUser> createAccountWithEmail({
    required String email,
    required String password,
  }) async {
    emailAccountCreations++;
    return signedInUserForTest;
  }

  @override
  Future<String> sendPhoneVerificationCode(String phoneNumber) async {
    phoneCodeRequests++;
    return 'test-verification-id';
  }

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    phoneVerifications++;
    return signedInUserForTest;
  }

  @override
  Future<AuthUser> updateDisplayName(String displayName) async {
    final updated = AuthUser(
      displayName: displayName.trim(),
      email: signedInUserForTest.email,
      photoUrl: signedInUserForTest.photoUrl,
      providerId: signedInUserForTest.providerId,
      isAnonymous: signedInUserForTest.isAnonymous,
      uid: signedInUserForTest.uid,
      phoneNumber: signedInUserForTest.phoneNumber,
    );

    _currentUser = updated;

    if (emitUpdates) {
      _controller.add(updated);
    }

    return updated;
  }

  @override
  Future<AuthUser> updatePhotoUrl(String photoUrl) async {
    final updated = AuthUser(
      displayName: _currentUser?.displayName ?? signedInUserForTest.displayName,
      email: _currentUser?.email ?? signedInUserForTest.email,
      photoUrl: photoUrl,
      providerId: _currentUser?.providerId ?? signedInUserForTest.providerId,
      isAnonymous: _currentUser?.isAnonymous ?? signedInUserForTest.isAnonymous,
      uid: _currentUser?.uid ?? signedInUserForTest.uid,
      phoneNumber: _currentUser?.phoneNumber ?? signedInUserForTest.phoneNumber,
    );

    _currentUser = updated;
    if (emitUpdates) {
      _controller.add(updated);
    }
    return updated;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

const signedInUserForTest = AuthUser(
  displayName: 'Ada Care',
  email: 'ada@example.com',
  photoUrl: null,
  providerId: 'google.com',
);

class _FakeNotificationPermissionService
    implements NotificationPermissionService {
  int requests = 0;

  AuthorizationStatus status = AuthorizationStatus.notDetermined;

  @override
  Future<AuthorizationStatus> getPermissionStatus() async {
    return status;
  }

  @override
  Future<AuthorizationStatus> requestPermission() async {
    requests++;
    status = AuthorizationStatus.authorized;
    return status;
  }
}
