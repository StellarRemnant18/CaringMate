
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/auth_user.dart';

class UserProfileService {
  UserProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> ensureUserProfile(AuthUser user) async {
    final uid = user.uid;

    if (uid == null || uid.isEmpty) {
      throw ArgumentError('User ID is required to create a profile.');
    }

    final profileRef = _firestore.collection('users').doc(uid);
    final snapshot = await profileRef.get();

    final profileData = <String, dynamic>{
      'uid': uid,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      profileData['name'] = user.displayName!.trim();
    }

    if (user.email != null) {
      profileData['email'] = user.email;
    }

    if (user.photoUrl != null) {
      profileData['photoUrl'] = user.photoUrl;
    }

    if (user.providerId != null) {
      profileData['providerId'] = user.providerId;
    }

    if (!snapshot.exists) {
      profileData['createdAt'] = FieldValue.serverTimestamp();
    }

    await profileRef.set(profileData, SetOptions(merge: true));
  }
}
