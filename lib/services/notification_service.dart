import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../core/utils/app_logger.dart';
import '../models/user_preferences.dart';
import '../models/wellness_activity.dart';

/// Privacy-safe local notification manager.
/// Resolves local device timezone offset so reminders fire on time, and uses
/// neutral wording so lock screens never expose sensitive health labels.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int _dailyAssessmentId = 101;
  static const int _moodCheckinId = 102;
  static const int _breathingId = 103;
  static const int _meditationId = 104;
  static const int _activityId = 105;
  static const int _activitySecondSlotId = 107;
  static const int _reassessmentId = 106;

  Future<void> initialize() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    _configureLocalTimezone();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
    _initialized = true;
    AppLogger.info('NotificationService', 'Local notifications initialized.');
  }

  void _configureLocalTimezone() {
    final offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
    // Prefer Asia/Kolkata for +05:30 or match any location matching device offset.
    if (offsetMs == const Duration(hours: 5, minutes: 30).inMilliseconds &&
        tz.timeZoneDatabase.locations.containsKey('Asia/Kolkata')) {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      return;
    }
    for (final loc in tz.timeZoneDatabase.locations.values) {
      if (loc.currentTimeZone.offset == offsetMs) {
        tz.setLocalLocation(loc);
        return;
      }
    }
  }

  Future<bool> requestPermissions() async {
    await initialize();
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await androidImpl?.requestNotificationsPermission();
    try {
      await androidImpl?.requestExactAlarmsPermission();
    } catch (_) {}
    return granted ?? true;
  }

  Future<void> syncSchedule(UserPreferences prefs) async {
    await initialize();
    await _plugin.cancelAll();

    if (!prefs.notificationsEnabled) {
      AppLogger.info('NotificationService', 'Notifications paused by user.');
      return;
    }

    // All messages intentionally use neutral, privacy-safe language on lock screens.
    await _scheduleDaily(
      id: _dailyAssessmentId,
      hour: prefs.dailyAssessmentHour,
      minute: prefs.dailyAssessmentMinute,
      title: 'MOTHERMIND',
      body: 'Take a gentle minute for your daily check-in.',
    );

    if (prefs.moodCheckinEnabled) {
      await _scheduleDaily(
        id: _moodCheckinId,
        hour: prefs.moodCheckinHour,
        minute: prefs.moodCheckinMinute,
        title: 'MOTHERMIND',
        body: 'How are you feeling today? Log a quick mood reflection.',
      );
    }

    if (prefs.breathingReminderEnabled) {
      await _scheduleDaily(
        id: _breathingId,
        hour: prefs.breathingHour,
        minute: prefs.breathingMinute,
        title: 'MOTHERMIND',
        body: 'Time for 3 minutes of calm breathing.',
      );
    }

    if (prefs.meditationReminderEnabled) {
      await _scheduleDaily(
        id: _meditationId,
        hour: prefs.meditationHour,
        minute: prefs.meditationMinute,
        title: 'MOTHERMIND',
        body: 'Your quiet 5-minute meditation pause is ready.',
      );
    }

    if (prefs.activityReminderFrequency != 'off') {
      await _scheduleDaily(
        id: _activityId,
        hour: prefs.activityReminderHour,
        minute: prefs.activityReminderMinute,
        title: 'MOTHERMIND',
        body: 'Time for your scheduled wellness activity.',
      );
      if (prefs.activityReminderFrequency == 'twice_daily') {
        final secondHour = (prefs.activityReminderHour + 5) % 24;
        await _scheduleDaily(
          id: _activitySecondSlotId,
          hour: secondHour,
          minute: prefs.activityReminderMinute,
          title: 'MOTHERMIND',
          body: 'A gentle second wellness pause is ready for you.',
        );
      }
    }

    // Weekly or bi-weekly reassessment reminder
    final nextReassessment = tz.TZDateTime.now(tz.local)
        .add(Duration(days: prefs.reassessmentIntervalDays));
    await _zonedScheduleExactOrInexact(
      id: _reassessmentId,
      title: 'MOTHERMIND',
      body: 'Time for your periodic reflection when you feel ready.',
      scheduled: nextReassessment,
    );
  }

  /// Schedules a dedicated on-time reminder for a specific wellness activity.
  Future<DateTime> scheduleActivityReminder({
    required WellnessActivity activity,
    required int hour,
    required int minute,
  }) async {
    await requestPermissions();
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final notifId = 200 + (activity.id.hashCode.abs() % 700);
    await _zonedScheduleExactOrInexact(
      id: notifId,
      title: 'MOTHERMIND',
      body: 'Time for your ${activity.durationMinutes}-minute wellness pause.',
      scheduled: scheduled,
    );
    return scheduled;
  }

  Future<void> sendTestReminder() async {
    await initialize();
    await _plugin.show(
      999,
      'MOTHERMIND',
      'Gentle reminder preview — your privacy stays protected.',
      _notificationDetails(),
    );
  }

  Future<void> cancelAll() async {
    if (!_initialized) return;
    await _plugin.cancelAll();
  }

  Future<void> _scheduleDaily({
    required int id,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _zonedScheduleExactOrInexact(
      id: id,
      title: title,
      body: body,
      scheduled: scheduled,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _zonedScheduleExactOrInexact({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduled,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    } catch (_) {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduled,
        _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
      );
    }
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'mothermind_gentle_reminders',
        'Gentle Wellness Reminders',
        channelDescription:
            'Privacy-safe daily check-ins and calm wellness reminders.',
        importance: Importance.high,
        priority: Priority.high,
        visibility: NotificationVisibility.private,
      ),
    );
  }
}
