import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';

import '../models/transaction.dart';
import '../models/category.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionListProvider);
    final categories = ref.watch(categoryListProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Statistics'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Expense'),
              Tab(text: 'Income'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildStatView(
              transactions.where((t) => !t.isIncome).toList(),
              categories,
              'Expense Breakdown',
            ),
            _buildStatView(
              transactions.where((t) => t.isIncome).toList(),
              categories,
              'Income Breakdown',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatView(List<Transaction> transactions, List<Category> categories, String title) {
    if (transactions.isEmpty) {
      return Center(child: Text('No ${title.toLowerCase().split(' ')[0]} to show.'));
    }

    final Map<String, double> amountByCategory = {};
    double totalAmount = 0;

    for (var t in transactions) {
      amountByCategory.update(t.categoryId, (value) => value + t.amount, ifAbsent: () => t.amount);
      totalAmount += t.amount;
    }

    final List<PieChartSectionData> sections = amountByCategory.entries.map((entry) {
      final category = categories.firstWhere((c) => c.id == entry.key, orElse: () => categories.first);
      final percentage = (entry.value / totalAmount) * 100;

      return PieChartSectionData(
        color: Color(category.colorValue),
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();

    return Column(
      children: [
        const SizedBox(height: 24),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        SizedBox(
          height: 300,
          child: PieChart(
            PieChartData(
              sections: sections,
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: amountByCategory.length,
            itemBuilder: (context, index) {
              final entry = amountByCategory.entries.elementAt(index);
              final category = categories.firstWhere((c) => c.id == entry.key, orElse: () => categories.first);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: Color(category.colorValue),
                  child: Text(
                    String.fromCharCode(category.iconCode),
                    style: const TextStyle(
                      fontFamily: 'MaterialIcons',
                      fontSize: 24.0,
                      color: Colors.white,
                    ),
                  ),
                ),
                title: Text(category.name),
                trailing: Text(NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(entry.value)),
              );
            },
          ),
        ),
      ],
    );
  }
}
