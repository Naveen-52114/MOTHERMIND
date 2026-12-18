import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/user_preferences.dart';
import '../../services/notification_service.dart';
import '../../state/app_state.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/primary_button.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late UserPreferences _prefs;

  @override
  void initState() {
    super.initState();
    final appState = context.read<AppState>();
    _prefs = appState.preferences ??
        UserPreferences(
          userId: appState.currentUid ?? '',
          updatedAt: DateTime.now(),
        );
  }

  String _fmt(int hour, int minute) =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  Future<void> _pickTime({
    required int hour,
    required int minute,
    required void Function(TimeOfDay) onPicked,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) {
      setState(() => onPicked(picked));
    }
  }

  Future<void> _save() async {
    await NotificationService.instance.requestPermissions();
    if (!mounted) return;
    await context.read<AppState>().updatePreferences(_prefs);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('On-time privacy-safe reminder schedule saved.'),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preferences')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.lightLavender,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.lock_outline, color: AppColors.primaryPurple),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Lock-screen privacy: Notifications fire at your exact chosen time using neutral phrasing and never display mental health scores or screening labels.',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                GradientCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: _prefs.notificationsEnabled,
                        activeThumbColor: AppColors.primaryPurple,
                        title: const Text('Enable Gentle Reminders'),
                        onChanged: (v) => setState(
                          () => _prefs = _prefs.copyWith(notificationsEnabled: v),
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        title: const Text('Daily Assessment Time'),
                        subtitle: Text(
                          _fmt(
                            _prefs.dailyAssessmentHour,
                            _prefs.dailyAssessmentMinute,
                          ),
                        ),
                        trailing: const Icon(Icons.schedule_rounded),
                        onTap: () => _pickTime(
                          hour: _prefs.dailyAssessmentHour,
                          minute: _prefs.dailyAssessmentMinute,
                          onPicked: (t) => _prefs = _prefs.copyWith(
                            dailyAssessmentHour: t.hour,
                            dailyAssessmentMinute: t.minute,
                          ),
                        ),
                      ),
                      SwitchListTile(
                        value: _prefs.moodCheckinEnabled,
                        activeThumbColor: AppColors.primaryPurple,
                        title: const Text('Mood Check-In Reminder'),
                        subtitle: Text(
                          'Scheduled at ${_fmt(_prefs.moodCheckinHour, _prefs.moodCheckinMinute)} (tap row below to change time)',
                        ),
                        onChanged: (v) => setState(
                          () => _prefs = _prefs.copyWith(moodCheckinEnabled: v),
                        ),
                      ),
                      if (_prefs.moodCheckinEnabled)
                        ListTile(
                          dense: true,
                          title: const Text('Mood Check-In Time'),
                          trailing: Text(
                            _fmt(_prefs.moodCheckinHour, _prefs.moodCheckinMinute),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          onTap: () => _pickTime(
                            hour: _prefs.moodCheckinHour,
                            minute: _prefs.moodCheckinMinute,
                            onPicked: (t) => _prefs = _prefs.copyWith(
                              moodCheckinHour: t.hour,
                              moodCheckinMinute: t.minute,
                            ),
                          ),
                        ),
                      SwitchListTile(
                        value: _prefs.breathingReminderEnabled,
                        activeThumbColor: AppColors.primaryPurple,
                        title: const Text('Breathing Activity Reminder'),
                        subtitle: Text(
                          _fmt(_prefs.breathingHour, _prefs.breathingMinute),
                        ),
                        onChanged: (v) => setState(
                          () => _prefs =
                              _prefs.copyWith(breathingReminderEnabled: v),
                        ),
                      ),
                      if (_prefs.breathingReminderEnabled)
                        ListTile(
                          dense: true,
                          title: const Text('Breathing Reminder Time'),
                          trailing: Text(
                            _fmt(_prefs.breathingHour, _prefs.breathingMinute),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          onTap: () => _pickTime(
                            hour: _prefs.breathingHour,
                            minute: _prefs.breathingMinute,
                            onPicked: (t) => _prefs = _prefs.copyWith(
                              breathingHour: t.hour,
                              breathingMinute: t.minute,
                            ),
                          ),
                        ),
                      SwitchListTile(
                        value: _prefs.meditationReminderEnabled,
                        activeThumbColor: AppColors.primaryPurple,
                        title: const Text('Calm Meditation Reminder'),
                        subtitle: Text(
                          _fmt(_prefs.meditationHour, _prefs.meditationMinute),
                        ),
                        onChanged: (v) => setState(
                          () => _prefs =
                              _prefs.copyWith(meditationReminderEnabled: v),
                        ),
                      ),
                      if (_prefs.meditationReminderEnabled)
                        ListTile(
                          dense: true,
                          title: const Text('Meditation Reminder Time'),
                          trailing: Text(
                            _fmt(_prefs.meditationHour, _prefs.meditationMinute),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryPurple,
                            ),
                          ),
                          onTap: () => _pickTime(
                            hour: _prefs.meditationHour,
                            minute: _prefs.meditationMinute,
                            onPicked: (t) => _prefs = _prefs.copyWith(
                              meditationHour: t.hour,
                              meditationMinute: t.minute,
                            ),
                          ),
                        ),
                      const Divider(),
                      DropdownButtonFormField<String>(
                        initialValue: _prefs.activityReminderFrequency,
                        decoration: const InputDecoration(
                          labelText: 'Wellness Activity Frequency',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'daily', child: Text('Daily')),
                          DropdownMenuItem(
                            value: 'twice_daily',
                            child: Text('Twice Daily'),
                          ),
                          DropdownMenuItem(
                            value: 'every_two_days',
                            child: Text('Every 2 Days'),
                          ),
                          DropdownMenuItem(value: 'off', child: Text('Off')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(
                              () => _prefs = _prefs.copyWith(
                                activityReminderFrequency: v,
                              ),
                            );
                          }
                        },
                      ),
                      if (_prefs.activityReminderFrequency != 'off') ...[
                        const SizedBox(height: 8),
                        ListTile(
                          title: const Text('Wellness Activity Time'),
                          subtitle: Text(
                            _fmt(
                              _prefs.activityReminderHour,
                              _prefs.activityReminderMinute,
                            ),
                          ),
                          trailing: const Icon(Icons.schedule_rounded),
                          onTap: () => _pickTime(
                            hour: _prefs.activityReminderHour,
                            minute: _prefs.activityReminderMinute,
                            onPicked: (t) => _prefs = _prefs.copyWith(
                              activityReminderHour: t.hour,
                              activityReminderMinute: t.minute,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _prefs.reassessmentIntervalDays,
                        decoration: const InputDecoration(
                          labelText: 'Periodic Screening Reminder',
                        ),
                        items: const [
                          DropdownMenuItem(value: 7, child: Text('Every 7 days')),
                          DropdownMenuItem(
                            value: 14,
                            child: Text('Every 14 days'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(
                              () => _prefs = _prefs.copyWith(
                                reassessmentIntervalDays: v,
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () async {
                    await NotificationService.instance.requestPermissions();
                    await NotificationService.instance.sendTestReminder();
                  },
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: const Text('Preview Privacy-Safe Notification'),
                ),
                const SizedBox(height: 14),
                PrimaryButton(
                  label: 'Save Notification Settings',
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
