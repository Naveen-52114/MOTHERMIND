import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/assessment_instruments.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/responsive.dart';
import '../../state/app_state.dart';
import '../../widgets/gradient_card.dart';
import '../../widgets/primary_button.dart';
import 'assessment_result_screen.dart';

/// Displays one question at a time with multiple-choice answers,
/// progress indicator, and Back/Next navigation buttons.
class AssessmentRunnerScreen extends StatefulWidget {
  final AssessmentType type;
  final bool navigateToShellOnFinish;

  const AssessmentRunnerScreen({
    super.key,
    required this.type,
    this.navigateToShellOnFinish = false,
  });

  @override
  State<AssessmentRunnerScreen> createState() => _AssessmentRunnerScreenState();
}

class _AssessmentRunnerScreenState extends State<AssessmentRunnerScreen> {
  late final List<AssessmentQuestion> _questions;
  final Map<String, int> _responses = {};
  int _index = 0;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _questions = AssessmentInstruments.questionsFor(widget.type);
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      final appState = context.read<AppState>();
      final result = await appState.submitAssessment(
        type: widget.type,
        responses: _responses,
      );
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => AssessmentResultScreen(
            assessment: appState.assessments.first,
            recommendationResult: result,
            navigateToShellOnDone: widget.navigateToShellOnFinish,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not complete assessment: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_index];
    final selectedScore = _responses[question.id];
    final progress = (_index + 1) / _questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.type.title),
      ),
      body: SafeArea(
        child: ResponsiveContainer(
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.horizontalPadding(context),
            vertical: 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Question ${_index + 1} of ${_questions.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryPurple,
                    ),
                  ),
                  Text(
                    '${(progress * 100).round()}%',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: AppColors.lightLavender,
                  valueColor:
                      const AlwaysStoppedAnimation(AppColors.primaryPurple),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: GradientCard(
                      key: ValueKey(question.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            question.prompt,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          if (question.helperNote != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              question.helperNote!,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                          const SizedBox(height: 18),
                          ...question.options.map((opt) {
                            final isSelected = selectedScore == opt.score;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  setState(() {
                                    _responses[question.id] = opt.score;
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 15,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.lightLavender
                                        : AppColors.background,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryPurple
                                          : AppColors.borderSoft,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        isSelected
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.radio_button_off_rounded,
                                        color: isSelected
                                            ? AppColors.primaryPurple
                                            : AppColors.textMuted,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          opt.label,
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: isSelected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: AppColors.textColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (_index > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _submitting
                            ? null
                            : () => setState(() => _index--),
                        child: const Text('Previous'),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      label: _index == _questions.length - 1
                          ? 'Complete Reflection'
                          : 'Next',
                      isLoading: _submitting,
                      onPressed: selectedScore == null
                          ? null
                          : () {
                              if (_index < _questions.length - 1) {
                                setState(() => _index++);
                              } else {
                                _submit();
                              }
                            },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
