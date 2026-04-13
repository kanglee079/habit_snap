// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

class UserSettingsAdapter extends TypeAdapter<UserSettings> {
  @override
  final int typeId = 2;

  @override
  UserSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserSettings(
      hasCompletedOnboarding: fields[0] as bool? ?? false,
      themeMode: fields[1] as String? ?? 'system',
      dailyReminderTime: fields[2] as String? ?? '09:00',
      reReminderEnabled: fields[3] as bool? ?? false,
      reReminderMinutes: fields[4] as int? ?? 60,
      selectedGoals: (fields[5] as List?)?.cast<String>() ?? [],
      isPremium: fields[6] as bool? ?? false,
      premiumExpiresAt: fields[7] as DateTime?,
      premiumPurchaseId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserSettings obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.hasCompletedOnboarding)
      ..writeByte(1)
      ..write(obj.themeMode)
      ..writeByte(2)
      ..write(obj.dailyReminderTime)
      ..writeByte(3)
      ..write(obj.reReminderEnabled)
      ..writeByte(4)
      ..write(obj.reReminderMinutes)
      ..writeByte(5)
      ..write(obj.selectedGoals)
      ..writeByte(6)
      ..write(obj.isPremium)
      ..writeByte(7)
      ..write(obj.premiumExpiresAt)
      ..writeByte(8)
      ..write(obj.premiumPurchaseId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
