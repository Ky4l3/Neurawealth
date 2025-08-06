import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firebase_service.dart';
import '../models/user_profile.dart';
import '../models/bill.dart';
import '../models/category.dart';
import '../models/pot.dart';

// Real data for dashboard
class DashboardData {
  final double netWorth;
  final double monthlyBalance;
  final Map<String, double> spendingBreakdown;
  final String dailyTip;

  DashboardData({
    required this.netWorth,
    required this.monthlyBalance,
    required this.spendingBreakdown,
    required this.dailyTip,
  });
}

// Refresh trigger for dashboard
final dashboardRefreshProvider = StateProvider<int>((ref) => 0);

// Real dashboard data provider
final dashboardDataProvider = FutureProvider<DashboardData>((ref) async {
  // Watch refresh trigger
  ref.watch(dashboardRefreshProvider);
  
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    return DashboardData(
      netWorth: 0.0,
      monthlyBalance: 0.0,
      spendingBreakdown: {},
      dailyTip: 'Welcome to NeuraWealth! Complete your profile to get started.',
    );
  }

  final firebaseService = ref.read(firebaseServiceProvider);
  
  try {
    // Get user profile
    final userProfile = await firebaseService.getUserProfile(user.uid);
    if (userProfile == null) {
      return DashboardData(
        netWorth: 0.0,
        monthlyBalance: 0.0,
        spendingBreakdown: {},
        dailyTip: 'Complete your profile to get personalized insights.',
      );
    }

    // Get bills and categories
    final bills = await firebaseService.getBills(user.uid);
    final categories = await firebaseService.getCategories(user.uid);
    final pots = await firebaseService.getPots(user.uid);

    // Calculate net worth (savings + pots)
    final totalSavings = userProfile.currentSavings;
    final totalPots = pots.fold(0.0, (sum, pot) => sum + pot.currentAmount);
    final netWorth = totalSavings + totalPots;

    // Calculate monthly balance
    final totalExpenses = bills.fold(0.0, (sum, bill) => sum + bill.amount);
    final monthlyBalance = userProfile.monthlyIncome - totalExpenses;

    // Calculate spending breakdown from categories
    final spendingBreakdown = <String, double>{};
    for (final category in categories) {
      spendingBreakdown[category.name] = category.budget;
    }

    // Generate daily tip based on data
    String dailyTip = 'Welcome to NeuraWealth!';
    if (monthlyBalance < 0) {
      dailyTip = 'Your expenses exceed your income. Consider reviewing your budget.';
    } else if (monthlyBalance > 0) {
      dailyTip = 'Great job! You\'re saving money this month.';
    }

    return DashboardData(
      netWorth: netWorth,
      monthlyBalance: monthlyBalance,
      spendingBreakdown: spendingBreakdown,
      dailyTip: dailyTip,
    );
  } catch (e) {
    return DashboardData(
      netWorth: 0.0,
      monthlyBalance: 0.0,
      spendingBreakdown: {},
      dailyTip: 'Unable to load data. Please try again.',
    );
  }
});

// Individual data providers
final netWorthProvider = FutureProvider<double>((ref) async {
  ref.watch(dashboardRefreshProvider);
  final dashboardData = await ref.read(dashboardDataProvider.future);
  return dashboardData.netWorth;
});

final monthlyBalanceProvider = FutureProvider<double>((ref) async {
  ref.watch(dashboardRefreshProvider);
  final dashboardData = await ref.read(dashboardDataProvider.future);
  return dashboardData.monthlyBalance;
});

final spendingBreakdownProvider = FutureProvider<Map<String, double>>((ref) async {
  ref.watch(dashboardRefreshProvider);
  final dashboardData = await ref.read(dashboardDataProvider.future);
  return dashboardData.spendingBreakdown;
});

final dailyTipProvider = FutureProvider<String>((ref) async {
  ref.watch(dashboardRefreshProvider);
  final dashboardData = await ref.read(dashboardDataProvider.future);
  return dashboardData.dailyTip;
}); 