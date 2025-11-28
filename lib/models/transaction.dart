import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class Transaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final double amount;

  @HiveField(2)
  final String categoryId;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String? note;

  @HiveField(5)
  final bool isIncome;

  Transaction({
    required this.id,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.isIncome,
    this.note,
  });
}
