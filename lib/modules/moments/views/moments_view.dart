import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/moment.dart';
import '../controllers/moments_controller.dart';

/// 时刻画廊视图 - 显示所有习惯完成时捕获的照片时刻
class MomentsView extends GetView<MomentsController> {
  const MomentsView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : AppColors.background;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.primary, size: 24),
            const SizedBox(width: 8),
            const Text('✨ Khoảnh Khắc'),
          ],
        ),
        centerTitle: false,
      ),
      body: Obx(() {
        if (controller.moments.isEmpty) {
          return _buildEmptyState(context);
        }

        // 按日期分组
        final grouped = _groupByDate(controller.moments);

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: grouped.length,
          itemBuilder: (context, index) {
            final entry = grouped.entries.elementAt(index);
            final dateLabel = entry.key;
            final dayMoments = entry.value;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 日期标题
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    dateLabel,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                ),

                // 当天时刻网格
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: dayMoments.length,
                  itemBuilder: (context, i) {
                    final moment = dayMoments[i];
                    return _MomentCard(
                      moment: moment,
                      onTap: () => _showMomentDetail(context, moment),
                      onDelete: () => _confirmDelete(context, moment),
                    ).animate().fadeIn(delay: (i * 80).ms).scale(
                          begin: const Offset(0.9, 0.9),
                          end: const Offset(1, 1),
                        );
                  },
                ),
                const SizedBox(height: 8),
              ],
            );
          },
        );
      }),
    );
  }

  /// 构建空状态视图
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 80,
            color: AppColors.primary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có khoảnh khắc nào',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hoàn thành thói quen và chụp ảnh\nđể tạo bộ sưu tập riêng của bạn!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
          ),
        ],
      ),
    );
  }

  /// 按日期分组时刻
  Map<String, List<Moment>> _groupByDate(List<Moment> moments) {
    final grouped = <String, List<Moment>>{};
    for (final m in moments) {
      final key = _formatDate(m.capturedAt);
      grouped.putIfAbsent(key, () => []).add(m);
    }
    return grouped;
  }

  /// 格式化日期显示
  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) return 'Hôm nay';
    if (dateOnly == yesterday) return 'Hôm qua';

    final weekdays = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    final months = [
      'Thg 1', 'Thg 2', 'Thg 3', 'Thg 4', 'Thg 5', 'Thg 6',
      'Thg 7', 'Thg 8', 'Thg 9', 'Thg 10', 'Thg 11', 'Thg 12'
    ];
    return '${weekdays[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}';
  }

  /// 显示时刻详情
  void _showMomentDetail(BuildContext context, Moment moment) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            // 照片展示区
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 照片
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(28)),
                    child: Image.file(
                      File(moment.imagePath),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.broken_image, color: Colors.grey, size: 64),
                      ),
                    ),
                  ),
                  // 渐变遮罩和信息
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (moment.habitTitle.isNotEmpty)
                            Text(
                              moment.habitTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (moment.mood != null) ...[
                                Text(_moodEmoji(moment.mood!),
                                    style: const TextStyle(fontSize: 20)),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                _formatDateTime(moment.capturedAt),
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.8),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          if (moment.note != null &&
                              moment.note!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              '"${moment.note}"',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  // 关闭按钮
                  Positioned(
                    top: 16,
                    right: 16,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black45,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 格式化日期时间显示
  String _formatDateTime(DateTime dt) {
    final months = ['Thg 1', 'Thg 2', 'Thg 3', 'Thg 4', 'Thg 5', 'Thg 6', 'Thg 7', 'Thg 8', 'Thg 9', 'Thg 10', 'Thg 11', 'Thg 12'];
    return '${dt.day} ${months[dt.month - 1]} lúc ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  /// 获取心情表情符号
  String _moodEmoji(String mood) {
    return switch (mood) {
      'excited' => '😄',
      'happy' => '😊',
      'calm' => '😌',
      'grateful' => '🙏',
      'proud' => '💪',
      _ => '😊',
    };
  }

  /// 确认删除时刻
  Future<void> _confirmDelete(BuildContext context, Moment moment) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Xóa khoảnh khắc?'),
        content: const Text('Hành động này không thể hoàn tác.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteMoment(moment.id);
    }
  }
}

/// 时刻卡片组件
class _MomentCard extends StatelessWidget {
  final Moment moment;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _MomentCard({
    required this.moment,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onDelete,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 照片
              Image.file(
                File(moment.imagePath),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.surfaceVariant,
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                ),
              ),
              // 渐变遮罩
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        moment.habitTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (moment.mood != null)
                            Text(_moodEmoji(moment.mood!),
                                style: const TextStyle(fontSize: 12)),
                          const Spacer(),
                          Text(
                            _formatTime(moment.capturedAt),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 格式化时间显示
  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  /// 获取心情表情符号
  String _moodEmoji(String mood) {
    return switch (moment.mood) {
      'excited' => '😄',
      'happy' => '😊',
      'calm' => '😌',
      'grateful' => '🙏',
      'proud' => '💪',
      _ => '😊',
    };
  }
}
