import 'package:hive/hive.dart';

part 'moment.g.dart';

@HiveType(typeId: 3)
class Moment extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String habitId;

  @HiveField(2)
  final String habitTitle;

  @HiveField(3)
  final String imagePath;

  @HiveField(4)
  final DateTime capturedAt;

  @HiveField(5)
  final String? note;

  @HiveField(6)
  final String? mood;

  Moment({
    required this.id,
    required this.habitId,
    required this.habitTitle,
    required this.imagePath,
    required this.capturedAt,
    this.note,
    this.mood,
  });
}
