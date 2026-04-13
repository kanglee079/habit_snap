import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/spark.dart';

/// Spark 角色展示小组件
/// 根据 Spark 的阶段（stage）和心情（mood）显示不同的外观
class SparkCharacter extends StatelessWidget {
  /// Spark 数据模型
  final Spark spark;

  /// 角色尺寸，默认 80
  final double size;

  /// 点击回调
  final VoidCallback? onTap;

  const SparkCharacter({
    super.key,
    required this.spark,
    this.size = 80,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSparkAvatar(),
          // 显示昵称（如果有）
          if (spark.nickname != null) ...[
            const SizedBox(height: 4),
            Text(
              spark.nickname!,
              style: TextStyle(
                fontSize: size * 0.14,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 构建 Spark 头像
  Widget _buildSparkAvatar() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: _stageGradient(),
        boxShadow: [
          BoxShadow(
            color: _stageColor().withValues(alpha: 0.4),
            blurRadius: size * 0.2,
            spreadRadius: size * 0.05,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 背景光晕
          Container(
            width: size * 0.9,
            height: size * 0.9,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          // 阶段表情图标
          Text(
            _stageEmoji(),
            style: TextStyle(fontSize: size * 0.5),
          ),
          // 心情指示器
          Positioned(
            top: size * 0.05,
            right: size * 0.05,
            child: Container(
              width: size * 0.22,
              height: size * 0.22,
              decoration: BoxDecoration(
                color: _moodColor(),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  _moodEmoji(),
                  style: TextStyle(fontSize: size * 0.12),
                ),
              ),
            ),
          ),
          // 等级徽章
          Positioned(
            bottom: 0,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: size * 0.12,
                vertical: size * 0.04,
              ),
              decoration: BoxDecoration(
                color: _stageColor(),
                borderRadius: BorderRadius.circular(size * 0.2),
              ),
              child: Text(
                'Lv.${spark.level}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: size * 0.12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 根据阶段获取表情图标
  String _stageEmoji() {
    return switch (spark.sparkStage) {
      1 => '🥚',
      2 => '🐣',
      3 => '🐥',
      4 => '🦅',
      5 => '🌟',
      _ => '🥚',
    };
  }

  /// 根据阶段获取主题颜色
  Color _stageColor() {
    return switch (spark.sparkStage) {
      1 => const Color(0xFFB0BEC5), // 蛋 - 灰色
      2 => const Color(0xFFFFB74D), // 幼体 - 橙色
      3 => const Color(0xFF4FC3F7), // 少年期 - 天蓝色
      4 => const Color(0xFF81C784), // 成年期 - 绿色
      5 => const Color(0xFFFFD54F), // 传说 - 金色
      _ => const Color(0xFFB0BEC5),
    };
  }

  /// 根据阶段获取渐变背景
  LinearGradient _stageGradient() {
    final base = _stageColor();
    return switch (spark.sparkStage) {
      1 => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, base.withValues(alpha: 0.7)]),
      2 => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFFFFE082), base]),
      3 => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF81D4FA), base]),
      4 => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFFA5D6A7), base]),
      5 => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, const Color(0xFFFFD700), base]),
      _ => LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, base.withValues(alpha: 0.7)]),
    };
  }

  /// 根据心情获取表情图标
  String _moodEmoji() {
    return switch (spark.mood) {
      'excited' => '🤩',
      'happy' => '😊',
      'neutral' => '😐',
      'sad' => '😢',
      'hungry' => '🍽️',
      _ => '😊',
    };
  }

  /// 根据心情获取背景颜色
  Color _moodColor() {
    return switch (spark.mood) {
      'excited' => const Color(0xFFFF7043),
      'happy' => const Color(0xFF66BB6A),
      'neutral' => const Color(0xFFFFCA28),
      'sad' => const Color(0xFF5C6BC0),
      'hungry' => const Color(0xFFEF5350),
      _ => const Color(0xFF66BB6A),
    };
  }
}
