import 'dart:convert';
import 'package:flutter/services.dart';
import '../core/utils/app_logger.dart';
import '../models/assessment_model.dart';
import '../models/mood_log.dart';
import '../models/recommendation_model.dart';
import '../models/user_feedback.dart';
import '../models/user_preferences.dart';
import '../models/user_profile.dart';

import '../models/wellness_activity.dart';

/// Persistent device-local storage backed by Android SharedPreferences.
/// Ensures user profile, consent, assessments, mood logs, activities,
/// feedback, and preferences survive closing/clearing the app even when
/// Cloud Firestore is offline or awaiting server provisioning.
class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  static const MethodChannel _channel = MethodChannel('mothermind/local_prefs');
  final Map<String, String> _memoryFallback = {};

  Future<void> _setString(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _channel.invokeMethod<bool>('setString', {
        'key': key,
        'value': value,
      });
    } catch (_) {
      // Test environment without platform channel uses memoryFallback.
    }
  }

  Future<String?> _getString(String key) async {
    try {
      final result = await _channel.invokeMethod<String>('getString', {
        'key': key,
      });
      return result ?? _memoryFallback[key];
    } catch (_) {
      return _memoryFallback[key];
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _setString('mm_${profile.uid}_profile', jsonEncode(profile.toMap()));
  }

  Future<UserProfile?> getProfile(String uid) async {
    final raw = await _getString('mm_${uid}_profile');
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePreferences(UserPreferences prefs) async {
    await _setString(
      'mm_${prefs.userId}_preferences',
      jsonEncode(prefs.toMap()),
    );
  }

  Future<UserPreferences?> getPreferences(String uid) async {
    final raw = await _getString('mm_${uid}_preferences');
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserPreferences.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _upsertItem(
    String key,
    Map<String, dynamic> itemMap,
    String idField,
  ) async {
    final list = await _getMapList(key);
    list.removeWhere((e) => e[idField] == itemMap[idField]);
    list.insert(0, itemMap);
    await _setString(key, jsonEncode(list));
  }

  Future<List<Map<String, dynamic>>> _getMapList(String key) async {
    final raw = await _getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveAssessment(AssessmentRecord record) =>
      _upsertItem('mm_${record.userId}_assessments', record.toMap(), 'id');

  Future<List<AssessmentRecord>> getAssessments(String uid) async {
    final list = await _getMapList('mm_${uid}_assessments');
    return list.map(AssessmentRecord.fromMap).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveMoodLog(MoodLog log) =>
      _upsertItem('mm_${log.userId}_mood_logs', log.toMap(), 'id');

  Future<List<MoodLog>> getMoodLogs(String uid) async {
    final list = await _getMapList('mm_${uid}_mood_logs');
    return list.map(MoodLog.fromMap).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveRecommendation(RecommendationRecord rec) =>
      _upsertItem('mm_${rec.userId}_recommendations', rec.toMap(), 'id');

  Future<List<RecommendationRecord>> getRecommendations(String uid) async {
    final list = await _getMapList('mm_${uid}_recommendations');
    return list.map(RecommendationRecord.fromMap).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveActivityHistory(ActivityHistory entry) => _upsertItem(
        'mm_${entry.userId}_activity_history',
        entry.toMap(),
        'id',
      );

  Future<List<ActivityHistory>> getActivityHistory(String uid) async {
    final list = await _getMapList('mm_${uid}_activity_history');
    return list.map(ActivityHistory.fromMap).toList()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
  }

  Future<void> saveFeedback(UserFeedback fb) =>
      _upsertItem('mm_${fb.userId}_user_feedback', fb.toMap(), 'id');

  Future<List<UserFeedback>> getFeedback(String uid) async {
    final list = await _getMapList('mm_${uid}_user_feedback');
    return list.map(UserFeedback.fromMap).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveNotification(NotificationRecord rec) =>
      _upsertItem('mm_${rec.userId}_notifications', rec.toMap(), 'id');

  Future<List<NotificationRecord>> getNotifications(String uid) async {
    final list = await _getMapList('mm_${uid}_notifications');
    return list.map(NotificationRecord.fromMap).toList()
      ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
  }

  Future<void> clearUser(String uid) async {
    final keys = [
      'mm_${uid}_profile',
      'mm_${uid}_preferences',
      'mm_${uid}_assessments',
      'mm_${uid}_mood_logs',
      'mm_${uid}_recommendations',
      'mm_${uid}_activity_history',
      'mm_${uid}_user_feedback',
      'mm_${uid}_notifications',
    ];
    for (final k in keys) {
      _memoryFallback.remove(k);
    }
    try {
      await _channel.invokeMethod<bool>('removeKeys', {'keys': keys});
    } catch (_) {}
    AppLogger.info('LocalStorageService', 'Cleared local user storage.');
  }
}
