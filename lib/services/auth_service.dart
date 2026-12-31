import '../models/auth_user.dart';

abstract interface class AuthService {
  Stream<AuthUser?> get authStateChanges;

  Future<AuthUser> signInAnonymously();

  Future<AuthUser> signInWithGoogle();

  Future<AuthUser> signInWithGitHub();

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> createAccountWithEmail({
    required String email,
    required String password,
  });

  Future<String> sendPhoneVerificationCode(String phoneNumber);

  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  });

  Future<AuthUser> updateDisplayName(String displayName);

  Future<AuthUser> updatePhotoUrl(String photoUrl);

  Future<void> signOut();
}
