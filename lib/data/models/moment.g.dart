part of 'moment.dart';

class MomentAdapter extends TypeAdapter<Moment> {
  @override
  final int typeId = 3;

  @override
  Moment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Moment(
      id: fields[0] as String,
      habitId: fields[1] as String,
      habitTitle: fields[2] as String,
      imagePath: fields[3] as String,
      capturedAt: fields[4] as DateTime,
      note: fields[5] as String?,
      mood: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Moment obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.habitId)
      ..writeByte(2)
      ..write(obj.habitTitle)
      ..writeByte(3)
      ..write(obj.imagePath)
      ..writeByte(4)
      ..write(obj.capturedAt)
      ..writeByte(5)
      ..write(obj.note)
      ..writeByte(6)
      ..write(obj.mood);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MomentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
