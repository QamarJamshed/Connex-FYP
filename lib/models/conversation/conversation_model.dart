import 'package:hive/hive.dart';
import 'package:connex/models/enums/delivery_via.dart';
import 'package:connex/models/enums/delivery_status.dart';
part 'conversation_model.g.dart';

@HiveType(typeId: 4) // NEW unique typeId
class ConversationModel extends HiveObject {
  @HiveField(0)
  final String conversationId; // unique conversation ID

  @HiveField(1)
  final String peerId; // userId of the peer

  @HiveField(2)
  String title; // display name or group name

  @HiveField(3)
  String? lastMessagePreview; // cached last message for quick UI

  @HiveField(4)
  DateTime? lastMessageTime; // timestamp of last message

  @HiveField(5)
  int unreadCount; // number of unread messages

  @HiveField(6)
  DeliveryVia via; // offline / mesh / server

  @HiveField(7)
  DateTime? lastMeshMessageTime; // optional for mesh ordering
  @HiveField(8)
  final DeliveryStatus lastMessageStatus;

  ConversationModel({
    required this.conversationId,
    required this.peerId,
    required this.title,
    required this.lastMessagePreview,
    required this.lastMessageTime,
    required this.lastMessageStatus,
    this.unreadCount = 0,
    this.via = DeliveryVia.server,
    this.lastMeshMessageTime,
  });

  /// CopyWith for safe updates
  ConversationModel copyWith({
    String? title,
    String? lastMessagePreview,
    DateTime? lastMessageTime,
    int? unreadCount,
    DeliveryVia? via,
    DateTime? lastMeshMessageTime,
    DeliveryStatus? lastMessageStatus,
  }) {
    return ConversationModel(
      conversationId: conversationId,
      peerId: peerId,
      title: title ?? this.title,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      unreadCount: unreadCount ?? this.unreadCount,
      via: via ?? this.via,
      lastMeshMessageTime: lastMeshMessageTime ?? this.lastMeshMessageTime,
      lastMessageStatus: lastMessageStatus ?? this.lastMessageStatus,
    );
  }

  /// ---------------- JSON Serialization ----------------
  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      conversationId: json['conversationId'],
      peerId: json['peerId'],
      title: json['title'],
      lastMessagePreview: json['lastMessagePreview'],
      lastMessageTime: DateTime.parse(json['lastMessageTime']),
      unreadCount: json['unreadCount'] ?? 0,
      via: DeliveryVia.values[json['via'] ?? 0],
      lastMeshMessageTime: json['lastMeshMessageTime'] != null
          ? DateTime.parse(json['lastMeshMessageTime'])
          : null,
      lastMessageStatus: DeliveryStatus.values[json['lastMessageStatus'] ?? 0],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'conversationId': conversationId,
      'peerId': peerId,
      'title': title,
      'lastMessagePreview': lastMessagePreview,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'unreadCount': unreadCount,
      'via': via.index,
      'lastMeshMessageTime': lastMeshMessageTime?.toIso8601String(),
      'lastMessageStatus': lastMessageStatus.index,
    };
  }
}
