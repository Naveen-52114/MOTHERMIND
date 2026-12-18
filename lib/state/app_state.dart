import 'dart:async';
import 'package:flutter/foundation.dart';
import '../agents/assessment_agent.dart';
import '../agents/feedback_agent.dart';
import '../agents/monitoring_agent.dart';
import '../agents/recommendation_agent.dart';
import '../agents/safety_agent.dart';
import '../core/constants/activity_catalog.dart';
import '../core/constants/assessment_instruments.dart';
import '../core/utils/app_logger.dart';
import '../models/assessment_model.dart';
import '../models/mood_log.dart';
import '../models/recommendation_model.dart';
import '../models/user_feedback.dart';
import '../models/user_preferences.dart';
import '../models/user_profile.dart';
import '../models/wellness_activity.dart';
import '../services/auth_service.dart';
import '../services/connectivity_service.dart';
import '../services/firestore_service.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  final AuthService authService;
  final FirestoreService firestoreService;
  final ConnectivityService connectivityService;

  final AssessmentAgent assessmentAgent = const AssessmentAgent();
  final SafetyAgent safetyAgent = const SafetyAgent();
  final RecommendationAgent recommendationAgent = const RecommendationAgent();
  final MonitoringAgent monitoringAgent = const MonitoringAgent();
  final FeedbackAgent feedbackAgent = const FeedbackAgent();

  StreamSubscription<bool>? _connectivitySub;

  bool isOnline = true;
  bool isLoading = false;
  String? errorMessage;

  String? currentUid;
  String? currentUserEmail;
  String? currentDisplayName;

  UserProfile? profile;
  UserPreferences? preferences;
  List<AssessmentRecord> assessments = [];
  List<MoodLog> moodLogs = [];
  List<RecommendationRecord> recommendations = [];
  List<WellnessActivity> wellnessActivities = ActivityCatalog.all;
  List<ActivityHistory> activityHistory = [];
  List<UserFeedback> feedbackList = [];
  List<NotificationRecord> notifications = [];

  AppState({
    required this.authService,
    required this.firestoreService,
    required this.connectivityService,
  });

  Future<void> initialize() async {
    isOnline = await connectivityService.checkOnline();
    _connectivitySub = connectivityService.onlineStream.listen((online) {
      isOnline = online;
      notifyListeners();
    });

    final user = authService.currentUser;
    if (user != null) {
      currentUid = user.uid;
      currentUserEmail = user.email;
      currentDisplayName = user.displayName;
      await loadUserData();
    }
  }

  Future<bool> signInWithGoogle() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final user = await authService.signInWithGoogle();
      currentUid = user.uid;
      currentUserEmail = user.email;
      currentDisplayName = user.displayName;
      await loadUserData();
      isLoading = false;
      notifyListeners();
      return profile != null && profile!.consentAccepted;
    } catch (e) {
      errorMessage = e.toString();
      isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadUserData() async {
    final uid = currentUid;
    if (uid == null) return;
    isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait<dynamic>([
        firestoreService.getUserProfile(uid),
        firestoreService.getPreferences(uid),
        firestoreService.getAssessments(uid),
        firestoreService.getMoodLogs(uid),
        firestoreService.getRecommendations(uid),
        firestoreService.getWellnessActivities(),
        firestoreService.getActivityHistory(uid),
        firestoreService.getFeedback(uid),
        firestoreService.getNotifications(uid),
      ]);
      profile = results[0] as UserProfile?;
      preferences = results[1] as UserPreferences?;
      assessments = results[2] as List<AssessmentRecord>;
      moodLogs = results[3] as List<MoodLog>;
      recommendations = results[4] as List<RecommendationRecord>;
      wellnessActivities = results[5] as List<WellnessActivity>;
      activityHistory = results[6] as List<ActivityHistory>;
      feedbackList = results[7] as List<UserFeedback>;
      notifications = results[8] as List<NotificationRecord>;
    } catch (e) {
      AppLogger.warn('AppState', 'Failed loading full user dataset.');
      errorMessage = 'Some records could not refresh right now.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveProfile(
    UserProfile updated, {
    UserPreferences? updatedPreferences,
  }) async {
    isLoading = true;
    notifyListeners();
    try {
      final prefsToSave = updatedPreferences ??
          preferences ??
          UserPreferences(userId: updated.uid, updatedAt: DateTime.now());
      profile = updated;
      preferences = prefsToSave;
      await Future.wait([
        firestoreService.saveUserProfile(updated),
        firestoreService.savePreferences(prefsToSave),
      ]);
      if (assessments.isNotEmpty) {
        final latest = assessments.first;
        final safety = safetyAgent.evaluateAssessment(
          type: latest.type,
          responses: latest.responses,
          totalScore: latest.totalScore,
          maxScore: latest.maxScore,
        );
        final refreshedRec = recommendationAgent.generate(
          recommendationId: 'rec_${DateTime.now().millisecondsSinceEpoch}',
          profile: updated,
          latestAssessment: latest,
          safetyDecision: safety,
          previousHistory: assessments,
          feedbackList: feedbackList,
          activityHistory: activityHistory,
          feedbackAgent: feedbackAgent,
        );
        recommendations = [refreshedRec.record, ...recommendations];
        unawaited(firestoreService.saveRecommendation(refreshedRec.record));
      }
      unawaited(
        NotificationService.instance
            .syncSchedule(prefsToSave)
            .timeout(const Duration(seconds: 2), onTimeout: () {})
            .catchError((_) {}),
      );
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Complete voluntary cycle:
  /// Assessment -> Scoring -> Safety Check -> Recommendation -> Persist
  Future<RecommendationResult> submitAssessment({
    required AssessmentType type,
    required Map<String, int> responses,
  }) async {
    final uid = currentUid!;
    final assessmentId = 'asmt_${DateTime.now().millisecondsSinceEpoch}';
    final record = assessmentAgent.evaluate(
      id: assessmentId,
      userId: uid,
      type: type,
      responses: responses,
      safetyAgent: safetyAgent,
      previousHistory: assessments,
    );

    final safetyDecision = safetyAgent.evaluateAssessment(
      type: type,
      responses: responses,
      totalScore: record.totalScore,
      maxScore: record.maxScore,
      previousHistory: assessments,
    );

    final recResult = recommendationAgent.generate(
      recommendationId: 'rec_${DateTime.now().millisecondsSinceEpoch}',
      profile: profile!,
      latestAssessment: record,
      safetyDecision: safetyDecision,
      previousHistory: assessments,
      feedbackList: feedbackList,
      activityHistory: activityHistory,
      feedbackAgent: feedbackAgent,
    );

    assessments = [record, ...assessments];
    recommendations = [recResult.record, ...recommendations];
    notifyListeners();

    final todayKey = record.dayKey;
    final hasTodayMood = moodLogs.any((m) => m.dayKey == todayKey);
    final bool shouldAutoLogMood = type == AssessmentType.dailyMood ||
        (!hasTodayMood &&
            (type == AssessmentType.initialEpds ||
                type == AssessmentType.periodicEpds ||
                type == AssessmentType.emotionalWellbeing));

    await Future.wait([
      firestoreService.saveAssessment(record),
      firestoreService.saveRecommendation(recResult.record),
      if (shouldAutoLogMood)
        () {
          final int moodScore;
          final int energy;
          if (type == AssessmentType.dailyMood) {
            moodScore = (5 - (responses['dm_1'] ?? 1)).clamp(1, 5);
            energy = (5 - (responses['dm_2'] ?? 1)).clamp(1, 5);
          } else {
            // Map assessment distress ratio (0..1) into self-reported mood (1..5)
            moodScore = (5 - (record.normalizedRatio * 4).round()).clamp(1, 5);
            energy = 3;
          }
          return logQuickMood(
            moodScore: moodScore,
            moodLabel: _moodLabelFor(moodScore),
            energyLevel: energy,
            sleepHours: 6.0,
          );
        }(),
    ]);

    return recResult;
  }

  Future<void> logQuickMood({
    required int moodScore,
    required String moodLabel,
    int energyLevel = 3,
    double sleepHours = 6.0,
    String note = '',
  }) async {
    final uid = currentUid;
    if (uid == null) return;
    final log = MoodLog(
      id: 'mood_${DateTime.now().millisecondsSinceEpoch}',
      userId: uid,
      moodScore: moodScore,
      moodLabel: moodLabel,
      energyLevel: energyLevel,
      sleepHours: sleepHours,
      note: note,
      createdAt: DateTime.now(),
    );
    moodLogs = [log, ...moodLogs];
    notifyListeners();
    await firestoreService.saveMoodLog(log);
  }

  Future<ActivityHistory> recordActivityCompletion({
    required WellnessActivity activity,
    required int durationSeconds,
    required DateTime startedAt,
    required int helpfulRating,
    required int moodAfter,
    String comment = '',
  }) async {
    final uid = currentUid!;
    final historyId = 'acth_${DateTime.now().millisecondsSinceEpoch}';
    final entry = ActivityHistory(
      id: historyId,
      userId: uid,
      activityId: activity.id,
      activityTitle: activity.title,
      category: activity.category,
      durationSeconds: durationSeconds,
      completed: true,
      startedAt: startedAt,
      completedAt: DateTime.now(),
    );
    final fb = UserFeedback(
      id: 'fb_${DateTime.now().millisecondsSinceEpoch}',
      userId: uid,
      activityId: activity.id,
      historyId: historyId,
      helpfulRating: helpfulRating,
      moodAfter: moodAfter,
      comment: comment,
      createdAt: DateTime.now(),
    );

    activityHistory = [entry, ...activityHistory];
    feedbackList = [fb, ...feedbackList];
    notifyListeners();

    await Future.wait([
      firestoreService.saveActivityHistory(entry),
      firestoreService.saveFeedback(fb),
    ]);

    // Dynamically refresh recommendation ordering when new feedback arrives
    if (assessments.isNotEmpty && profile != null) {
      final latest = assessments.first;
      final safety = safetyAgent.evaluateAssessment(
        type: latest.type,
        responses: latest.responses,
        totalScore: latest.totalScore,
        maxScore: latest.maxScore,
      );
      if (!safety.isUrgent) {
        final updatedRec = recommendationAgent.generate(
          recommendationId: 'rec_${DateTime.now().millisecondsSinceEpoch}',
          profile: profile!,
          latestAssessment: latest,
          safetyDecision: safety,
          previousHistory: assessments,
          feedbackList: feedbackList,
          activityHistory: activityHistory,
          feedbackAgent: feedbackAgent,
        );
        recommendations = [updatedRec.record, ...recommendations];
        notifyListeners();
        await firestoreService.saveRecommendation(updatedRec.record);
      }
    }

    return entry;
  }

  Future<DateTime> scheduleSingleActivityReminder({
    required WellnessActivity activity,
    required int hour,
    required int minute,
  }) async {
    final scheduled = await NotificationService.instance.scheduleActivityReminder(
      activity: activity,
      hour: hour,
      minute: minute,
    );
    if (currentUid != null) {
      final rec = NotificationRecord(
        id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
        userId: currentUid!,
        type: 'activity_${activity.category.id}',
        title: 'Activity reminder: ${activity.title}',
        scheduledTime: scheduled,
        enabled: true,
      );
      notifications = [rec, ...notifications];
      notifyListeners();
      unawaited(firestoreService.saveNotificationRecord(rec));
    }
    return scheduled;
  }

  Future<void> updatePreferences(UserPreferences updated) async {
    preferences = updated;
    notifyListeners();
    await firestoreService.savePreferences(updated);
    unawaited(
      NotificationService.instance
          .syncSchedule(updated)
          .timeout(const Duration(seconds: 2), onTimeout: () {})
          .catchError((_) {}),
    );
    if (currentUid != null) {
      unawaited(
        firestoreService.saveNotificationRecord(
          NotificationRecord(
            id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
            userId: currentUid!,
            type: 'preferences_sync',
            title: 'Gentle wellness schedule updated',
            scheduledTime: DateTime.now(),
            enabled: updated.notificationsEnabled,
          ),
        ),
      );
    }
  }

  MonitoringSummary get monitoringSummary => monitoringAgent.buildWeeklySummary(
        assessments: assessments,
        moodLogs: moodLogs,
        activityHistory: activityHistory,
        reassessmentIntervalDays: preferences?.reassessmentIntervalDays ?? 7,
      );

  List<WellnessActivity> get currentRecommendedActivities {
    final canDoPhysical =
        profile?.physicalRecoveryStatus.allowsPhysicalActivities ?? false;
    if (recommendations.isNotEmpty) {
      final latest = recommendations.first;
      final list = latest.activityIds
          .where((id) => id != 'act_professional_care')
          .map(ActivityCatalog.byId)
          .where((a) => !a.requiresMedicalClearance || canDoPhysical)
          .toList();
      if (list.isNotEmpty) return list;
    }
    return ActivityCatalog.all
        .where((a) => !a.requiresMedicalClearance || canDoPhysical)
        .take(5)
        .toList();
  }

  Future<void> signOut() async {
    await NotificationService.instance.cancelAll();
    await authService.signOut();
    _clearSession();
  }

  Future<void> deleteAccountAndData() async {
    final uid = currentUid;
    if (uid == null) return;
    isLoading = true;
    notifyListeners();
    try {
      await NotificationService.instance.cancelAll();
      await firestoreService.deleteAllUserData(uid);
      await authService.deleteFirebaseAuthUser();
      _clearSession();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _clearSession() {
    currentUid = null;
    currentUserEmail = null;
    currentDisplayName = null;
    profile = null;
    preferences = null;
    assessments = [];
    moodLogs = [];
    recommendations = [];
    activityHistory = [];
    feedbackList = [];
    notifications = [];
    notifyListeners();
  }

  String _moodLabelFor(int score) {
    switch (score) {
      case 5:
        return 'Calm & Bright';
      case 4:
        return 'Steady';
      case 3:
        return 'Mildly Tired';
      case 2:
        return 'Low';
      default:
        return 'Overwhelmed';
    }
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    super.dispose();
  }
}
