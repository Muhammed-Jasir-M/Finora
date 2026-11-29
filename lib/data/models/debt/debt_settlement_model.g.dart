// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_settlement_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebtSettlementModelAdapter extends TypeAdapter<DebtSettlementModel> {
  @override
  final int typeId = 7;

  @override
  DebtSettlementModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebtSettlementModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      date: fields[2] as DateTime,
      note: fields[3] as String? ?? '',
      transactionId: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, DebtSettlementModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.note)
      ..writeByte(4)
      ..write(obj.transactionId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebtSettlementModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
