import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/analytics.dart';
import 'package:flutter/material.dart';

// Mock monthly reports
final monthlyReportsProvider = FutureProvider<List<MonthlyReport>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    MonthlyReport(
      id: '1',
      month: 'January 2024',
      totalIncome: 5000.0,
      totalExpenses: 3200.0,
      netSavings: 1800.0,
      spendingBreakdown: [
        SpendingCategory(name: 'Housing', amount: 1200.0, color: Colors.blue, percentage: 37.5),
        SpendingCategory(name: 'Food', amount: 600.0, color: Colors.green, percentage: 18.75),
        SpendingCategory(name: 'Transportation', amount: 400.0, color: Colors.orange, percentage: 12.5),
        SpendingCategory(name: 'Entertainment', amount: 300.0, color: Colors.purple, percentage: 9.375),
        SpendingCategory(name: 'Utilities', amount: 200.0, color: Colors.red, percentage: 6.25),
        SpendingCategory(name: 'Other', amount: 500.0, color: Colors.grey, percentage: 15.625),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      income: 5000.0,
      expenses: 3200.0,
      savings: 1800.0,
      balance: 1800.0,
    ),
    MonthlyReport(
      id: '2',
      month: 'December 2023',
      totalIncome: 4800.0,
      totalExpenses: 3500.0,
      netSavings: 1300.0,
      spendingBreakdown: [
        SpendingCategory(name: 'Housing', amount: 1200.0, color: Colors.blue, percentage: 34.29),
        SpendingCategory(name: 'Food', amount: 700.0, color: Colors.green, percentage: 20.0),
        SpendingCategory(name: 'Transportation', amount: 450.0, color: Colors.orange, percentage: 12.86),
        SpendingCategory(name: 'Entertainment', amount: 350.0, color: Colors.purple, percentage: 10.0),
        SpendingCategory(name: 'Utilities', amount: 250.0, color: Colors.red, percentage: 7.14),
        SpendingCategory(name: 'Other', amount: 550.0, color: Colors.grey, percentage: 15.71),
      ],
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      income: 4800.0,
      expenses: 3500.0,
      savings: 1300.0,
      balance: 1300.0,
    ),
  ];
});

// Current month report provider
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

// Spending categories provider
final spendingCategoriesProvider = FutureProvider<List<SpendingCategory>>((ref) async {
  final currentReportAsync = ref.watch(currentMonthReportProvider);
  return currentReportAsync.when(
    data: (report) => report?.spendingBreakdown ?? [],
    loading: () => [],
    error: (_, __) => [],
  );
});

// Savings rate provider
final savingsRateProvider = FutureProvider<double>((ref) async {
  final currentReportAsync = ref.watch(currentMonthReportProvider);
  return currentReportAsync.when(
    data: (report) => report?.savingsRate ?? 0.0,
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Mock financial trends
final financialTrendsProvider = FutureProvider<List<FinancialTrend>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    FinancialTrend(
      id: '1',
      type: 'income',
      value: 5000.0,
      date: DateTime.now().subtract(const Duration(days: 30)),
      period: 'monthly',
    ),
    FinancialTrend(
      id: '2',
      type: 'expenses',
      value: 3200.0,
      date: DateTime.now().subtract(const Duration(days: 30)),
      period: 'monthly',
    ),
    FinancialTrend(
      id: '3',
      type: 'savings',
      value: 1800.0,
      date: DateTime.now().subtract(const Duration(days: 30)),
      period: 'monthly',
    ),
  ];
});

// Mock goal progress
final goalProgressProvider = FutureProvider<List<GoalProgress>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    GoalProgress(
      goalId: '1',
      goalName: 'Emergency Fund',
      targetAmount: 10000.0,
      currentAmount: 3500.0,
      progressPercentage: 35.0,
      targetDate: DateTime.now().add(const Duration(days: 180)),
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      isOnTrack: true,
      isBehind: false,
      daysRemaining: 180,
    ),
    GoalProgress(
      goalId: '2',
      goalName: 'Vacation Fund',
      targetAmount: 5000.0,
      currentAmount: 1200.0,
      progressPercentage: 24.0,
      targetDate: DateTime.now().add(const Duration(days: 90)),
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      isOnTrack: false,
      isBehind: true,
      daysRemaining: 90,
    ),
  ];
});

// StateNotifier for managing analytics
class AnalyticsNotifier extends StateNotifier<AsyncValue<List<MonthlyReport>>> {
  AnalyticsNotifier() : super(const AsyncValue.loading());

  Future<void> loadMonthlyReports() async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(seconds: 1));
      final reports = [
        MonthlyReport(
          id: '1',
          month: 'January 2024',
          totalIncome: 5000.0,
          totalExpenses: 3200.0,
          netSavings: 1800.0,
          spendingBreakdown: [
            SpendingCategory(name: 'Housing', amount: 1200.0, color: Colors.blue, percentage: 37.5),
            SpendingCategory(name: 'Food', amount: 600.0, color: Colors.green, percentage: 18.75),
            SpendingCategory(name: 'Transportation', amount: 400.0, color: Colors.orange, percentage: 12.5),
          ],
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
          income: 5000.0,
          expenses: 3200.0,
          savings: 1800.0,
          balance: 1800.0,
        ),
      ];
      state = AsyncValue.data(reports);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addMonthlyReport(MonthlyReport report) async {
    try {
      final currentReports = state.value ?? [];
      final updatedReports = [...currentReports, report];
      state = AsyncValue.data(updatedReports);
      
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updateMonthlyReport(MonthlyReport report) async {
    try {
      final currentReports = state.value ?? [];
      final updatedReports = currentReports.map((r) => r.id == report.id ? report : r).toList();
      state = AsyncValue.data(updatedReports);
      
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final analyticsNotifierProvider = StateNotifierProvider<AnalyticsNotifier, AsyncValue<List<MonthlyReport>>>((ref) {
  return AnalyticsNotifier();
}); 