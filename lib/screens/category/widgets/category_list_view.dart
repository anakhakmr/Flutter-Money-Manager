import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_money_manager/db/category/category_db.dart';
import 'package:flutter_money_manager/models/category/category_model.dart';
import 'package:flutter_money_manager/screens/category/add_category_popup.dart';

class CategoryListView extends StatelessWidget {
  const CategoryListView({
    super.key,
    required this.categories,
    required this.type,
  });

  final List<CategoryModel> categories;
  final CategoryType type;

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return _CategoryEmptyState(
        type: type,
        onAddPressed: () {
          HapticFeedback.lightImpact();
          showCategoryAddPopup(context);
        },
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryCard(
          category: category,
          type: type,
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: categories.length,
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.type,
  });

  final CategoryModel category;
  final CategoryType type;

  @override
  Widget build(BuildContext context) {
    final isExpense = type == CategoryType.expense;
    final gradientColors = isExpense
        ? [
            const Color(0xFFFFE4E8),
            const Color(0xFFFFC7D3),
          ]
        : [
            const Color(0xFFE8FFF4),
            const Color(0xFFCFF5E7),
          ];
    final accentColor = isExpense ? const Color(0xFFFE4A49) : Colors.green;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: () => HapticFeedback.selectionClick(),
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.15),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isExpense ? Icons.shopping_bag : Icons.trending_up,
                    color: accentColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isExpense
                            ? 'Great for tracking your spendings'
                            : 'Keep an eye on your earnings',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_outline),
                  color: accentColor,
                  tooltip: 'Delete category',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    HapticFeedback.lightImpact();
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'Are you sure you want to remove the "${category.name}" category?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor:
                  type == CategoryType.expense ? const Color(0xFFFE4A49) : Colors.green,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete ?? false) {
      HapticFeedback.mediumImpact();
      await CategoryDb.instance.deleteCategory(category.id);
    }
  }
}

class _CategoryEmptyState extends StatelessWidget {
  const _CategoryEmptyState({
    required this.type,
    required this.onAddPressed,
  });

  final CategoryType type;
  final VoidCallback onAddPressed;

  @override
  Widget build(BuildContext context) {
    final isExpense = type == CategoryType.expense;
    final accentColor = isExpense ? const Color(0xFFFE4A49) : Colors.green;
    final icon = isExpense ? Icons.receipt_long : Icons.savings_outlined;
    final headline =
        isExpense ? 'No expense categories' : 'No income categories';
    final subtitle = isExpense
        ? 'Create categories to organize where your money goes.'
        : 'Set up income categories to track every rupee coming in.';

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(24),
            child: Icon(
              icon,
              size: 48,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            headline,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onAddPressed,
            icon: const Icon(Icons.add),
            label: const Text('Add new category'),
          ),
        ],
      ),
    );
  }
}
