// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'goal_contribution_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GoalContributionModelAdapter extends TypeAdapter<GoalContributionModel> {
  @override
  final int typeId = 11;

  @override
  GoalContributionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return GoalContributionModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      date: fields[2] as DateTime,
      note: fields[3] as String,
      accountId: fields[4] as String?,
      transactionId: fields[5] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, GoalContributionModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.note)
      ..writeByte(4)
      ..write(obj.accountId)
      ..writeByte(5)
      ..write(obj.transactionId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GoalContributionModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
