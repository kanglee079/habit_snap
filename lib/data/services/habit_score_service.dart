import 'package:hive_flutter/hive_flutter.dart';
import '../models/habit_score.dart';

class HabitScoreService {
  static const String _boxName = 'habit_scores';
  static Box<HabitScore>? _boxInstance;

  static Future<void> init() async {
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(HabitScoreAdapter());
    }
    _boxInstance = await Hive.openBox<HabitScore>(_boxName);
  }

  static Box<HabitScore> get _box {
    if (_boxInstance == null) {
      throw StateError('HabitScoreService 未初始化，请先调用 init()');
    }
    return _boxInstance!;
  }

  /// 获取或创建习惯分数
  static HabitScore getOrCreateScore(String habitId) {
    var score = _box.get(habitId);
    if (score == null) {
      score = HabitScore(habitId: habitId);
      _box.put(habitId, score);
    }
    score.checkWeekReset();
    return score;
  }

  /// 习惯完成时调用，返回获得的 XP
  static Future<int> onHabitCompleted(String habitId) async {
    final score = getOrCreateScore(habitId);
    final now = DateTime.now();

    // 检查是否是今天第一次完成
    final isFirstToday = !_isSameDay(score.lastCompletedAt, now);
    if (!isFirstToday) {
      return 0; // 同一天重复完成不获得 XP
    }

    // 检查是否使用了宽限期（昨天错过但在宽限期内）
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final missedYesterday = _isSameDay(score.lastCompletedAt, yesterday);
    if (missedYesterday && score.streak > 0) {
      // 宽限期：不重置连续天数，只扣分数
      score.score = (score.score - 5).clamp(0.0, 100.0);
    } else if (!_isSameDay(score.lastCompletedAt, now) &&
               !_isSameDay(score.lastCompletedAt, yesterday)) {
      // 真的错过了几天 — 应用宽容算法衰减
      final daysMissed = now.difference(score.lastCompletedAt).inDays;
      score.score = (score.score - 15 * daysMissed).clamp(0.0, 100.0);
      score.streak = 0;
    } else {
      // 正常完成
      score.score = (score.score + 10).clamp(0.0, 100.0);
    }

    score.streak++;
    score.lastCompletedAt = now;
    if (score.streak > score.bestStreak) {
      score.bestStreak = score.streak;
    }
    await score.save();

    // 根据分数和连续天数计算 XP
    int xp = 10 + (score.streak ~/ 7) * 5; // 每连续一周额外 +5 XP
    xp += (score.score / 20).round(); // 高分数奖励
    return xp;
  }

  /// 习惯被跳过时调用，应用小惩罚但不重置
  static Future<void> onHabitSkipped(String habitId) async {
    final score = getOrCreateScore(habitId);
    score.score = (score.score - 3).clamp(0.0, 100.0);
    // 跳过不算错过，不重置连续天数
    await score.save();
  }

  /// 习惯被错过时调用（日终时应用衰减）
  static Future<void> onDayEnd(String habitId) async {
    final score = getOrCreateScore(habitId);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(
        score.lastCompletedAt.year, score.lastCompletedAt.month, score.lastCompletedAt.day);

    if (today.isAfter(lastDay)) {
      // 今天错过了 — 如果有宽限期则使用
      if (score.gracePeriodsRemaining > 0) {
        score.gracePeriodsUsed++;
        score.gracePeriodsRemaining--;
        score.score = (score.score - 5).clamp(0.0, 100.0);
        // 宽限期内连续天数保留
      } else {
        // 没有宽限期 — 部分衰减，连续天数保留（宽容算法）
        score.score = (score.score - 10).clamp(0.0, 100.0);
      }
      await score.save();
    }
  }

  /// 获取习惯分数
  static double getScore(String habitId) => getOrCreateScore(habitId).score;

  /// 获取当前连续天数
  static int getStreak(String habitId) => getOrCreateScore(habitId).streak;

  /// 获取最佳连续天数
  static int getBestStreak(String habitId) => getOrCreateScore(habitId).bestStreak;

  /// 判断两个日期是否是同一天
  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
