import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/analytics.dart';

// Provider for monthly reports
final monthlyReportsProvider = FutureProvider<List<MonthlyReport>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('monthlyReports')) {
      final reportsData = doc.data()!['monthlyReports'] as List<dynamic>;
      return reportsData.map((reportData) => MonthlyReport.fromMap(reportData as Map<String, dynamic>)).toList();
    }
    return _generateMockReports();
  } catch (e) {
    return _generateMockReports();
  }
});

// Provider for current month report
final currentMonthReportProvider = FutureProvider<MonthlyReport?>((ref) async {
  final reportsAsync = ref.watch(monthlyReportsProvider);
  return reportsAsync.when(
    data: (reports) {
      final currentMonth = DateTime.now().month;
      final currentYear = DateTime.now().year;
      return reports.where((report) {
        final reportDate = DateTime.parse('${report.month}-01');
        return reportDate.month == currentMonth && reportDate.year == currentYear;
      }).firstOrNull;
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

// Provider for spending categories
final spendingCategoriesProvider = FutureProvider<List<SpendingCategory>>((ref) async {
  final currentReportAsync = ref.watch(currentMonthReportProvider);
  return currentReportAsync.when(
    data: (report) => report?.categories ?? _generateMockCategories(),
    loading: () => _generateMockCategories(),
    error: (_, __) => _generateMockCategories(),
  );
});

// Provider for financial trends
final financialTrendsProvider = FutureProvider<List<FinancialTrend>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('financialTrends')) {
      final trendsData = doc.data()!['financialTrends'] as List<dynamic>;
      return trendsData.map((trendData) => FinancialTrend.fromMap(trendData as Map<String, dynamic>)).toList();
    }
    return _generateMockTrends();
  } catch (e) {
    return _generateMockTrends();
  }
});

// Provider for goal progress
final goalProgressProvider = FutureProvider<List<GoalProgress>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('goalProgress')) {
      final progressData = doc.data()!['goalProgress'] as List<dynamic>;
      return progressData.map((progressData) => GoalProgress.fromMap(progressData as Map<String, dynamic>)).toList();
    }
    return _generateMockGoalProgress();
  } catch (e) {
    return _generateMockGoalProgress();
  }
});

// Provider for savings rate
final savingsRateProvider = FutureProvider<double>((ref) async {
  final currentReportAsync = ref.watch(currentMonthReportProvider);
  return currentReportAsync.when(
    data: (report) => report?.savingsRate ?? 0.0,
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Provider for expense breakdown
final expenseBreakdownProvider = FutureProvider<Map<String, double>>((ref) async {
  final categoriesAsync = ref.watch(spendingCategoriesProvider);
  return categoriesAsync.when(
    data: (categories) {
      final breakdown = <String, double>{};
      for (final category in categories) {
        breakdown[category.name] = category.amount;
      }
      return breakdown;
    },
    loading: () => {},
    error: (_, __) => {},
  );
});

// StateNotifier for managing analytics
class AnalyticsNotifier extends StateNotifier<AsyncValue<List<MonthlyReport>>> {
  AnalyticsNotifier() : super(const AsyncValue.loading());

  Future<void> loadReports() async {
    state = const AsyncValue.loading();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        state = AsyncValue.data(_generateMockReports());
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('monthlyReports')) {
        final reportsData = doc.data()!['monthlyReports'] as List<dynamic>;
        final reports = reportsData.map((reportData) => MonthlyReport.fromMap(reportData as Map<String, dynamic>)).toList();
        state = AsyncValue.data(reports);
      } else {
        state = AsyncValue.data(_generateMockReports());
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addReport(MonthlyReport report) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentReports = state.value ?? [];
      final updatedReports = [...currentReports, report];
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'monthlyReports': updatedReports.map((r) => r.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedReports);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final analyticsNotifierProvider = StateNotifierProvider<AnalyticsNotifier, AsyncValue<List<MonthlyReport>>>((ref) {
  return AnalyticsNotifier();
});

// Mock data generation
List<MonthlyReport> _generateMockReports() {
  return [
    MonthlyReport(
      month: '2024-01',
      income: 5000,
      expenses: 3200,
      savings: 1800,
      netWorth: 12500,
      categories: _generateMockCategories(),
    ),
    MonthlyReport(
      month: '2024-02',
      income: 5200,
      expenses: 3100,
      savings: 2100,
      netWorth: 14600,
      categories: _generateMockCategories(),
    ),
  ];
}

List<SpendingCategory> _generateMockCategories() {
  return [
    SpendingCategory(
      name: 'Housing',
      amount: 1200,
      percentage: 37.5,
      color: const Color(0xFF2196F3),
    ),
    SpendingCategory(
      name: 'Food',
      amount: 600,
      percentage: 18.8,
      color: const Color(0xFF4CAF50),
    ),
    SpendingCategory(
      name: 'Transportation',
      amount: 400,
      percentage: 12.5,
      color: const Color(0xFFFF9800),
    ),
    SpendingCategory(
      name: 'Entertainment',
      amount: 300,
      percentage: 9.4,
      color: const Color(0xFF9C27B0),
    ),
    SpendingCategory(
      name: 'Utilities',
      amount: 250,
      percentage: 7.8,
      color: const Color(0xFF607D8B),
    ),
    SpendingCategory(
      name: 'Other',
      amount: 450,
      percentage: 14.0,
      color: const Color(0xFF795548),
    ),
  ];
}

List<FinancialTrend> _generateMockTrends() {
  final now = DateTime.now();
  return [
    FinancialTrend(date: now.subtract(const Duration(days: 30)), value: 5000, type: 'income'),
    FinancialTrend(date: now.subtract(const Duration(days: 20)), value: 5200, type: 'income'),
    FinancialTrend(date: now.subtract(const Duration(days: 10)), value: 4800, type: 'income'),
    FinancialTrend(date: now, value: 5000, type: 'income'),
    FinancialTrend(date: now.subtract(const Duration(days: 30)), value: 3200, type: 'expenses'),
    FinancialTrend(date: now.subtract(const Duration(days: 20)), value: 3100, type: 'expenses'),
    FinancialTrend(date: now.subtract(const Duration(days: 10)), value: 3300, type: 'expenses'),
    FinancialTrend(date: now, value: 3200, type: 'expenses'),
  ];
}

List<GoalProgress> _generateMockGoalProgress() {
  return [
    GoalProgress(
      goalName: 'Emergency Fund',
      currentAmount: 8000,
      targetAmount: 10000,
      targetDate: DateTime.now().add(const Duration(days: 60)),
      progressPercentage: 80.0,
    ),
    GoalProgress(
      goalName: 'Vacation Fund',
      currentAmount: 2000,
      targetAmount: 5000,
      targetDate: DateTime.now().add(const Duration(days: 120)),
      progressPercentage: 40.0,
    ),
    GoalProgress(
      goalName: 'Car Down Payment',
      currentAmount: 15000,
      targetAmount: 20000,
      targetDate: DateTime.now().add(const Duration(days: 180)),
      progressPercentage: 75.0,
    ),
  ];
} 