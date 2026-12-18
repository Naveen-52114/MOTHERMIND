import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../models/wellness_activity.dart';
import '../../state/app_state.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/primary_button.dart';

class ActivityPlayerScreen extends StatefulWidget {
  final WellnessActivity activity;

  const ActivityPlayerScreen({super.key, required this.activity});

  @override
  State<ActivityPlayerScreen> createState() => _ActivityPlayerScreenState();
}

class _ActivityPlayerScreenState extends State<ActivityPlayerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathController;
  final TextEditingController _journalController = TextEditingController();
  Timer? _timer;

  final Set<int> _completedSteps = {};
  late int _remainingSeconds;
  late int _totalSeconds;
  bool _running = false;
  DateTime? _startedAt;
  String _breathPhase = 'Press Start to Begin';

  @override
  void initState() {
    super.initState();
    _totalSeconds = widget.activity.durationMinutes * 60;
    _remainingSeconds = _totalSeconds;

    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..addListener(() {
        if (!_running) return;
        final v = _breathController.value;
        final nextPhase = v < 0.4
            ? 'Breathe In Gently...'
            : (v < 0.65 ? 'Hold Softly...' : 'Breathe Out Slowly...');
        if (nextPhase != _breathPhase) {
          setState(() => _breathPhase = nextPhase);
        }
      });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    _journalController.dispose();
    super.dispose();
  }

  void _start() {
    if (_running) return;
    _startedAt ??= DateTime.now();
    setState(() {
      _running = true;
      _breathPhase = 'Breathe In Gently...';
    });
    _breathController.repeat();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingSeconds <= 1) {
        t.cancel();
        _stop();
        _showFeedbackSheet();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stop() {
    _timer?.cancel();
    _breathController.stop();
    setState(() {
      _running = false;
      _breathPhase = 'Paused';
    });
  }

  Future<void> _showFeedbackSheet() async {
    int rating = 4;
    int moodAfter = 4;
    final noteCtrl = TextEditingController();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'How did this feel?',
                  style: Theme.of(ctx).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your feedback helps MOTHERMIND adapt future wellness recommendations.',
                ),
                const SizedBox(height: 16),
                Text('Helpfulness: $rating / 5'),
                Slider(
                  value: rating.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: AppColors.primaryPurple,
                  onChanged: (v) => setModalState(() => rating = v.round()),
                ),
                Text('Mood right now: $moodAfter / 5'),
                Slider(
                  value: moodAfter.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  activeColor: AppColors.secondaryViolet,
                  onChanged: (v) => setModalState(() => moodAfter = v.round()),
                ),
                TextField(
                  controller: noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Optional reflection note',
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Save Completion & Feedback',
                  onPressed: () => Navigator.of(ctx).pop(true),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      final appState = context.read<AppState>();
      final elapsed = (_totalSeconds - _remainingSeconds).clamp(10, _totalSeconds);
      await appState.recordActivityCompletion(
        activity: widget.activity,
        durationSeconds: elapsed,
        startedAt: _startedAt ?? DateTime.now(),
        helpfulRating: rating,
        moodAfter: moodAfter,
        comment: noteCtrl.text.trim().isNotEmpty
            ? noteCtrl.text.trim()
            : _journalController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Activity recorded and recommendations refreshed.'),
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final act = widget.activity;
    final profile = context.watch<AppState>().profile;
    final showBreathAnimation = act.category == ActivityCategory.breathing ||
        act.category == ActivityCategory.meditation ||
        act.category == ActivityCategory.relaxation ||
        act.category == ActivityCategory.music ||
        act.category == ActivityCategory.rest;

    return Scaffold(
      appBar: AppBar(
        title: Text(act.title),
        actions: [
          IconButton(
            tooltip: 'Remind Me On Time',
            onPressed: () async {
              final now = TimeOfDay.now();
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: (now.hour + 1) % 24,
                  minute: now.minute,
                ),
              );
              if (picked == null || !context.mounted) return;
              await context.read<AppState>().scheduleSingleActivityReminder(
                    activity: act,
                    hour: picked.hour,
                    minute: picked.minute,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Reminder set for ${picked.format(context)}',
                    ),
                  ),
                );
              }
            },
            icon: const Icon(Icons.alarm_add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: ResponsiveContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (act.requiresMedicalClearance)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: AppColors.lightLavender,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Medical Safety Reminder: Stop immediately if you feel pain, dizziness, bleeding, or shortness of breath.',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                GradientCard(
                  child: Column(
                    children: [
                      if (showBreathAnimation) ...[
                        AnimatedBuilder(
                          animation: _breathController,
                          builder: (_, __) {
                            final v = _breathController.value;
                            final scale = v < 0.4
                                ? 0.75 + (v / 0.4) * 0.35
                                : (v < 0.65
                                    ? 1.1
                                    : 1.1 - ((v - 0.65) / 0.35) * 0.35);
                            return Transform.scale(
                              scale: _running ? scale : 0.85,
                              child: Container(
                                width: 150,
                                height: 150,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppColors.heroGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.lavender
                                          .withValues(alpha: 0.6),
                                      blurRadius: 28,
                                      spreadRadius: 6,
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: Text(
                                    _formatTime(_remainingSeconds),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _breathPhase,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.primaryPurple),
                        ),
                      ] else ...[
                        Text(
                          _formatTime(_remainingSeconds),
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(color: AppColors.primaryPurple),
                        ),
                        const SizedBox(height: 8),
                        Text(act.category.label),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: PrimaryButton(
                              label: _running ? 'Pause' : 'Start',
                              icon: _running
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              onPressed: _running ? _stop : _start,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _stop();
                                _showFeedbackSheet();
                              },
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Finish'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GradientCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guided Steps (${_completedSteps.length}/${act.instructions.length})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap any step to mark it complete as you go.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      ...act.instructions.asMap().entries.map(
                            (e) {
                              final done = _completedSteps.contains(e.key);
                              return InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () {
                                  setState(() {
                                    if (done) {
                                      _completedSteps.remove(e.key);
                                    } else {
                                      _completedSteps.add(e.key);
                                    }
                                  });
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                    horizontal: 4,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      CircleAvatar(
                                        radius: 13,
                                        backgroundColor: done
                                            ? AppColors.primaryPurple
                                            : AppColors.lightLavender,
                                        child: done
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 15,
                                                color: Colors.white,
                                              )
                                            : Text(
                                                '${e.key + 1}',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color:
                                                      AppColors.primaryPurple,
                                                ),
                                              ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          e.value,
                                          style: TextStyle(
                                            decoration: done
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: done
                                                ? AppColors.textMuted
                                                : AppColors.textColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                    ],
                  ),
                ),
                if (act.category == ActivityCategory.journaling) ...[
                  const SizedBox(height: 16),
                  GradientCard(
                    child: TextField(
                      controller: _journalController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Private Reflection Space',
                        hintText:
                            'Write freely here. When you tap Finish, your reflection is stored securely in your private feedback log.',
                      ),
                    ),
                  ),
                ],
                if (act.category == ActivityCategory.social) ...[
                  const SizedBox(height: 16),
                  if (profile?.trustedContactPhone.isNotEmpty ?? false) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final uri = Uri(
                                scheme: 'tel',
                                path: profile!.trustedContactPhone,
                              );
                              await launchUrl(uri);
                            },
                            icon: const Icon(Icons.call_rounded),
                            label: Text(
                              'Call ${(profile?.trustedContactName.isEmpty ?? true) ? "Contact" : profile!.trustedContactName}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final uri = Uri(
                                scheme: 'sms',
                                path: profile!.trustedContactPhone,
                                queryParameters: const {
                                  'body':
                                      'Hi, today feels a bit heavy. Could we talk for a few minutes or could you help me with one small task?',
                                },
                              );
                              await launchUrl(uri);
                            },
                            icon: const Icon(Icons.sms_outlined),
                            label: const Text('Send Text'),
                          ),
                        ),
                      ],
                    ),
                  ] else
                    GradientCard(
                      child: Row(
                        children: const [
                          Icon(
                            Icons.person_add_alt_1_outlined,
                            color: AppColors.primaryPurple,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Tip: Add a Trusted Contact name & number in Profile → Edit Profile for one-tap calling or texting here.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
