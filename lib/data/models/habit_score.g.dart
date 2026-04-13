part of 'habit_score.dart';

class HabitScoreAdapter extends TypeAdapter<HabitScore> {
  @override
  final int typeId = 5;

  @override
  HabitScore read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return HabitScore(
      habitId: fields[0] as String,
      score: fields[1] as double? ?? 100.0,
      streak: fields[2] as int? ?? 0,
      bestStreak: fields[3] as int? ?? 0,
      lastCompletedAt: fields[4] as DateTime?,
      gracePeriodsUsed: fields[5] as int? ?? 0,
      gracePeriodsRemaining: fields[6] as int? ?? 1,
      weekStart: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, HabitScore obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.habitId)
      ..writeByte(1)
      ..write(obj.score)
      ..writeByte(2)
      ..write(obj.streak)
      ..writeByte(3)
      ..write(obj.bestStreak)
      ..writeByte(4)
      ..write(obj.lastCompletedAt)
      ..writeByte(5)
      ..write(obj.gracePeriodsUsed)
      ..writeByte(6)
      ..write(obj.gracePeriodsRemaining)
      ..writeByte(7)
      ..write(obj.weekStart);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is HabitScoreAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
