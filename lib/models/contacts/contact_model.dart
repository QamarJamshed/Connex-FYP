import 'package:hive/hive.dart';

part 'contact_model.g.dart';

/// -------------------------
/// ENUMS
/// -------------------------

@HiveType(typeId: 1) // unique
enum ContactTransport {
  @HiveField(0)
  internet,
  @HiveField(1)
  gateway,
  @HiveField(2)
  mesh,
}

@HiveType(typeId: 2) // unique
enum ContactStatus {
  @HiveField(0)
  pending, // newly added contact, not verified
  @HiveField(1)
  verified, // contact verified / UUID exists
  @HiveField(2)
  offline,
}

/// -------------------------
/// Contact Model
/// -------------------------

@HiveType(typeId: 3) // unique
class ContactModel extends HiveObject {
  @HiveField(0)
  final String id; // userId

  @HiveField(1)
  final String name; // display name

  @HiveField(2)
  final ContactTransport transport; // internet / gateway / mesh

  @HiveField(3)
  final ContactStatus status; // pending / verified / offline

  @HiveField(4)
  final DateTime? lastSeen; // last online seen

  @HiveField(5)
  final int? distanceMeters; // optional for mesh proximity

  @HiveField(6)
  final String? deviceId; // optional, multi-device support

  @HiveField(7)
  final String? peerPublicKey; // renamed for clarity, P2P encryption
  @HiveField(8)
  final bool isSelf;

  ContactModel({
    required this.id,
    required this.name,
    required this.transport,
    this.status = ContactStatus.pending,
    this.lastSeen,
    this.distanceMeters,
    this.deviceId,
    this.peerPublicKey,
    this.isSelf = false,
  });

  /// CopyWith method for immutability / updates
  ContactModel copyWith({
    String? id,
    String? name,
    ContactTransport? transport,
    ContactStatus? status,
    DateTime? lastSeen,
    int? distanceMeters,
    String? deviceId,
    String? peerPublicKey,
    bool? isSelf,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      transport: transport ?? this.transport,
      status: status ?? this.status,
      lastSeen: lastSeen ?? this.lastSeen,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      deviceId: deviceId ?? this.deviceId,
      peerPublicKey: peerPublicKey ?? this.peerPublicKey,
      isSelf: isSelf ?? this.isSelf,
    );
  }

  /// ---------------- JSON Serialization ----------------
  factory ContactModel.fromJson(Map<String, dynamic> json) {
    return ContactModel(
      id: json['id'],
      name: json['name'],
      transport: ContactTransport.values[json['transport'] ?? 0],
      status: ContactStatus.values[json['status'] ?? 0],
      lastSeen: json['lastSeen'] != null
          ? DateTime.parse(json['lastSeen'])
          : null,
      distanceMeters: json['distanceMeters'],
      deviceId: json['deviceId'],
      peerPublicKey: json['peerPublicKey'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'transport': transport.index,
      'status': status.index,
      'lastSeen': lastSeen?.toIso8601String(),
      'distanceMeters': distanceMeters,
      'deviceId': deviceId,
      'peerPublicKey': peerPublicKey,
    };
  }
}
