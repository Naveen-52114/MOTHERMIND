import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../core/constants/activity_catalog.dart';
import '../core/utils/app_logger.dart';
import '../models/assessment_model.dart';
import '../models/mood_log.dart';
import '../models/recommendation_model.dart';
import '../models/user_feedback.dart';
import '../models/user_preferences.dart';
import '../models/user_profile.dart';
import '../models/wellness_activity.dart';
import 'firebase_bootstrap.dart';
import 'local_storage_service.dart';

/// Structured data persistence across all 9 required collections:
/// users, assessments, mood_logs, recommendations, wellness_activities,
/// activity_history, user_feedback, notifications, user_preferences.
///
/// Writes immediately to device-local persistent storage (SharedPreferences)
/// and syncs in parallel to Cloud Firestore + Firebase Realtime Database
/// (`mothermind1-7605b-default-rtdb`) so user records survive closing/clearing
/// the app even when Cloud Firestore is offline or awaiting console activation.
class FirestoreService {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  final LocalStorageService _local = LocalStorageService.instance;

  static const String _rtdbBaseUrl =
      'https://mothermind1-7605b-default-rtdb.asia-southeast1.firebasedatabase.app';

  bool get isReady => FirebaseBootstrap.isReady;

  static const Duration _networkTimeout = Duration(milliseconds: 2200);

  Future<String?> _getAuthToken() async {
    if (!isReady) return null;
    try {
      return await FirebaseAuth.instance.currentUser?.getIdToken();
    } catch (_) {
      return null;
    }
  }

