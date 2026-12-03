class AuthUser {
  const AuthUser({
    required this.displayName,
    required this.email,
    required this.photoUrl,
    required this.providerId,
    this.isAnonymous = false,
    this.uid,
    this.phoneNumber,
  });

  final String? displayName;
  final String? email;
  final String? photoUrl;
  final String? providerId;
  final bool isAnonymous;
  final String? uid;
  final String? phoneNumber;
}
