import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class MoodOption {
  final int score;
  final String label;
  final IconData icon;

  const MoodOption(this.score, this.label, this.icon);
}

class MoodSelector extends StatelessWidget {
  final int? selectedScore;
  final ValueChanged<MoodOption> onSelected;

  const MoodSelector({
    super.key,
    this.selectedScore,
    required this.onSelected,
  });

  static const List<MoodOption> options = [
    MoodOption(5, 'Calm & Bright', Icons.wb_sunny_outlined),
    MoodOption(4, 'Steady', Icons.sentiment_satisfied_alt_rounded),
    MoodOption(3, 'Mildly Tired', Icons.cloud_queue_rounded),
    MoodOption(2, 'Low', Icons.sentiment_dissatisfied_rounded),
    MoodOption(1, 'Overwhelmed', Icons.water_drop_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((opt) {
        final selected = selectedScore == opt.score;
        return ChoiceChip(
          selected: selected,
          visualDensity: VisualDensity.compact,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                opt.icon,
                size: 16,
                color: selected ? Colors.white : AppColors.primaryPurple,
              ),
              const SizedBox(width: 5),
              Text(opt.label),
            ],
          ),
          selectedColor: AppColors.primaryPurple,
          backgroundColor: AppColors.lightLavender.withValues(alpha: 0.45),
          labelStyle: TextStyle(
            color: selected ? Colors.white : AppColors.textColor,
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: selected ? AppColors.primaryPurple : AppColors.lavender,
            ),
          ),
          onSelected: (_) => onSelected(opt),
        );
      }).toList(),
    );
  }
}
