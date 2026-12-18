import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_colors.dart';

/// Displays only a compact clickable (!) icon; full notice text appears
/// strictly when the user clicks the (!) icon.
class DisclaimerBanner extends StatelessWidget {
  final String? text;
  final bool compact;

  const DisclaimerBanner({super.key, this.text, this.compact = true});

  void _showInfoDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.error_outline_rounded, color: AppColors.primaryPurple),
            SizedBox(width: 8),
            Expanded(child: Text('Important Wellness Notice')),
          ],
        ),
        content: Text(
          text ?? AppConstants.medicalDisclaimer,
          style: const TextStyle(height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: Tooltip(
        message: 'Important Wellness Notice',
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showInfoDialog(context),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.lightLavender.withValues(alpha: 0.7),
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.lavender),
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppColors.primaryPurple,
              size: 22,
            ),
          ),
        ),
      ),
    );
  }
}
