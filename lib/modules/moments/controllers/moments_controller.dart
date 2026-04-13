import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/moment.dart';
import '../../../data/services/moment_service.dart';

/// 时刻控制器 - 管理习惯完成时捕获的照片时刻
class MomentsController extends GetxController {
  /// 时刻列表
  final RxList<Moment> moments = <Moment>[].obs;
  
  /// 加载状态
  final RxBool isLoading = false.obs;
  
  /// 笔记输入控制器
  final TextEditingController noteController = TextEditingController();

  /// 图片选择器
  final ImagePicker _picker = ImagePicker();

  /// 待保存的习惯ID
  String? _pendingHabitId;
  
  /// 待保存的习惯标题
  String? _pendingHabitTitle;
  
  /// 选中的心情
  String _selectedMood = 'happy';

  @override
  void onInit() {
    super.onInit();
    loadMoments();
  }

  /// 加载所有时刻
  void loadMoments() {
    moments.value = MomentService.getAllMoments();
  }

  /// 打开时刻捕获底部弹窗（在习惯完成后调用）
  Future<void> openCaptureSheet(String habitId, String habitTitle) async {
    _pendingHabitId = habitId;
    _pendingHabitTitle = habitTitle;
    noteController.clear();
    _selectedMood = 'happy';

    await Get.bottomSheet(
      _MomentCaptureSheet(
        onPhotoTaken: _onPhotoTaken,
        onPhotoSelected: _onPhotoSelected,
        onSkip: () => Get.back(),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  /// 从相机拍照
  Future<void> _onPhotoTaken() async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
    if (photo != null) {
      await _saveMoment(photo.path);
    }
  }

  /// 选择照片后保存
  Future<void> _onPhotoSelected(XFile photo) async {
    await _saveMoment(photo.path);
  }

  /// 保存时刻
  Future<void> _saveMoment(String sourcePath) async {
    if (_pendingHabitId == null) return;

    isLoading.value = true;
    try {
      // 复制图片到应用文档目录
      final savedPath = await MomentService.copyImageToDocuments(sourcePath);
      // 保存时刻记录
      await MomentService.saveMoment(
        habitId: _pendingHabitId!,
        habitTitle: _pendingHabitTitle ?? 'Habit',
        imagePath: savedPath,
        note: noteController.text.isNotEmpty ? noteController.text : null,
        mood: _selectedMood,
      );
      // 刷新列表
      loadMoments();
      // 关闭底部弹窗
      Get.back();
      // 显示保存成功提示
      _showMomentSavedCelebration();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save moment: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// 显示时刻保存成功的庆祝动画
  void _showMomentSavedCelebration() {
    Get.snackbar(
      '✨ Khoảnh Khắc đã lưu!',
      'Hãy xem bộ sưu tập của bạn',
      snackPosition: SnackPosition.TOP,
      backgroundColor: const Color(0xFF6C63FF).withValues(alpha: 0.9),
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.auto_awesome, color: Colors.white),
      margin: const EdgeInsets.all(16),
      borderRadius: 16,
    );
  }

  /// 删除指定时刻
  Future<void> deleteMoment(String id) async {
    await MomentService.deleteMoment(id);
    loadMoments();
  }

  /// 获取特定习惯的所有时刻
  List<Moment> getMomentsForHabit(String habitId) {
    return moments.where((m) => m.habitId == habitId).toList();
  }

  /// 获取特定日期的所有时刻
  List<Moment> getMomentsForDate(DateTime date) {
    return moments.where((m) {
      return m.capturedAt.year == date.year &&
          m.capturedAt.month == date.month &&
          m.capturedAt.day == date.day;
    }).toList();
  }

  /// 总时刻数量
  int get totalCount => moments.length;

  /// 今天的时刻数量
  int get todayCount {
    final today = DateTime.now();
    return moments.where((m) =>
        m.capturedAt.year == today.year &&
        m.capturedAt.month == today.month &&
        m.capturedAt.day == today.day).length;
  }

  @override
  void onClose() {
    noteController.dispose();
    super.onClose();
  }
}

/// 时刻捕获底部弹窗组件（私有，仅供内部使用）
class _MomentCaptureSheet extends StatefulWidget {
  final VoidCallback onPhotoTaken;
  final void Function(XFile) onPhotoSelected;
  final VoidCallback onSkip;

  const _MomentCaptureSheet({
    required this.onPhotoTaken,
    required this.onPhotoSelected,
    required this.onSkip,
  });

  @override
  State<_MomentCaptureSheet> createState() => _MomentCaptureSheetState();
}

class _MomentCaptureSheetState extends State<_MomentCaptureSheet> {
  XFile? _selectedImage;
  String _selectedMood = 'happy';
  final _noteController = TextEditingController();
  final _picker = ImagePicker();

  final List<Map<String, String>> _moods = [
    {'emoji': '😄', 'label': 'Tuyệt vời', 'value': 'excited'},
    {'emoji': '😊', 'label': 'Vui vẻ', 'value': 'happy'},
    {'emoji': '😌', 'label': 'Bình yên', 'value': 'calm'},
    {'emoji': '🙏', 'label': 'Biết ơn', 'value': 'grateful'},
    {'emoji': '💪', 'label': 'Tự hào', 'value': 'proud'},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1C1612) : const Color(0xFFF4EBDC);
    final surfaceColor = isDark ? const Color(0xFF2A221C) : const Color(0xFFFFFBF5);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 拖动条
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 14),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // 标题栏
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Color(0xFF6C63FF), size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '✨ Lưu Khoảnh Khắc',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'Chụp khoảnh khắc hoàn thành thói quen',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: widget.onSkip,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 照片区域
            if (_selectedImage == null)
              _buildPhotoOptions(context)
            else
              _buildPreview(context),

            if (_selectedImage == null) ...[
              // 心情选择器
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Cảm xúc của bạn hôm nay:',
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: _moods.map((mood) {
                        final isSelected = _selectedMood == mood['value'];
                        return GestureDetector(
                          onTap: () => setState(() => _selectedMood = mood['value']!),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF6C63FF).withValues(alpha: 0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF6C63FF)
                                    : Colors.grey.shade300,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(mood['emoji']!,
                                    style: const TextStyle(fontSize: 24)),
                                const SizedBox(height: 4),
                                Text(
                                  mood['label']!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? const Color(0xFF6C63FF)
                                        : Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // 笔记输入框
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: TextField(
                  controller: _noteController,
                  maxLines: 2,
                  maxLength: 120,
                  decoration: InputDecoration(
                    hintText: 'Thêm ghi chú cho khoảnh khắc này...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    filled: true,
                    fillColor: surfaceColor,
                  ),
                ),
              ),
            ],

            // 底部按钮
            if (_selectedImage == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: widget.onSkip,
                        icon: const Icon(Icons.skip_next),
                        label: const Text('Bỏ qua'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final photo = await _picker.pickImage(
                            source: ImageSource.camera,
                            maxWidth: 1200,
                            maxHeight: 1200,
                            imageQuality: 85,
                          );
                          if (photo != null) {
                            setState(() => _selectedImage = photo);
                          }
                        },
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Chụp ảnh'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _selectedImage = null),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Chọn lại'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          widget.onPhotoSelected(_selectedImage!);
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Lưu Khoảnh Khắc'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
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

  /// 构建照片选项区域
  Widget _buildPhotoOptions(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF6C63FF).withValues(alpha: 0.2),
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.camera_alt_outlined,
            size: 48,
            color: const Color(0xFF6C63FF).withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Ghi lại khoảnh khắc hoàn thành!',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn máy ảnh để chụp hoặc chọn từ thư viện',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PhotoButton(
                icon: Icons.camera_alt,
                label: 'Camera',
                color: const Color(0xFF6C63FF),
                onTap: widget.onPhotoTaken,
              ),
              const SizedBox(width: 16),
              _PhotoButton(
                icon: Icons.photo_library,
                label: 'Thư viện',
                color: const Color(0xFF4ECDC4),
                onTap: () async {
                  final photo = await _picker.pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 1200,
                    maxHeight: 1200,
                    imageQuality: 85,
                  );
                  if (photo != null) {
                    setState(() => _selectedImage = photo);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 构建照片预览区域
  Widget _buildPreview(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: DecorationImage(
          image: FileImage(File(_selectedImage!.path)),
          fit: BoxFit.cover,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 16),
                  SizedBox(width: 4),
                  Text('Đã chọn',
                      style: TextStyle(color: Colors.white, fontSize: 12)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 照片选择按钮组件
class _PhotoButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PhotoButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
