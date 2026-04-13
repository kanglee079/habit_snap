import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/spark.dart';
import '../../../data/services/database_service.dart';

/// Spark 详情页面
/// 展示 Spark 的等级进度、经验值、阶段和统计信息，支持重命名
class SparkDetailView extends StatefulWidget {
  const SparkDetailView({super.key});

  @override
  State<SparkDetailView> createState() => _SparkDetailViewState();
}

class _SparkDetailViewState extends State<SparkDetailView> {
  late Spark _spark;
  final _nicknameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _spark = DatabaseService.sparkService.getOrCreateSpark();
    _nicknameController.text = _spark.nickname ?? '';
  }

  @override
  Widget build(BuildContext context) {
    _spark = DatabaseService.sparkService.getOrCreateSpark();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: const Text('✨ Spark của bạn'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // 角色展示区
            _buildCharacterSection(context),
            const SizedBox(height: 32),

            // 经验值进度区
            _buildXpSection(context),
            const SizedBox(height: 24),

            // 阶段进度区
            _buildStageSection(context),
            const SizedBox(height: 24),

            // 统计信息区
            _buildStatsSection(context),
            const SizedBox(height: 24),

            // 重命名区
            _buildRenameSection(context),
          ],
        ),
      ),
    );
  }

  /// 构建角色展示区
  Widget _buildCharacterSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.accent.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          // 大尺寸 Spark 角色
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: _stageGradient(_spark.sparkStage),
              boxShadow: [
                BoxShadow(
                  color: _stageColor(_spark.sparkStage).withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                _stageEmoji(_spark.sparkStage),
                style: const TextStyle(fontSize: 70),
              ),
            ),
          ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 16),
          Text(
            _spark.nickname ?? _stageName(_spark.sparkStage),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _stageName(_spark.sparkStage),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: _stageColor(_spark.sparkStage),
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Level ${_spark.level}',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 构建经验值进度区
  Widget _buildXpSection(BuildContext context) {
    final xpProgress = _spark.xpToNextLevel > 0
        ? _spark.currentXp / _spark.xpToNextLevel
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Tiến bộ Level',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const Spacer(),
              Text(
                '${_spark.currentXp}/${_spark.xpToNextLevel} XP',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: xpProgress.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: AppColors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatChip(context, '💰', 'Tổng XP', _spark.totalXp.toString()),
              _buildStatChip(context, '✅', 'Hoàn thành',
                  _spark.totalCompletions.toString()),
              _buildStatChip(context, '🔥', 'Kỷ lục',
                  '${_spark.moodPoints} ngày'),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建统计卡片
  Widget _buildStatChip(BuildContext context, String emoji, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                  fontSize: 11,
                ),
          ),
        ],
      ),
    );
  }

  /// 构建阶段进度区
  Widget _buildStageSection(BuildContext context) {
    final stages = [
      {'emoji': '🥚', 'name': 'Trứng', 'level': '1-4'},
      {'emoji': '🐣', 'name': 'Nở', 'level': '5-9'},
      {'emoji': '🐥', 'name': 'Con non', 'level': '10-19'},
      {'emoji': '🦅', 'name': 'Trưởng thành', 'level': '20-34'},
      {'emoji': '🌟', 'name': 'Huyền thoại', 'level': '35+'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star, color: AppColors.vintageGold, size: 20),
              const SizedBox(width: 8),
              Text(
                'Hành trình phát triển',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: stages.asMap().entries.map((entry) {
              final index = entry.key;
              final stage = entry.value;
              final levelMin = int.parse(stage['level']!.split('-')[0]);
              final isUnlocked = _spark.level >= levelMin ||
                  (stage['level']!.contains('+') &&
                      _spark.level >= 35);
              final isCurrent = _spark.sparkStage == index + 1;
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isUnlocked
                            ? null
                            : Colors.grey.shade300,
                        gradient: isUnlocked && !isCurrent
                            ? LinearGradient(
                                colors: [
                                  _stageColor(index + 1),
                                  _stageColor(index + 1)
                                      .withValues(alpha: 0.7),
                                ],
                              )
                            : isCurrent
                                ? LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.accent,
                                    ],
                                  )
                                : null,
                        border: isCurrent
                            ? Border.all(
                                color: AppColors.primary, width: 3)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          stage['emoji']!,
                          style: TextStyle(
                            fontSize: 24,
                            color: isUnlocked ? null : Colors.grey.shade400,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      stage['name']!,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight:
                            isCurrent ? FontWeight.bold : FontWeight.normal,
                        color: isCurrent
                            ? AppColors.primary
                            : Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// 构建统计信息区
  Widget _buildStatsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        children: [
          _buildInfoRow(
            context,
            '🔢',
            'Level hiện tại',
            _spark.level.toString(),
          ),
          const Divider(height: 24),
          _buildInfoRow(
            context,
            '⭐',
            'Tổng XP',
            _spark.totalXp.toString(),
          ),
          const Divider(height: 24),
          _buildInfoRow(
            context,
            '✅',
            'Tổng hoàn thành',
            _spark.totalCompletions.toString(),
          ),
          const Divider(height: 24),
          _buildInfoRow(
            context,
            _moodEmoji(_spark.mood),
            'Tâm trạng',
            _moodLabel(_spark.mood),
          ),
        ],
      ),
    );
  }

  /// 构建信息行
  Widget _buildInfoRow(
      BuildContext context, String emoji, String label, String value) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
        ),
      ],
    );
  }

  /// 构建重命名区
  Widget _buildRenameSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                'Đặt tên cho Spark',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nicknameController,
            decoration: InputDecoration(
              hintText: 'Nhập tên cho Spark của bạn...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.check, color: AppColors.primary),
                onPressed: () async {
                  final name = _nicknameController.text.trim();
                  await DatabaseService.sparkService.renameSpark(
                      name.isNotEmpty ? name : 'Spark');
                  setState(() {});
                  Get.snackbar('✨', 'Đã đổi tên thành công!',
                      snackPosition: SnackPosition.BOTTOM);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ========== Spark 辅助方法 ==========

  /// 根据阶段获取表情图标
  String _stageEmoji(int stage) => switch (stage) {
        1 => '🥚',
        2 => '🐣',
        3 => '🐥',
        4 => '🦅',
        5 => '🌟',
        _ => '🥚',
      };

  /// 根据阶段获取主题颜色
  Color _stageColor(int stage) => switch (stage) {
        1 => const Color(0xFFB0BEC5),
        2 => const Color(0xFFFFB74D),
        3 => const Color(0xFF4FC3F7),
        4 => const Color(0xFF81C784),
        5 => const Color(0xFFFFD54F),
        _ => const Color(0xFFB0BEC5),
      };

  /// 根据阶段获取名称
  String _stageName(int stage) => switch (stage) {
        1 => '🥚 Trứng',
        2 => '🐣 Nở',
        3 => '🐥 Con non',
        4 => '🦅 Trưởng thành',
        5 => '🌟 Huyền thoại',
        _ => '🥚 Trứng',
      };

  /// 根据阶段获取渐变背景
  LinearGradient _stageGradient(int stage) => switch (stage) {
        1 => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFFECEFF1), const Color(0xFFB0BEC5)]),
        2 => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFFFFE082), const Color(0xFFFFB74D)]),
        3 => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFF81D4FA), const Color(0xFF4FC3F7)]),
        4 => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFFA5D6A7), const Color(0xFF81C784)]),
        5 => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white, const Color(0xFFFFD700), const Color(0xFFFFA000)]),
        _ => LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [const Color(0xFFECEFF1), const Color(0xFFB0BEC5)]),
      };

  /// 根据心情获取表情图标
  String _moodEmoji(String mood) => switch (mood) {
        'excited' => '😄',
        'happy' => '😊',
        'neutral' => '😐',
        'sad' => '😢',
        'hungry' => '🍽️',
        _ => '😊',
      };

  /// 根据心情获取标签
  String _moodLabel(String mood) => switch (mood) {
        'excited' => 'Tuyệt vời',
        'happy' => 'Vui vẻ',
        'neutral' => 'Bình thường',
        'sad' => 'Buồn',
        'hungry' => 'Đói',
        _ => 'Vui vẻ',
      };

  @override
  void dispose() {
    _nicknameController.dispose();
    super.dispose();
  }
}
