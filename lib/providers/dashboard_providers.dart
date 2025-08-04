import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

final dailyTipProvider = FutureProvider<String?>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    
    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();
    
    if (doc.exists && doc.data()!.containsKey('daily_tip')) {
      return doc.data()!['daily_tip'];
    }
    return null;
  } catch (e) {
    return null;
  }
});

final netWorthProvider = FutureProvider<double>((ref) async {
  // Mock data - in real app, this would fetch from Firestore
  await Future.delayed(const Duration(milliseconds: 500));
  return 12450.0;
});

final monthlyBalanceProvider = FutureProvider<double>((ref) async {
  // Mock data - in real app, this would fetch from Firestore
  await Future.delayed(const Duration(milliseconds: 500));
  return 2150.0;
});

final spendingBreakdownProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  // Mock data - in real app, this would fetch from Firestore
  await Future.delayed(const Duration(milliseconds: 500));
  return [
    {'name': 'Housing', 'amount': 1200, 'color': 'blue', 'percentage': 42.1},
    {'name': 'Food & Dining', 'amount': 450, 'color': 'orange', 'percentage': 15.8},
    {'name': 'Transportation', 'amount': 300, 'color': 'green', 'percentage': 10.5},
    {'name': 'Entertainment', 'amount': 200, 'color': 'purple', 'percentage': 7.0},
    {'name': 'Shopping', 'amount': 150, 'color': 'pink', 'percentage': 5.3},
    {'name': 'Utilities', 'amount': 150, 'color': 'yellow', 'percentage': 5.3},
    {'name': 'Healthcare', 'amount': 100, 'color': 'red', 'percentage': 3.5},
    {'name': 'Other', 'amount': 300, 'color': 'grey', 'percentage': 10.5},
  ];
});

final dashboardRefreshProvider = StateProvider<int>((ref) => 0);

final refreshDashboardProvider = Provider<void>((ref) {
  ref.read(dashboardRefreshProvider.notifier).state++;
}); 