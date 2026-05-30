// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_status.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeliveryStatusAdapter extends TypeAdapter<DeliveryStatus> {
  @override
  final int typeId = 5;

  @override
  DeliveryStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DeliveryStatus.sending;
      case 1:
        return DeliveryStatus.sent;
      case 2:
        return DeliveryStatus.delivered;
      case 3:
        return DeliveryStatus.seen;
      default:
        return DeliveryStatus.sending;
    }
  }

  @override
  void write(BinaryWriter writer, DeliveryStatus obj) {
    switch (obj) {
      case DeliveryStatus.sending:
        writer.writeByte(0);
        break;
      case DeliveryStatus.sent:
        writer.writeByte(1);
        break;
      case DeliveryStatus.delivered:
        writer.writeByte(2);
        break;
      case DeliveryStatus.seen:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
