import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_profile.dart';
import '../models/bill.dart';
import '../models/goal.dart';
import '../models/analytics.dart';
import 'package:flutter/material.dart';

class FinancialService {
  UserProfile? _userProfile;

  // Load user profile
  Future<void> loadUserProfile(String uid) async {
    // This would typically load from a database or API
    // For now, we'll create a mock profile
    _userProfile = UserProfile(
      uid: uid,
      email: 'user@example.com',
      name: 'John Doe',
      monthlyIncome: 5000.0,
      monthlyExpenses: 3000.0,
      currentSavings: 10000.0,
      createdAt: DateTime.now(),
      lastUpdated: DateTime.now(),
    );
  }

  // Save user profile
  Future<void> saveUserProfile(UserProfile profile) async {
    _userProfile = profile;
    // This would typically save to a database or API
  }

  // Update monthly income
  Future<void> updateMonthlyIncome(String uid, double income) async {
    if (_userProfile != null) {
      final updatedProfile = UserProfile(
        uid: _userProfile!.uid,
        email: _userProfile!.email,
        name: _userProfile!.name,
        monthlyIncome: income,
        monthlyExpenses: _userProfile!.monthlyExpenses,
        currentSavings: _userProfile!.currentSavings,
        createdAt: _userProfile!.createdAt,
        lastUpdated: DateTime.now(),
        isPremium: _userProfile!.isPremium,
        hasCompletedOnboarding: _userProfile!.hasCompletedOnboarding,
      );
      await saveUserProfile(updatedProfile);
    }
  }

  // Calculate net worth
  double get netWorth {
    if (_userProfile == null) return 0.0;
    return _userProfile!.currentSavings;
  }

  // Calculate monthly balance
  double get monthlyBalance {
    if (_userProfile == null) return 0.0;
    return _userProfile!.monthlyIncome - _userProfile!.monthlyExpenses;
  }

  // Calculate savings rate
  double get savingsRate {
    if (_userProfile == null || _userProfile!.monthlyIncome == 0) return 0.0;
    return (monthlyBalance / _userProfile!.monthlyIncome) * 100;
  }

  // Get monthly income
  double get monthlyIncome {
    return _userProfile?.monthlyIncome ?? 0.0;
  }

  // Get monthly expenses
  double get monthlyExpenses {
    return _userProfile?.monthlyExpenses ?? 0.0;
  }

  // Get current savings
  double get currentSavings {
    return _userProfile?.currentSavings ?? 0.0;
  }

  // Generate analytics
  Analytics generateAnalytics() {
    if (_userProfile == null) {
      return Analytics(
        id: 'default',
        netWorth: 0.0,
        monthlyBalance: 0.0,
        totalIncome: 0.0,
        totalExpenses: 0.0,
        totalSavings: 0.0,
        spendingBreakdown: [],
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
      );
    }

    return Analytics(
      id: _userProfile!.uid,
      netWorth: netWorth,
      monthlyBalance: monthlyBalance,
      totalIncome: _userProfile!.monthlyIncome,
      totalExpenses: _userProfile!.monthlyExpenses,
      totalSavings: _userProfile!.currentSavings,
      spendingBreakdown: [
        // Mock spending breakdown
        SpendingCategory(
          name: 'Housing',
          amount: _userProfile!.monthlyExpenses * 0.4,
          color: const Color(0xFF4CAF50),
          percentage: 40.0,
        ),
        SpendingCategory(
          name: 'Transportation',
          amount: _userProfile!.monthlyExpenses * 0.2,
          color: const Color(0xFF2196F3),
          percentage: 20.0,
        ),
        SpendingCategory(
          name: 'Food',
          amount: _userProfile!.monthlyExpenses * 0.15,
          color: const Color(0xFFFF9800),
          percentage: 15.0,
        ),
        SpendingCategory(
          name: 'Entertainment',
          amount: _userProfile!.monthlyExpenses * 0.1,
          color: const Color(0xFF9C27B0),
          percentage: 10.0,
        ),
        SpendingCategory(
          name: 'Other',
          amount: _userProfile!.monthlyExpenses * 0.15,
          color: const Color(0xFF607D8B),
          percentage: 15.0,
        ),
      ],
      createdAt: DateTime.now(),
      lastUpdated: DateTime.now(),
    );
  }

  // Get user profile
  UserProfile? get userProfile => _userProfile;
}

// Riverpod provider
final financialServiceProvider = Provider<FinancialService>((ref) {
  return FinancialService();
}); 