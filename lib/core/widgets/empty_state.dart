import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/theme_ext.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? buttonText;
  final VoidCallback? onButtonPressed;

  const EmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.buttonText,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    final high = context.textHighEmphasis;
    final mid = context.textMediumEmphasis;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spacing3xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 40,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppDimens.spacingXl),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: high,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spacingSm),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: mid,
              ),
              textAlign: TextAlign.center,
            ),
            if (buttonText != null && onButtonPressed != null) ...[
              const SizedBox(height: AppDimens.spacingXl),
              ElevatedButton(
                onPressed: onButtonPressed,
                child: Text(buttonText!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PremiumEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onUpgrade;

  const PremiumEmptyState({
    super.key,
    required this.title,
    required this.subtitle,
    this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final high = context.textHighEmphasis;
    final mid = context.textMediumEmphasis;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.spacing3xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primaryLight,
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.workspace_premium,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppDimens.spacingXl),
            Text(
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: high,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimens.spacingSm),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: mid,
              ),
              textAlign: TextAlign.center,
            ),
            if (onUpgrade != null) ...[
              const SizedBox(height: AppDimens.spacingXl),
              ElevatedButton.icon(
                onPressed: onUpgrade,
                icon: const Icon(Icons.lock_open),
                label: const Text('Unlock Premium'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
