import 'package:hive_flutter/hive_flutter.dart';
import '../models/spark.dart';

class SparkService {
  static const String _boxName = 'spark_data';
  static const String _sparkKey = 'spark_user';
  static Box<Spark>? _boxInstance;

  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(SparkAdapter());
    }
    _boxInstance = await Hive.openBox<Spark>(_boxName);
  }

  static Box<Spark> get _box {
    if (_boxInstance == null) {
      throw StateError('SparkService 未初始化，请先调用 init()');
    }
    return _boxInstance!;
  }

  /// 获取或创建 Spark 实例
  static Spark getOrCreateSpark() {
    var spark = _box.get(_sparkKey);
    if (spark == null) {
      spark = Spark();
      _box.put(_sparkKey, spark);
    }
    return spark;
  }

  /// 喂养 Spark（习惯完成时调用），返回获得的 XP
  static Future<Spark> feedSpark({required int xpEarned, required String mood}) async {
    final spark = getOrCreateSpark();
    spark.totalXp += xpEarned;
    spark.currentXp += xpEarned;
    spark.totalCompletions += 1;
    spark.lastFedAt = DateTime.now();
    spark.mood = mood;
    spark.moodPoints = _calcMoodPoints(mood, spark.moodPoints);

    // 检查升级
    while (spark.currentXp >= spark.xpToNextLevel) {
      spark.currentXp -= spark.xpToNextLevel;
      spark.level++;
      spark.xpToNextLevel = _xpForLevel(spark.level);
      spark.sparkStage = _stageForLevel(spark.level);
    }

    await spark.save();
    return spark;
  }

  /// 根据等级计算下一级需要的 XP
  static int _xpForLevel(int level) {
    // XP 曲线: 100, 150, 220, 320, 460, 660, 940, 1330...
    return (100 * (1.5 * (level - 1) + 1)).round();
  }

  /// 根据等级确定 Spark 的阶段
  static int _stageForLevel(int level) {
    if (level < 5) return 1; // 蛋
    if (level < 10) return 2; // 幼体
    if (level < 20) return 3; // 少年期
    if (level < 35) return 4; // 成年期
    return 5; // 传说
  }

  /// 计算心情点数变化
  static int _calcMoodPoints(String mood, int current) {
    final moodDelta = switch (mood) {
      'excited' => 10,
      'happy' => 5,
      'neutral' => 0,
      'sad' => -5,
      'hungry' => -10,
      _ => 0,
    };
    return (current + moodDelta).clamp(0, 100);
  }

  /// 如果没有活动则随时间衰减心情
  static Future<void> decayMood() async {
    final spark = getOrCreateSpark();
    final hoursSince = DateTime.now().difference(spark.lastFedAt).inHours;
    if (hoursSince > 24) {
      spark.moodPoints = (spark.moodPoints - (hoursSince - 24)).clamp(0, 100);
      if (spark.moodPoints < 30) {
        spark.mood = 'sad';
      } else if (spark.moodPoints < 60) {
        spark.mood = 'neutral';
      } else {
        spark.mood = 'hungry';
      }
      await spark.save();
    }
  }

  /// 重命名 Spark
  static Future<void> renameSpark(String nickname) async {
    final spark = getOrCreateSpark();
    spark.nickname = nickname;
    await spark.save();
  }

  /// 重置 Spark 数据
  static Future<void> resetSpark() async {
    await _box.clear();
    await _box.put(_sparkKey, Spark());
  }
}
