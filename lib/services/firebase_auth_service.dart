
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../models/auth_user.dart';
import 'auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService({FirebaseAuth? firebaseAuth})
      : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _firebaseAuth;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.userChanges().map(_mapUser);

  @override
  Future<AuthUser> signInAnonymously() async {
    final credential = await _firebaseAuth.signInAnonymously();
    return _requireUser(credential);
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    final provider = GoogleAuthProvider();
    final currentUser = _firebaseAuth.currentUser;

    final credential = currentUser?.isAnonymous == true
        ? await currentUser!.linkWithProvider(provider)
        : await _firebaseAuth.signInWithProvider(provider);

    return _requireUser(credential);
  }

  @override
  Future<AuthUser> signInWithGitHub() async {
    final provider = GithubAuthProvider()..addScope('user:email');
    final currentUser = _firebaseAuth.currentUser;

    final credential = currentUser?.isAnonymous == true
        ? await currentUser!.linkWithProvider(provider)
        : await _firebaseAuth.signInWithProvider(provider);

    return _requireUser(credential);
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    return _requireUser(credential);
  }

  @override
  Future<AuthUser> createAccountWithEmail({
    required String email,
    required String password,
  }) async {
    final currentUser = _firebaseAuth.currentUser;

    final credential = currentUser?.isAnonymous == true
        ? await currentUser!.linkWithCredential(
            EmailAuthProvider.credential(
              email: email.trim(),
              password: password,
            ),
          )
        : await _firebaseAuth.createUserWithEmailAndPassword(
            email: email.trim(),
            password: password,
          );

    return _requireUser(credential);
  }

  @override
  Future<String> sendPhoneVerificationCode(String phoneNumber) async {
    final completer = Completer<String>();

    await _firebaseAuth.verifyPhoneNumber(
      phoneNumber: phoneNumber.trim(),
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: (FirebaseAuthException error) {
        print('========== PHONE AUTH DEBUG ==========');
        print('ERROR CODE: ${error.code}');
        print('ERROR MESSAGE: ${error.message}');
        print('======================================');

        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      },
      codeSent: (String verificationId, int? resendToken) {
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
      codeAutoRetrievalTimeout: (String verificationId) {
        if (!completer.isCompleted) {
          completer.complete(verificationId);
        }
      },
    );

    return completer.future;
  }

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final phoneCredential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );

    final currentUser = _firebaseAuth.currentUser;

    final credential = currentUser?.isAnonymous == true
        ? await currentUser!.linkWithCredential(phoneCredential)
        : await _firebaseAuth.signInWithCredential(phoneCredential);

    return _requireUser(credential);
  }

  @override
  Future<AuthUser> updateDisplayName(String displayName) async {
    final name = displayName.trim();

    if (name.isEmpty) {
      throw ArgumentError('Display name cannot be empty.');
    }

    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No authenticated user was found.',
      );
    }

    await user.updateDisplayName(name);
    await user.reload();

    final updatedUser = _firebaseAuth.currentUser;

    if (updatedUser == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'The updated user could not be loaded.',
      );
    }

    return _mapUser(updatedUser)!;
  }

  @override
  Future<AuthUser> updatePhotoUrl(String photoUrl) async {
    final user = _firebaseAuth.currentUser;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'No authenticated user was found.',
      );
    }

    await user.updatePhotoURL(photoUrl);
    await user.reload();

    final updatedUser = _firebaseAuth.currentUser;

    if (updatedUser == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'The updated user could not be loaded.',
      );
    }

    return _mapUser(updatedUser)!;
  }

  @override
  Future<void> signOut() => _firebaseAuth.signOut();

  AuthUser _requireUser(UserCredential credential) {
    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-not-found',
        message: 'Firebase returned a sign-in result without a user.',
      );
    }

    return _mapUser(user)!;
  }

  AuthUser? _mapUser(User? user) {
    if (user == null) return null;

    String? displayName = user.displayName;

    if (displayName == null || displayName.trim().isEmpty) {
      for (final provider in user.providerData) {
        final providerName = provider.displayName?.trim();

        if (providerName != null && providerName.isNotEmpty) {
          displayName = providerName;
          break;
        }
      }
    }

    return AuthUser(
      uid: user.uid,
      displayName: displayName,
      email: user.email,
      photoUrl: user.photoURL,
      phoneNumber: user.phoneNumber,
      isAnonymous: user.isAnonymous,
      providerId: user.providerData.isEmpty
          ? 'firebase'
          : user.providerData.first.providerId,
    );
  }
}

String authErrorMessage(Object error) {
    print('========== AUTHENTICATION DEBUG ==========');
  print('ERROR TYPE: ${error.runtimeType}');

  if (error is FirebaseAuthException) {
    print('ERROR CODE: ${error.code}');
    print('ERROR MESSAGE: ${error.message}');
  } else {
    print('ERROR: $error');
  }

  print('==========================================');
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in provider. '
            'Use the provider originally linked to that account.';

      case 'credential-already-in-use':
        return 'These sign-in details are already linked to another account. '
            'Sign in using that existing account instead.';

      case 'provider-already-linked':
        return 'This sign-in provider is already linked to your account.';

      case 'email-already-in-use':
        return 'An account already exists with this email address. '
            'Try signing in instead.';

      case 'invalid-email':
        return 'Enter a valid email address.';

      case 'weak-password':
        return 'Choose a stronger password.';

      case 'wrong-password':
      case 'invalid-credential':
        return 'The sign-in details are incorrect or invalid. '
            'Check them and try again.';

      case 'user-not-found':
        return 'No account was found with those details.';

      case 'invalid-phone-number':
        return 'Enter a valid phone number, including the country code.';

      case 'invalid-verification-code':
        return 'The verification code is incorrect. Check it and try again.';

      case 'session-expired':
        return 'The verification session expired. Request a new code.';

      case 'quota-exceeded':
        return 'The SMS verification limit has been reached. Try again later.';

      case 'operation-not-allowed':
        return 'This sign-in method is not enabled for the Firebase project: '
            'enable the provider in Firebase Authentication settings.';

      case 'user-disabled':
        return 'This account has been disabled. Contact the app administrator.';

      case 'network-request-failed':
        return 'Could not reach Firebase. Check your internet connection.';

      case 'too-many-requests':
        return 'There have been too many attempts. Wait and try again later.';

      case 'web-context-canceled':
      case 'popup-closed-by-user':
      case 'canceled':
        return 'Sign-in was cancelled.';

      default:
        return 'Authentication could not be completed. Check the details '
            'and Firebase provider configuration, then try again.';
    }
  }

  return 'Authentication could not be completed. Check your connection '
      'and try again.';
}