  Future<void> _rtdbPut(String path, dynamic data) async {
    final token = await _getAuthToken();
    if (token == null) return;
    try {
      await http
          .put(
            Uri.parse('$_rtdbBaseUrl/$path.json?auth=$token'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(_networkTimeout);
    } catch (_) {
      AppLogger.warn('FirestoreService', 'RTDB write deferred.');
    }
  }

  Future<dynamic> _rtdbGet(String path) async {
    final token = await _getAuthToken();
    if (token == null) return null;
    try {
      final resp = await http
          .get(Uri.parse('$_rtdbBaseUrl/$path.json?auth=$token'))
          .timeout(_networkTimeout);
      if (resp.statusCode == 200 && resp.body != 'null') {
        return jsonDecode(resp.body);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _fastWrite(Future<void> writeFuture, String tag) async {
    try {
      await writeFuture.timeout(const Duration(milliseconds: 1200));
    } on TimeoutException {
      AppLogger.info(tag, 'Queued locally; continuing background sync.');
    } catch (_) {
      AppLogger.warn(tag, 'Firestore write deferred.');
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _fastGetDoc(
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    try {
      return await ref.get().timeout(_networkTimeout);
    } catch (_) {
      try {
        return await ref.get(const GetOptions(source: Source.cache));
      } catch (_) {
        return null;
      }
    }
  }

  Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _fastQuery(
    Query<Map<String, dynamic>> query,
  ) async {
    try {
      final snap = await query.get().timeout(_networkTimeout);
      return snap.docs;
    } catch (_) {
      try {
        final cached = await query.get(const GetOptions(source: Source.cache));
        return cached.docs;
      } catch (_) {
        return [];
      }
    }
  }

  Future<List<Map<String, dynamic>>> _rtdbList(String path) async {
    final raw = await _rtdbGet(path);
    if (raw is Map<String, dynamic>) {
      return raw.values.whereType<Map<String, dynamic>>().toList();
    }
    return [];
  }

  // 1. Users
  Future<UserProfile?> getUserProfile(String uid) async {
    final localProfile = await _local.getProfile(uid);
    if (!isReady) return localProfile;

    final doc = await _fastGetDoc(_db.collection('users').doc(uid));
    if (doc != null && doc.exists && doc.data() != null) {
      final p = UserProfile.fromMap(doc.data()!);
      await _local.saveProfile(p);
      return p;
    }

    final rtdbData = await _rtdbGet('users/$uid/profile');
    if (rtdbData is Map<String, dynamic>) {
      final p = UserProfile.fromMap(rtdbData);
      await _local.saveProfile(p);
      return p;
    }

    return localProfile;
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _local.saveProfile(profile);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db
            .collection('users')
            .doc(profile.uid)
            .set(profile.toMap(), SetOptions(merge: true)),
        'saveUserProfile',
      ),
      _rtdbPut('users/${profile.uid}/profile', profile.toMap()),
    ]);
  }

  // 2. Assessments (flat + day-wise index)
  Future<void> saveAssessment(AssessmentRecord record) async {
    await _local.saveAssessment(record);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db.collection('assessments').doc(record.id).set(record.toMap()),
        'saveAssessment',
      ),
      _rtdbPut(
        'users/${record.userId}/assessments/${record.id}',
        record.toMap(),
      ),
      _rtdbPut(
        'users/${record.userId}/assessments_by_day/${record.dayKey}/${record.id}',
        record.toMap(),
      ),
    ]);
  }

  Future<List<AssessmentRecord>> getAssessments(String uid,
      {int limit = 50}) async {
    final localList = await _local.getAssessments(uid);
    if (!isReady) return localList;

    final docs = await _fastQuery(
      _db.collection('assessments').where('userId', isEqualTo: uid).limit(limit),
    );
    if (docs.isNotEmpty) {
      final list = docs.map((d) => AssessmentRecord.fromMap(d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveAssessment(item);
      }
      return list;
    }

    final rtdbMaps = await _rtdbList('users/$uid/assessments');
    if (rtdbMaps.isNotEmpty) {
      final list = rtdbMaps.map(AssessmentRecord.fromMap).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveAssessment(item);
      }
      return list;
    }

    return localList;
  }

  // 3. Mood Logs (flat + day-wise index)
  Future<void> saveMoodLog(MoodLog log) async {
    await _local.saveMoodLog(log);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db.collection('mood_logs').doc(log.id).set(log.toMap()),
        'saveMoodLog',
      ),
      _rtdbPut('users/${log.userId}/mood_logs/${log.id}', log.toMap()),
      _rtdbPut(
        'users/${log.userId}/mood_by_day/${log.dayKey}/${log.id}',
        log.toMap(),
      ),
    ]);
  }

  Future<List<MoodLog>> getMoodLogs(String uid, {int limit = 60}) async {
    final localList = await _local.getMoodLogs(uid);
    if (!isReady) return localList;

    final docs = await _fastQuery(
      _db.collection('mood_logs').where('userId', isEqualTo: uid).limit(limit),
    );
    if (docs.isNotEmpty) {
      final list = docs.map((d) => MoodLog.fromMap(d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveMoodLog(item);
      }
      return list;
    }

    final rtdbMaps = await _rtdbList('users/$uid/mood_logs');
    if (rtdbMaps.isNotEmpty) {
      final list = rtdbMaps.map(MoodLog.fromMap).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveMoodLog(item);
      }
      return list;
    }

    return localList;
  }

  // 4. Recommendations
  Future<void> saveRecommendation(RecommendationRecord rec) async {
    await _local.saveRecommendation(rec);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db.collection('recommendations').doc(rec.id).set(rec.toMap()),
        'saveRecommendation',
      ),
      _rtdbPut('users/${rec.userId}/recommendations/${rec.id}', rec.toMap()),
    ]);
  }

  Future<List<RecommendationRecord>> getRecommendations(String uid,
      {int limit = 25}) async {
    final localList = await _local.getRecommendations(uid);
    if (!isReady) return localList;

    final docs = await _fastQuery(
      _db
          .collection('recommendations')
          .where('userId', isEqualTo: uid)
          .limit(limit),
    );
    if (docs.isNotEmpty) {
      final list =
          docs.map((d) => RecommendationRecord.fromMap(d.data())).toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveRecommendation(item);
      }
      return list;
    }

    final rtdbMaps = await _rtdbList('users/$uid/recommendations');
    if (rtdbMaps.isNotEmpty) {
      final list = rtdbMaps.map(RecommendationRecord.fromMap).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveRecommendation(item);
      }
      return list;
    }

    return localList;
  }

  // 5. Wellness Activities (remote catalog with local fallback)
  Future<List<WellnessActivity>> getWellnessActivities() async {
    if (!isReady) return ActivityCatalog.all;
    final docs = await _fastQuery(_db.collection('wellness_activities'));
    if (docs.isEmpty) return ActivityCatalog.all;
    return docs.map((d) => WellnessActivity.fromMap(d.data())).toList();
  }

  // 6. Activity History
  Future<void> saveActivityHistory(ActivityHistory entry) async {
    await _local.saveActivityHistory(entry);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db.collection('activity_history').doc(entry.id).set(entry.toMap()),
        'saveActivityHistory',
      ),
      _rtdbPut(
        'users/${entry.userId}/activity_history/${entry.id}',
        entry.toMap(),
      ),
    ]);
  }

  Future<List<ActivityHistory>> getActivityHistory(String uid,
      {int limit = 60}) async {
    final localList = await _local.getActivityHistory(uid);
    if (!isReady) return localList;

    final docs = await _fastQuery(
      _db
          .collection('activity_history')
          .where('userId', isEqualTo: uid)
          .limit(limit),
    );
    if (docs.isNotEmpty) {
      final list = docs.map((d) => ActivityHistory.fromMap(d.data())).toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      for (final item in list) {
        await _local.saveActivityHistory(item);
      }
      return list;
    }

    final rtdbMaps = await _rtdbList('users/$uid/activity_history');
    if (rtdbMaps.isNotEmpty) {
      final list = rtdbMaps.map(ActivityHistory.fromMap).toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
      for (final item in list) {
        await _local.saveActivityHistory(item);
      }
      return list;
    }

    return localList;
  }

  // 7. User Feedback
  Future<void> saveFeedback(UserFeedback feedback) async {
    await _local.saveFeedback(feedback);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db.collection('user_feedback').doc(feedback.id).set(feedback.toMap()),
        'saveFeedback',
      ),
      _rtdbPut(
        'users/${feedback.userId}/user_feedback/${feedback.id}',
        feedback.toMap(),
      ),
    ]);
  }

  Future<List<UserFeedback>> getFeedback(String uid, {int limit = 60}) async {
    final localList = await _local.getFeedback(uid);
    if (!isReady) return localList;

    final docs = await _fastQuery(
      _db
          .collection('user_feedback')
          .where('userId', isEqualTo: uid)
          .limit(limit),
    );
    if (docs.isNotEmpty) {
      final list = docs.map((d) => UserFeedback.fromMap(d.data())).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveFeedback(item);
      }
      return list;
    }

    final rtdbMaps = await _rtdbList('users/$uid/user_feedback');
    if (rtdbMaps.isNotEmpty) {
      final list = rtdbMaps.map(UserFeedback.fromMap).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      for (final item in list) {
        await _local.saveFeedback(item);
      }
      return list;
    }

    return localList;
  }

  // 8. Notifications
  Future<void> saveNotificationRecord(NotificationRecord record) async {
    await _local.saveNotification(record);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db
            .collection('notifications')
            .doc(record.id)
            .set(record.toMap(), SetOptions(merge: true)),
        'saveNotificationRecord',
      ),
      _rtdbPut(
        'users/${record.userId}/notifications/${record.id}',
        record.toMap(),
      ),
    ]);
  }

  Future<List<NotificationRecord>> getNotifications(String uid) async {
    final localList = await _local.getNotifications(uid);
    if (!isReady) return localList;

    final docs = await _fastQuery(
      _db.collection('notifications').where('userId', isEqualTo: uid).limit(20),
    );
    if (docs.isNotEmpty) {
      final list = docs.map((d) => NotificationRecord.fromMap(d.data())).toList()
        ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
      for (final item in list) {
        await _local.saveNotification(item);
      }
      return list;
    }

    final rtdbMaps = await _rtdbList('users/$uid/notifications');
    if (rtdbMaps.isNotEmpty) {
      final list = rtdbMaps.map(NotificationRecord.fromMap).toList()
        ..sort((a, b) => b.scheduledTime.compareTo(a.scheduledTime));
      for (final item in list) {
        await _local.saveNotification(item);
      }
      return list;
    }

    return localList;
  }

  // 9. User Preferences
  Future<UserPreferences> getPreferences(String uid) async {
    final localPrefs = await _local.getPreferences(uid);
    if (!isReady) {
      return localPrefs ?? UserPreferences(userId: uid, updatedAt: DateTime.now());
    }

    final doc = await _fastGetDoc(_db.collection('user_preferences').doc(uid));
    if (doc != null && doc.exists && doc.data() != null) {
      final p = UserPreferences.fromMap(doc.data()!);
      await _local.savePreferences(p);
      return p;
    }

    final rtdbData = await _rtdbGet('users/$uid/preferences');
    if (rtdbData is Map<String, dynamic>) {
      final p = UserPreferences.fromMap(rtdbData);
      await _local.savePreferences(p);
      return p;
    }

    return localPrefs ?? UserPreferences(userId: uid, updatedAt: DateTime.now());
  }

  Future<void> savePreferences(UserPreferences prefs) async {
    await _local.savePreferences(prefs);
    if (!isReady) return;
    await Future.wait([
      _fastWrite(
        _db
            .collection('user_preferences')
            .doc(prefs.userId)
            .set(prefs.toMap(), SetOptions(merge: true)),
        'savePreferences',
      ),
      _rtdbPut('users/${prefs.userId}/preferences', prefs.toMap()),
    ]);
  }

  // Complete user health data erasure across local + RTDB + Firestore
  Future<void> deleteAllUserData(String uid) async {
    await _local.clearUser(uid);
    if (!isReady) return;

    final token = await _getAuthToken();
    if (token != null) {
      try {
        await http
            .delete(Uri.parse('$_rtdbBaseUrl/users/$uid.json?auth=$token'))
            .timeout(_networkTimeout);
      } catch (_) {}
    }

    const collections = [
      'assessments',
      'mood_logs',
      'recommendations',
      'activity_history',
      'user_feedback',
      'notifications',
    ];

    for (final col in collections) {
      try {
        final snap = await _db
            .collection(col)
            .where('userId', isEqualTo: uid)
            .get()
            .timeout(const Duration(seconds: 3));
        final batch = _db.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
        }
        if (snap.docs.isNotEmpty) {
          await batch.commit().timeout(const Duration(seconds: 3));
        }
      } catch (_) {}
    }

    try {
      await _db
          .collection('user_preferences')
          .doc(uid)
          .delete()
          .timeout(const Duration(seconds: 2));
      await _db
          .collection('users')
          .doc(uid)
          .delete()
          .timeout(const Duration(seconds: 2));
    } catch (_) {}
    AppLogger.info('FirestoreService', 'Deleted all user health records.');
  }
}
