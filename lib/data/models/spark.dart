import 'package:hive/hive.dart';

part 'spark.g.dart';

@HiveType(typeId: 4)
class Spark extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  int level;

  @HiveField(2)
  int totalXp;

  @HiveField(3)
  int xpToNextLevel;

  @HiveField(4)
  int currentXp;

  @HiveField(5)
  int totalCompletions;

  @HiveField(6)
  int sparkStage;

  @HiveField(7)
  int moodPoints;

  @HiveField(8)
  DateTime lastFedAt;

  @HiveField(9)
  String mood;

  @HiveField(10)
  String? nickname;

  Spark({
    this.id = 'spark_user',
    this.level = 1,
    this.totalXp = 0,
    this.xpToNextLevel = 100,
    this.currentXp = 0,
    this.totalCompletions = 0,
    this.sparkStage = 1,
    this.moodPoints = 80,
    DateTime? lastFedAt,
    this.mood = 'happy',
    this.nickname,
  }) : lastFedAt = lastFedAt ?? DateTime.now();
}
