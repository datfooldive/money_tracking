import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/category.dart';
import '../services/database_service.dart';

final categoryBoxProvider = Provider<Box<Category>>((ref) {
  return Hive.box<Category>(DatabaseService.categoryBoxName);
});

final categoryListProvider = StateNotifierProvider<CategoryNotifier, List<Category>>((ref) {
  final box = ref.watch(categoryBoxProvider);
  return CategoryNotifier(box);
});

class CategoryNotifier extends StateNotifier<List<Category>> {
  final Box<Category> _box;

  CategoryNotifier(this._box) : super(_box.values.toList());

  Future<void> addCategory(Category category) async {
    await _box.add(category);
    state = _box.values.toList();
  }

  Future<void> deleteCategory(Category category) async {
    await category.delete();
    state = _box.values.toList();
  }

  Future<void> updateCategory(Category updatedCategory) async {
    final existingCategory = _box.values.firstWhere((c) => c.id == updatedCategory.id);
    await _box.put(existingCategory.key, updatedCategory);
    state = _box.values.toList();
  }
  
  Future<void> initDefaultCategories() async {
    if (_box.isEmpty) {
      final defaults = [
        Category(id: 'salary', name: 'Salary', isIncome: true, iconCode: Icons.attach_money.codePoint, colorValue: Colors.green.value),
        Category(id: 'food', name: 'Food', isIncome: false, iconCode: Icons.fastfood.codePoint, colorValue: Colors.orange.value),
        Category(id: 'transport', name: 'Transport', isIncome: false, iconCode: Icons.directions_bus.codePoint, colorValue: Colors.blue.value),
        Category(id: 'shopping', name: 'Shopping', isIncome: false, iconCode: Icons.shopping_bag.codePoint, colorValue: Colors.purple.value),
      ];
      
      for (var cat in defaults) {
        await _box.add(cat);
      }
      state = _box.values.toList();
    }
  }
}
