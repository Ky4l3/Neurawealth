import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../onboarding_providers.dart';
import '../glass_card.dart';
import '../../models/category.dart';

class CategoriesStep extends ConsumerStatefulWidget {
  const CategoriesStep({super.key});

  @override
  ConsumerState<CategoriesStep> createState() => _CategoriesStepState();
}

class _CategoriesStepState extends ConsumerState<CategoriesStep> {
  final _budgetController = TextEditingController();
  bool _loading = false;
  String? _selectedCategory;
  String? _error;

  final List<Map<String, dynamic>> _defaultCategories = [
    {'name': 'Housing', 'icon': Icons.home, 'color': Colors.blue},
    {'name': 'Transportation', 'icon': Icons.directions_car, 'color': Colors.green},
    {'name': 'Food & Dining', 'icon': Icons.restaurant, 'color': Colors.orange},
    {'name': 'Entertainment', 'icon': Icons.movie, 'color': Colors.purple},
    {'name': 'Shopping', 'icon': Icons.shopping_bag, 'color': Colors.pink},
    {'name': 'Healthcare', 'icon': Icons.medical_services, 'color': Colors.red},
    {'name': 'Utilities', 'icon': Icons.electric_bolt, 'color': Colors.yellow},
    {'name': 'Insurance', 'icon': Icons.security, 'color': Colors.indigo},
  ];

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _addCategory() async {
    if (_selectedCategory == null || _budgetController.text.isEmpty) {
      setState(() => _error = 'Please select a category and enter budget amount');
      return;
    }

    setState(() => _loading = true);

    try {
      final budget = double.parse(_budgetController.text);
      final category = Category(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _selectedCategory!,
        budgeted: budget,
      );

      final currentCategories = ref.read(onboardingDataProvider).categories;
      final updatedCategories = [...currentCategories, category];
      ref.read(onboardingDataProvider.notifier).setCategories(updatedCategories);

      // Save to Firestore
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'temp_user';
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'categories': updatedCategories.map((c) => c.toMap()).toList()}, SetOptions(merge: true));

      _budgetController.clear();
      setState(() => _selectedCategory = null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Category added successfully!')),
        );
      }
    } catch (e) {
      setState(() => _error = 'Failed to add category: $e');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _nextStep() {
    ref.read(onboardingStepProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(onboardingDataProvider).categories;

    return Center(
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.purple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.category,
                size: 60,
                color: Colors.purple,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Set up your spending categories',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F766E),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Allocate your budget across different spending categories.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _defaultCategories.map((cat) {
                final isSelected = _selectedCategory == cat['name'];
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat['name']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? cat['color'].withOpacity(0.2) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? cat['color'] : Colors.grey[300]!,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(cat['icon'], color: cat['color'], size: 20),
                        const SizedBox(width: 8),
                        Text(cat['name'], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            if (_selectedCategory != null) ...[
              TextFormField(
                controller: _budgetController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Monthly Budget for $_selectedCategory',
                  prefixText: '\$',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  errorText: _error,
                ),
                validator: (val) {
                  if (val?.isEmpty == true) return 'Enter budget amount';
                  if (double.tryParse(val!) == null) return 'Enter valid amount';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _loading ? null : _addCategory,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Add Category'),
                ),
              ),
            ],
            if (categories.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Added Categories (${categories.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...categories.map((cat) => ListTile(
                title: Text(cat.name),
                trailing: Text('\$${cat.budgeted.toStringAsFixed(2)}'),
              )),
            ],
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _nextStep,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Next', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 