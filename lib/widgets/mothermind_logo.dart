import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class MotherMindLogo extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const MotherMindLogo({
    super.key,
    this.size = 88,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryPurple.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.28),
            child: Image.asset(
              'assets/images/mothermind_logo.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.heroGradient,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
            ),
          ),
        ),
        if (showWordmark) ...[
          const SizedBox(height: 16),
          Text(
            'MOTHERMIND',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  letterSpacing: 1.8,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textColor,
                ),
          ),
        ],
      ],
    );
  }
}
