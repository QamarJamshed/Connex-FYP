import 'package:hive/hive.dart';

part 'delivery_status.g.dart';

@HiveType(typeId: 5)
enum DeliveryStatus {
  @HiveField(0)
  sending,
  @HiveField(1)
  sent,
  @HiveField(2)
  delivered,
  @HiveField(3)
  seen,
}
