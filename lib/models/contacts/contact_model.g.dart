// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'contact_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ContactModelAdapter extends TypeAdapter<ContactModel> {
  @override
  final int typeId = 3;

  @override
  ContactModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ContactModel(
      id: fields[0] as String,
      name: fields[1] as String,
      transport: fields[2] as ContactTransport,
      status: fields[3] as ContactStatus,
      lastSeen: fields[4] as DateTime?,
      distanceMeters: fields[5] as int?,
      deviceId: fields[6] as String?,
      peerPublicKey: fields[7] as String?,
      isSelf: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, ContactModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.transport)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.lastSeen)
      ..writeByte(5)
      ..write(obj.distanceMeters)
      ..writeByte(6)
      ..write(obj.deviceId)
      ..writeByte(7)
      ..write(obj.peerPublicKey)
      ..writeByte(8)
      ..write(obj.isSelf);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContactTransportAdapter extends TypeAdapter<ContactTransport> {
  @override
  final int typeId = 1;

  @override
  ContactTransport read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ContactTransport.internet;
      case 1:
        return ContactTransport.gateway;
      case 2:
        return ContactTransport.mesh;
      default:
        return ContactTransport.internet;
    }
  }

  @override
  void write(BinaryWriter writer, ContactTransport obj) {
    switch (obj) {
      case ContactTransport.internet:
        writer.writeByte(0);
        break;
      case ContactTransport.gateway:
        writer.writeByte(1);
        break;
      case ContactTransport.mesh:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactTransportAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ContactStatusAdapter extends TypeAdapter<ContactStatus> {
  @override
  final int typeId = 2;

  @override
  ContactStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ContactStatus.pending;
      case 1:
        return ContactStatus.verified;
      case 2:
        return ContactStatus.offline;
      default:
        return ContactStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, ContactStatus obj) {
    switch (obj) {
      case ContactStatus.pending:
        writer.writeByte(0);
        break;
      case ContactStatus.verified:
        writer.writeByte(1);
        break;
      case ContactStatus.offline:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContactStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
