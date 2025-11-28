import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';
import '../services/database_service.dart';

final transactionBoxProvider = Provider<Box<Transaction>>((ref) {
  return Hive.box<Transaction>(DatabaseService.transactionBoxName);
});

final transactionListProvider = StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
  final box = ref.watch(transactionBoxProvider);
  return TransactionNotifier(box);
});

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  final Box<Transaction> _box;

  TransactionNotifier(this._box) : super(_box.values.toList()..sort((a, b) => b.date.compareTo(a.date)));

  Future<void> addTransaction(Transaction transaction) async {
    await _box.add(transaction);
    _refresh();
  }

  Future<void> deleteTransaction(Transaction transaction) async {
    await transaction.delete();
    _refresh();
  }

  Future<void> updateTransaction(Transaction updatedTransaction) async {
    final existingTransaction = _box.values.firstWhere((t) => t.id == updatedTransaction.id);
    await _box.put(existingTransaction.key, updatedTransaction);
    _refresh();
  }

  void _refresh() {
    state = _box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}

final totalBalanceProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionListProvider);
  double balance = 0.0;
  for (var transaction in transactions) {
    if (transaction.isIncome) {
      balance += transaction.amount;
    } else {
      balance -= transaction.amount;
    }
  }
  return balance;
});

final incomeProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionListProvider);
  return transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);
});

final expenseProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionListProvider);
  return transactions
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);
});
