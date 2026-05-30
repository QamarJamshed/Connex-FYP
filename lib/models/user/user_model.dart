import 'dart:convert';
import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 8) // unique Hive typeId
class UserModel extends HiveObject {
  @HiveField(0)
  final String id; // userId

  @HiveField(1)
  final String name; // display name

  @HiveField(2)
  final String username; // optional login/handle

  @HiveField(3)
  final String avatar; // URL or local path

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final String? deviceId; // optional for multi-device support

  @HiveField(6)
  final String? myPublicKey; // renamed for clarity, your own P2P key

  UserModel({
    required this.id,
    required this.name,
    required this.username,
    required this.avatar,
    required this.createdAt,
    this.deviceId,
    this.myPublicKey,
  });

  /// CopyWith for safe updates
  UserModel copyWith({
    String? id,
    String? name,
    String? username,
    String? avatar,
    DateTime? createdAt,
    String? deviceId,
    String? myPublicKey,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      deviceId: deviceId ?? this.deviceId,
      myPublicKey: myPublicKey ?? this.myPublicKey,
    );
  }

  /// ---------------- JSON Serialization ----------------
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'avatar': avatar,
    'createdAt': createdAt.toIso8601String(),
    'deviceId': deviceId,
    'myPublicKey': myPublicKey,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      username: json['username'],
      avatar: json['avatar'],
      createdAt: DateTime.parse(json['createdAt']),
      deviceId: json['deviceId'],
      myPublicKey: json['myPublicKey'],
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory UserModel.fromJsonString(String jsonString) =>
      UserModel.fromJson(jsonDecode(jsonString));

  /// ---------------- Computed Getters ----------------
  /// Initials based on first two words of the name
  String get initials {
    if (name.trim().isEmpty) return '';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
