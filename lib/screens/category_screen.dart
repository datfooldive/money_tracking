import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';

class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key});

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoryListProvider);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Categories'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Expense'),
              Tab(text: 'Income'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCategoryList(categories.where((c) => !c.isIncome).toList()),
            _buildCategoryList(categories.where((c) => c.isIncome).toList()),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          elevation: 0,
          backgroundColor: Theme.of(context).colorScheme.primary,
          onPressed: () => _showAddCategoryDialog(context),
          child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
        ),
      ),
    );
  }

  Widget _buildCategoryList(List<Category> categories) {
    if (categories.isEmpty) {
      return const Center(child: Text('No categories found.'));
    }
    return ListView.builder(
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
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
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showAddCategoryDialog(context, category: category),
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red.shade700),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Category'),
                      content: const Text('Are you sure you want to delete this category?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () {
                            ref.read(categoryListProvider.notifier).deleteCategory(category);
                            Navigator.pop(context);
                          },
                          child: Text('Delete', style: TextStyle(color: Colors.red.shade700)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showAddCategoryDialog(BuildContext context, {Category? category}) {
    final nameController = TextEditingController(text: category?.name);
    bool isIncome = category?.isIncome ?? false;
    int selectedIconCode = category?.iconCode ?? Icons.category.codePoint;
    int selectedColorValue = category?.colorValue ?? Colors.blue.value;

    final List<IconData> availableIcons = [
      Icons.fastfood,
      Icons.shopping_cart,
      Icons.directions_car,
      Icons.home,
      Icons.local_hospital,
      Icons.school,
      Icons.flight,
      Icons.local_cafe,
      Icons.sports_esports,
      Icons.fitness_center,
      Icons.work,
      Icons.pets,
      Icons.attach_money,
      Icons.trending_up,
      Icons.account_balance,
      Icons.movie,
      Icons.music_note,
      Icons.local_gas_station,
      Icons.restaurant,
      Icons.shopping_bag,
    ];

    if (category == null && !availableIcons.any((icon) => icon.codePoint == selectedIconCode)) {
       selectedIconCode = availableIcons.first.codePoint;
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              title: Text(category == null ? 'Add Category' : 'Edit Category'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Category Name'),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<bool>(
                      value: isIncome,
                      decoration: const InputDecoration(labelText: 'Type'),
                      items: const [
                        DropdownMenuItem(value: false, child: Text('Expense')),
                        DropdownMenuItem(value: true, child: Text('Income')),
                      ],
                      onChanged: (val) {
                        setState(() {
                          isIncome = val!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text('Select Icon:', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: availableIcons.map((icon) {
                        final isSelected = selectedIconCode == icon.codePoint;
                        return InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            setState(() {
                              selectedIconCode = icon.codePoint;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.2) : null,
                              border: isSelected ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2) : Border.all(color: Colors.grey.shade300, width: 2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              color: isSelected ? Theme.of(context).colorScheme.primary : Colors.grey,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      final newCategory = Category(
                        id: category?.id ?? const Uuid().v4(),
                        name: nameController.text,
                        isIncome: isIncome,
                        iconCode: selectedIconCode,
                        colorValue: isIncome ? Colors.green.value : Colors.blue.value, // Keep default color logic for now
                      );
                      
                      if (category == null) {
                        ref.read(categoryListProvider.notifier).addCategory(newCategory);
                      } else {
                        ref.read(categoryListProvider.notifier).updateCategory(newCategory);
                      }
                      Navigator.pop(context);
                    }
                  },
                  child: Text(category == null ? 'Add' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
