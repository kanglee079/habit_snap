import 'dart:io';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../models/moment.dart';

class MomentService {
  static const String _boxName = 'moments';
  static Box<Moment>? _boxInstance;
  static final _uuid = Uuid();

  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(MomentAdapter());
    }
    _boxInstance = await Hive.openBox<Moment>(_boxName);
  }

  static Box<Moment> get _box {
    if (_boxInstance == null) {
      throw StateError('MomentService 未初始化，请先调用 init()');
    }
    return _boxInstance!;
  }

  /// 保存一个新的时刻（习惯完成时捕获的照片）
  static Future<Moment> saveMoment({
    required String habitId,
    required String habitTitle,
    required String imagePath,
    String? note,
    String? mood,
  }) async {
    final moment = Moment(
      id: _uuid.v4(),
      habitId: habitId,
      habitTitle: habitTitle,
      imagePath: imagePath,
      capturedAt: DateTime.now(),
      note: note,
      mood: mood,
    );
    await _box.put(moment.id, moment);
    return moment;
  }

  /// 获取所有时刻，按日期排序（最新的在前）
  static List<Moment> getAllMoments() {
    final moments = _box.values.toList();
    moments.sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
    return moments;
  }

  /// 获取特定习惯的时刻
  static List<Moment> getMomentsForHabit(String habitId) {
    return _box.values
        .where((m) => m.habitId == habitId)
        .toList()
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
  }

  /// 获取特定日期的时刻
  static List<Moment> getMomentsForDate(DateTime date) {
    return _box.values.where((m) {
      return m.capturedAt.year == date.year &&
          m.capturedAt.month == date.month &&
          m.capturedAt.day == date.day;
    }).toList();
  }

  /// 获取最近 N 天的时刻
  static List<Moment> getRecentMoments(int days) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _box.values
        .where((m) => m.capturedAt.isAfter(cutoff))
        .toList()
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));
  }

  /// 删除时刻及其图像文件
  static Future<void> deleteMoment(String id) async {
    final moment = _box.get(id);
    if (moment != null) {
      final file = File(moment.imagePath);
      if (await file.exists()) {
        await file.delete();
      }
      await _box.delete(id);
    }
  }

  /// 获取总计数
  static int get count => _box.length;

  /// 获取今天的时刻数量
  static int get todayCount => getMomentsForDate(DateTime.now()).length;

  /// 将图片复制到应用文档目录并返回新路径
  static Future<String> copyImageToDocuments(String sourcePath) async {
    final appDir = await getApplicationDocumentsDirectory();
    final momentsDir = Directory('${appDir.path}/moments');
    if (!await momentsDir.exists()) {
      await momentsDir.create(recursive: true);
    }
    final filename = '${_uuid.v4()}.jpg';
    final destPath = '${momentsDir.path}/$filename';
    final sourceFile = File(sourcePath);
    await sourceFile.copy(destPath);
    return destPath;
  }
}
