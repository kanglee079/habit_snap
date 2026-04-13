import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/theme_ext.dart';

/// 引导页第 4 页：介绍 Spark（虚拟宠物）和 Moments（时刻捕捉）功能。
/// 展示应用的核心特色功能，帮助用户了解 XP、等级、连续天数和时刻记录。
class FeaturesPage extends GetView {
  const FeaturesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final onSurface = context.textHighEmphasis;
    final muted = context.textMediumEmphasis;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppDimens.spacingXl),
          Text(
            'Special Features',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(color: onSurface),
          )
              .animate()
              .fadeIn(duration: 400.ms)
              .slideY(begin: 0.2, end: 0),
          const SizedBox(height: AppDimens.spacingSm),
          Text(
            'Your journey just got more rewarding',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: muted,
            ),
          )
              .animate()
              .fadeIn(delay: 100.ms, duration: 400.ms),
          const SizedBox(height: AppDimens.spacing3xl),

          // Spark feature card
          _buildFeatureCard(
            context: context,
            emoji: '✨',
            title: 'Spark của bạn',
            subtitle: 'Nhân vật tự động phát triển theo thói quen hoàn thành',
            description: 'Complete habits to feed your Spark. Watch it grow from an egg to a legendary companion as you level up!',
            gradientColors: const [Color(0xFFFFD700), Color(0xFFFFA000)],
            delay: 200,
          ),

          const SizedBox(height: AppDimens.spacingLg),

          // Moments feature card
          _buildFeatureCard(
            context: context,
            emoji: '📸',
            title: 'Khoảnh Khắc',
            subtitle: 'Chụp ảnh khoảnh khắc hoàn thành thói quen',
            description: 'Capture special moments when you complete habits. Build your personal gallery of achievements!',
            gradientColors: const [Color(0xFF6B3D30), Color(0xFF8B5A4A)],
            delay: 350,
          ),

          const SizedBox(height: AppDimens.spacingLg),

          // Progress feature card
          _buildFeatureCard(
            context: context,
            emoji: '🎯',
            title: 'Tiến bộ',
            subtitle: 'XP, level, streak với thuật toán tha thứ',
            description: 'Earn XP and level up with every habit. Our forgiving algorithm means missed days don\'t destroy your streak!',
            gradientColors: const [Color(0xFF4A5D4A), Color(0xFF6B7D6B)],
            delay: 500,
          ),
        ],
      ),
    );
  }

  /// 构建单个功能介绍卡片。
  Widget _buildFeatureCard({
    required BuildContext context,
    required String emoji,
    required String title,
    required String subtitle,
    required String description,
    required List<Color> gradientColors,
    required int delay,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimens.spacingLg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusXl),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(AppDimens.radiusMd),
                ),
                child: Center(
                  child: Text(emoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
              const SizedBox(width: AppDimens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.spacingMd),
          Text(
            description,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: delay), duration: 500.ms)
        .slideY(begin: 0.15, end: 0);
  }
}
