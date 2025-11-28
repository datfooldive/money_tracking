import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 0)
class Category extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final bool isIncome;

  @HiveField(3)
  final int iconCode;

  @HiveField(4)
  final int colorValue;

  Category({
    required this.id,
    required this.name,
    required this.isIncome,
    required this.iconCode,
    required this.colorValue,
  });
}