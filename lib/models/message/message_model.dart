import 'package:hive/hive.dart';
import 'package:connex/models/enums/delivery_via.dart';
import 'package:connex/models/enums/delivery_status.dart';

part 'message_model.g.dart';

@HiveType(typeId: 7) // NEW unique Hive typeId
class MessageModel extends HiveObject {
  @HiveField(0)
  final String id; // unique message ID

  @HiveField(1)
  final String conversationId; // parent conversation ID

  @HiveField(2)
  final String senderId; // sender's userId

  @HiveField(3)
  final String content; // message text

  @HiveField(4)
  final DateTime timestamp; // sent timestamp

  @HiveField(5)
  final bool fromMe; // for UI alignment

  @HiveField(6)
  final DeliveryStatus status; // sending / sent / delivered / seen

  @HiveField(7)
  final DeliveryVia via; // offline / mesh / server

  @HiveField(8)
  bool read; // read flag

  // ---------- Mesh/Offline Support ----------
  @HiveField(9)
  int retryCount; // number of retries for mesh/offline delivery

  @HiveField(10)
  List<String> acknowledgedBy; // peerIds who confirmed receipt

  @HiveField(11)
  DateTime? receivedTime; // when message actually received (mesh ordering)
  @HiveField(12)
  final String receiverId; // peer userId

  MessageModel({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.timestamp,
    required this.fromMe,
    required this.status,
    required this.via,
    this.read = false,
    this.retryCount = 0,
    List<String>? acknowledgedBy,
    this.receivedTime,
  }) : acknowledgedBy = acknowledgedBy ?? [];

  /// CopyWith for immutable updates
  MessageModel copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? receiverId,
    String? content,
    DateTime? timestamp,
    bool? fromMe,
    DeliveryStatus? status,
    DeliveryVia? via,
    bool? read,
    int? retryCount,
    List<String>? acknowledgedBy,
    DateTime? receivedTime,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      fromMe: fromMe ?? this.fromMe,
      status: status ?? this.status,
      via: via ?? this.via,
      read: read ?? this.read,
      retryCount: retryCount ?? this.retryCount,
      acknowledgedBy: acknowledgedBy ?? this.acknowledgedBy,
      receivedTime: receivedTime ?? this.receivedTime,
    );
  }

  /// ---------------- JSON Serialization ----------------
  Map<String, dynamic> toJson() => {
    'id': id,
    'conversationId': conversationId,
    'senderId': senderId,
    'receiverId': receiverId,
    'content': content,
    'timestamp': timestamp.toIso8601String(),
    'fromMe': fromMe,
    'status': status.name,
    'via': via.name,
    'read': read,
    'retryCount': retryCount,
    'acknowledgedBy': acknowledgedBy,
    'receivedTime': receivedTime?.toIso8601String(),
  };

  factory MessageModel.fromJson(Map<String, dynamic> json) => MessageModel(
    id: json['id'],
    conversationId: json['conversationId'],
    senderId: json['senderId'],
    receiverId: json['receiverId'],

    content: json['content'],
    timestamp: DateTime.parse(json['timestamp']),
    fromMe: json['fromMe'],
    status: DeliveryStatus.values.byName(json['status']),
    via: DeliveryVia.values.byName(json['via']),
    read: json['read'] ?? false,
    retryCount: json['retryCount'] ?? 0,
    acknowledgedBy: List<String>.from(json['acknowledgedBy'] ?? []),
    receivedTime: json['receivedTime'] != null
        ? DateTime.parse(json['receivedTime'])
        : null,
  );
}
