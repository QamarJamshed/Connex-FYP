// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MessageModelAdapter extends TypeAdapter<MessageModel> {
  @override
  final int typeId = 7;

  @override
  MessageModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MessageModel(
      id: fields[0] as String,
      conversationId: fields[1] as String,
      senderId: fields[2] as String,
      receiverId: fields[12] as String,
      content: fields[3] as String,
      timestamp: fields[4] as DateTime,
      fromMe: fields[5] as bool,
      status: fields[6] as DeliveryStatus,
      via: fields[7] as DeliveryVia,
      read: fields[8] as bool,
      retryCount: fields[9] as int,
      acknowledgedBy: (fields[10] as List?)?.cast<String>(),
      receivedTime: fields[11] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, MessageModel obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.conversationId)
      ..writeByte(2)
      ..write(obj.senderId)
      ..writeByte(3)
      ..write(obj.content)
      ..writeByte(4)
      ..write(obj.timestamp)
      ..writeByte(5)
      ..write(obj.fromMe)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.via)
      ..writeByte(8)
      ..write(obj.read)
      ..writeByte(9)
      ..write(obj.retryCount)
      ..writeByte(10)
      ..write(obj.acknowledgedBy)
      ..writeByte(11)
      ..write(obj.receivedTime)
      ..writeByte(12)
      ..write(obj.receiverId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MessageModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
