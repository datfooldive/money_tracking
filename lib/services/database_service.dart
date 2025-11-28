import 'package:hive_flutter/hive_flutter.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class DatabaseService {
  static const String categoryBoxName = 'categories';
  static const String transactionBoxName = 'transactions';

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(TransactionAdapter());

    await Hive.openBox<Category>(categoryBoxName);
    await Hive.openBox<Transaction>(transactionBoxName);
  }

  Box<Category> get categories => Hive.box<Category>(categoryBoxName);
  Box<Transaction> get transactions => Hive.box<Transaction>(transactionBoxName);
}
