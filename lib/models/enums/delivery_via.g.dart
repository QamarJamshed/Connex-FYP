// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_via.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeliveryViaAdapter extends TypeAdapter<DeliveryVia> {
  @override
  final int typeId = 6;

  @override
  DeliveryVia read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return DeliveryVia.offline;
      case 1:
        return DeliveryVia.mesh;
      case 2:
        return DeliveryVia.server;
      default:
        return DeliveryVia.offline;
    }
  }

  @override
  void write(BinaryWriter writer, DeliveryVia obj) {
    switch (obj) {
      case DeliveryVia.offline:
        writer.writeByte(0);
        break;
      case DeliveryVia.mesh:
        writer.writeByte(1);
        break;
      case DeliveryVia.server:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryViaAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
