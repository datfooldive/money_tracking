import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import 'add_transaction_screen.dart';
import 'category_screen.dart';
import 'stats_screen.dart';
import 'transaction_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(totalBalanceProvider);
    final income = ref.watch(incomeProvider);
    final expense = ref.watch(expenseProvider);
    final transactions = ref.watch(transactionListProvider);
    final categories = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Money Tracker'),
      ),
      body: Column(
        children: [
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text('Total Balance', style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onPrimary)),
                  Text(
                    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(balance),
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimary),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text('Income', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.8))),
                          Text(
                            NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(income),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimary),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text('Expense', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.8))),
                          Text(
                            NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(expense),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final category = categories.firstWhere(
                  (c) => c.id == transaction.categoryId,
                  orElse: () => categories.first,
                );

                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(category.colorValue).withOpacity(0.2),
                    child: Text(
                      String.fromCharCode(category.iconCode),
                      style: TextStyle(
                        fontFamily: 'MaterialIcons',
                        fontSize: 24.0,
                        color: Color(category.colorValue),
                      ),
                    ),
                  ),
                  title: Text(category.name),
                  subtitle: Text(DateFormat.yMMMd().format(transaction.date)),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => TransactionDetailScreen(
                          transaction: transaction,
                          category: category,
                        ),
                      ),
                    );
                  },
                  trailing: Text(
                    '${transaction.isIncome ? '+' : '-'}${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(transaction.amount)}',
                    style: TextStyle(
                      color: transaction.isIncome ? Colors.green : Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primary,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionScreen()),
          );
        },
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
      ),
    );
  }
}
