import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/activity_session.dart';

class ActivityHistoryService {
  static const _storageKey = 'caringmate_activity_sessions_v1';
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  Future<List<ActivitySessionRecord>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null || encoded.isEmpty) return const [];

    try {
      final decoded = jsonDecode(encoded);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((item) => ActivitySessionRecord.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    } on FormatException {
      return const [];
    } on TypeError {
      return const [];
    }
  }

  Future<void> save(ActivitySessionRecord record) async {
    final existing = await load();
    final updated = [record, ...existing.where((item) => item.id != record.id)];
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
    revision.value++;
  }
}
