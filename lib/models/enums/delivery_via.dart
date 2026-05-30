import 'package:hive/hive.dart';
part 'delivery_via.g.dart';

@HiveType(typeId: 6)
enum DeliveryVia {
  @HiveField(0)
  offline,
  @HiveField(1)
  mesh,
  @HiveField(2)
  server,
}
