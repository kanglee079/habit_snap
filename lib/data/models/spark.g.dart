part of 'spark.dart';

class SparkAdapter extends TypeAdapter<Spark> {
  @override
  final int typeId = 4;

  @override
  Spark read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Spark(
      id: fields[0] as String? ?? 'spark_user',
      level: fields[1] as int? ?? 1,
      totalXp: fields[2] as int? ?? 0,
      xpToNextLevel: fields[3] as int? ?? 100,
      currentXp: fields[4] as int? ?? 0,
      totalCompletions: fields[5] as int? ?? 0,
      sparkStage: fields[6] as int? ?? 1,
      moodPoints: fields[7] as int? ?? 80,
      lastFedAt: fields[8] as DateTime?,
      mood: fields[9] as String? ?? 'happy',
      nickname: fields[10] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Spark obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.level)
      ..writeByte(2)
      ..write(obj.totalXp)
      ..writeByte(3)
      ..write(obj.xpToNextLevel)
      ..writeByte(4)
      ..write(obj.currentXp)
      ..writeByte(5)
      ..write(obj.totalCompletions)
      ..writeByte(6)
      ..write(obj.sparkStage)
      ..writeByte(7)
      ..write(obj.moodPoints)
      ..writeByte(8)
      ..write(obj.lastFedAt)
      ..writeByte(9)
      ..write(obj.mood)
      ..writeByte(10)
      ..write(obj.nickname);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SparkAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
