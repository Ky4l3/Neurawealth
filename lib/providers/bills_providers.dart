import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/bill.dart';

// Provider for user subscription status (reused from pots)
final userSubscriptionProvider = FutureProvider<bool>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('subscription')) {
      return doc.data()!['subscription'] == 'premium';
    }
    return false;
  } catch (e) {
    return false;
  }
});

// Provider for bills data
final billsProvider = FutureProvider<List<Bill>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('bills')) {
      final billsData = doc.data()!['bills'] as List<dynamic>;
      return billsData.map((billData) => Bill.fromMap(billData as Map<String, dynamic>)).toList();
    }
    return [];
  } catch (e) {
    return [];
  }
});

// Provider for bill limit based on subscription
final billLimitProvider = Provider<int>((ref) {
  final subscriptionAsync = ref.watch(userSubscriptionProvider);
  return subscriptionAsync.when(
    data: (isPremium) => isPremium ? 999 : 10, // Free: 10 bills, Premium: unlimited
    loading: () => 10,
    error: (_, __) => 10,
  );
});

// Provider for remaining bill slots
final remainingBillsProvider = Provider<int>((ref) {
  final billsAsync = ref.watch(billsProvider);
  final limit = ref.watch(billLimitProvider);
  
  return billsAsync.when(
    data: (bills) => (limit - bills.length).clamp(0, limit),
    loading: () => limit,
    error: (_, __) => limit,
  );
});

// Provider for bills due this month
final billsDueThisMonthProvider = FutureProvider<List<Bill>>((ref) async {
  final billsAsync = ref.watch(billsProvider);
  return billsAsync.when(
    data: (bills) {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);
      final endOfMonth = DateTime(now.year, now.month + 1, 0);
      
      return bills.where((bill) {
        return bill.dueDate.isAfter(startOfMonth.subtract(const Duration(days: 1))) &&
               bill.dueDate.isBefore(endOfMonth.add(const Duration(days: 1)));
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for overdue bills
final overdueBillsProvider = FutureProvider<List<Bill>>((ref) async {
  final billsAsync = ref.watch(billsProvider);
  return billsAsync.when(
    data: (bills) => bills.where((bill) => bill.isOverdue).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for bills due soon (within 3 days)
final billsDueSoonProvider = FutureProvider<List<Bill>>((ref) async {
  final billsAsync = ref.watch(billsProvider);
  return billsAsync.when(
    data: (bills) => bills.where((bill) => bill.isDueSoon).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// StateNotifier for managing bills
class BillsNotifier extends StateNotifier<AsyncValue<List<Bill>>> {
  BillsNotifier() : super(const AsyncValue.loading());

  Future<void> loadBills() async {
    state = const AsyncValue.loading();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        state = const AsyncValue.data([]);
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('bills')) {
        final billsData = doc.data()!['bills'] as List<dynamic>;
        final bills = billsData.map((billData) => Bill.fromMap(billData as Map<String, dynamic>)).toList();
        state = AsyncValue.data(bills);
      } else {
        state = const AsyncValue.data([]);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addBill(Bill bill) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentBills = state.value ?? [];
      final updatedBills = [...currentBills, bill];
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'bills': updatedBills.map((b) => b.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateBill(Bill bill) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentBills = state.value ?? [];
      final updatedBills = currentBills.map((b) => b.id == bill.id ? bill : b).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'bills': updatedBills.map((b) => b.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteBill(String billId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentBills = state.value ?? [];
      final updatedBills = currentBills.where((b) => b.id != billId).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'bills': updatedBills.map((b) => b.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> markBillAsPaid(String billId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentBills = state.value ?? [];
      final updatedBills = currentBills.map((bill) {
        if (bill.id == billId) {
          return bill.copyWith(isPaid: true);
        }
        return bill;
      }).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'bills': updatedBills.map((b) => b.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedBills);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final billsNotifierProvider = StateNotifierProvider<BillsNotifier, AsyncValue<List<Bill>>>((ref) {
  return BillsNotifier();
}); 