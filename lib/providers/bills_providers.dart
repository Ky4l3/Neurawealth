import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bill.dart';

// Mock user subscription status
final userSubscriptionProvider = FutureProvider<bool>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return false; // Free user
});

// Mock bills data
final billsProvider = FutureProvider<List<Bill>>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    Bill(
      id: '1',
      name: 'Rent',
      amount: 1200.0,
      dueDate: DateTime.now().add(const Duration(days: 5)),
      category: 'Housing',
      isPaid: false,
      frequency: 'monthly',
      notes: 'Monthly rent payment',
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
    ),
    Bill(
      id: '2',
      name: 'Electricity',
      amount: 150.0,
      dueDate: DateTime.now().add(const Duration(days: 12)),
      category: 'Utilities',
      isPaid: false,
      frequency: 'monthly',
      notes: 'Electricity bill',
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
    ),
    Bill(
      id: '3',
      name: 'Netflix',
      amount: 15.99,
      dueDate: DateTime.now().add(const Duration(days: 8)),
      category: 'Entertainment',
      isPaid: true,
      frequency: 'monthly',
      notes: 'Streaming subscription',
      createdAt: DateTime.now().subtract(const Duration(days: 20)),
    ),
  ];
});

// Overdue bills provider
final overdueBillsProvider = FutureProvider<List<Bill>>((ref) async {
  final billsAsync = ref.watch(billsProvider);
  return billsAsync.when(
    data: (bills) => bills.where((bill) => 
      bill.dueDate.isBefore(DateTime.now()) && !bill.isPaid
    ).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Bills due soon provider
final billsDueSoonProvider = FutureProvider<List<Bill>>((ref) async {
  final billsAsync = ref.watch(billsProvider);
  return billsAsync.when(
    data: (bills) => bills.where((bill) {
      final daysUntilDue = bill.dueDate.difference(DateTime.now()).inDays;
      return daysUntilDue <= 3 && daysUntilDue >= 0 && !bill.isPaid;
    }).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Remaining bills provider
final remainingBillsProvider = FutureProvider<int>((ref) async {
  final billsAsync = ref.watch(billsProvider);
  final subscriptionAsync = ref.watch(userSubscriptionProvider);
  
  return billsAsync.when(
    data: (bills) => subscriptionAsync.when(
      data: (isPremium) {
        final limit = isPremium ? 999 : 10; // Free: 10 bills, Premium: unlimited
        return (limit - bills.length).clamp(0, limit);
      },
      loading: () => 10,
      error: (_, __) => 10,
    ),
    loading: () => 10,
    error: (_, __) => 10,
  );
});

// StateNotifier for managing bills
class BillsNotifier extends StateNotifier<AsyncValue<List<Bill>>> {
  BillsNotifier() : super(const AsyncValue.loading());

  Future<void> loadBills() async {
    state = const AsyncValue.loading();
    try {
      // Simulate loading from local storage
      await Future.delayed(const Duration(seconds: 1));
      final bills = [
        Bill(
          id: '1',
          name: 'Rent',
          amount: 1200.0,
          dueDate: DateTime.now().add(const Duration(days: 5)),
          category: 'Housing',
          isPaid: false,
          frequency: 'monthly',
          notes: 'Monthly rent payment',
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
        ),
        Bill(
          id: '2',
          name: 'Electricity',
          amount: 150.0,
          dueDate: DateTime.now().add(const Duration(days: 12)),
          category: 'Utilities',
          isPaid: false,
          frequency: 'monthly',
          notes: 'Electricity bill',
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
        ),
      ];
      state = AsyncValue.data(bills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addBill(Bill bill) async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final currentBills = state.value ?? [];
      final updatedBills = [...currentBills, bill];
      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateBill(Bill bill) async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final currentBills = state.value ?? [];
      final updatedBills = currentBills.map((b) => b.id == bill.id ? bill : b).toList();
      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteBill(String billId) async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final currentBills = state.value ?? [];
      final updatedBills = currentBills.where((b) => b.id != billId).toList();
      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> markBillAsPaid(String billId) async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final currentBills = state.value ?? [];
      final updatedBills = currentBills.map((bill) {
        if (bill.id == billId) {
          return bill.copyWith(isPaid: true);
        }
        return bill;
      }).toList();
      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

// Provider for bills state management
final billsNotifierProvider = StateNotifierProvider<BillsNotifier, AsyncValue<List<Bill>>>((ref) {
  return BillsNotifier();
}); 