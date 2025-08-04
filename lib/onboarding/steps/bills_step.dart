import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../onboarding_providers.dart';
import '../glass_card.dart';
import '../../models/bill.dart';

class BillsStep extends ConsumerStatefulWidget {
  const BillsStep({super.key});

  @override
  ConsumerState<BillsStep> createState() => _BillsStepState();
}

class _BillsStepState extends ConsumerState<BillsStep> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  bool _isRecurring = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _addBill() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final bill = Bill(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        amount: double.parse(_amountController.text),
        dueDate: DateTime.now().add(const Duration(days: 30)),
        category: _categoryController.text.trim(),
        isRecurring: _isRecurring,
        createdAt: DateTime.now(),
      );

      final currentBills = ref.read(onboardingDataProvider).bills;
      final updatedBills = [...currentBills, bill];
      ref.read(onboardingDataProvider.notifier).setBills(updatedBills);

      // Save to Firestore
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'temp_user';
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'bills': updatedBills.map((b) => b.toMap()).toList()}, SetOptions(merge: true));

      // Clear form
      _nameController.clear();
      _amountController.clear();
      _categoryController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bill added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add bill: $e')),
        );
      }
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
    final bills = ref.watch(onboardingDataProvider).bills;

    return Center(
      child: GlassCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(60),
              ),
              child: const Icon(
                Icons.receipt,
                size: 60,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Add your recurring bills',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF0F766E),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Track your monthly expenses to create an accurate budget.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Bill Name',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) => val?.isEmpty == true ? 'Enter bill name' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Amount',
                      prefixText: '\$',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) {
                      if (val?.isEmpty == true) return 'Enter amount';
                      if (double.tryParse(val!) == null) return 'Enter valid amount';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (val) => val?.isEmpty == true ? 'Enter category' : null,
                  ),
                  const SizedBox(height: 16),
                  CheckboxListTile(
                    title: const Text('Recurring bill'),
                    value: _isRecurring,
                    onChanged: (value) => setState(() => _isRecurring = value!),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _addBill,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _loading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Add Bill'),
                    ),
                  ),
                ],
              ),
            ),
            if (bills.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Added Bills (${bills.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...bills.map((bill) => ListTile(
                title: Text(bill.name),
                subtitle: Text(bill.category),
                trailing: Text('\$${bill.amount.toStringAsFixed(2)}'),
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