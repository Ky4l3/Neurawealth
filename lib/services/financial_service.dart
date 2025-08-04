// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';

class FinancialService extends ChangeNotifier {
  // final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  UserProfile? _userProfile;
  String? _aiInsight;

  UserProfile? get userProfile => _userProfile;
  String? get aiInsight => _aiInsight;

  // Load user profile from Firestore
  Future<void> loadUserProfile(String uid) async {
    try {
      // final doc = await _firestore.collection('users').doc(uid).get();
      // if (doc.exists) {
      //   _userProfile = UserProfile.fromMap(doc.data()!);
      //   await _generateAIInsight();
      //   notifyListeners();
      // }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  // Create or update user profile
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      // await _firestore.collection('users').doc(profile.uid).set(profile.toMap());
      _userProfile = profile;
      // await _generateAIInsight();
      notifyListeners();
    } catch (e) {
      debugPrint('Error saving user profile: $e');
    }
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
        goals: _userProfile!.goals,
        bills: _userProfile!.bills,
        createdAt: _userProfile!.createdAt,
        lastUpdated: DateTime.now(),
      );
      await saveUserProfile(updatedProfile);
    }
  }

  // Add financial goal
  Future<void> addFinancialGoal(String uid, FinancialGoal goal) async {
    if (_userProfile != null) {
      final updatedGoals = List<FinancialGoal>.from(_userProfile!.goals)
        ..add(goal);
      final updatedProfile = UserProfile(
        uid: _userProfile!.uid,
        email: _userProfile!.email,
        name: _userProfile!.name,
        monthlyIncome: _userProfile!.monthlyIncome,
        monthlyExpenses: _userProfile!.monthlyExpenses,
        currentSavings: _userProfile!.currentSavings,
        goals: updatedGoals,
        bills: _userProfile!.bills,
        createdAt: _userProfile!.createdAt,
        lastUpdated: DateTime.now(),
      );
      await saveUserProfile(updatedProfile);
    }
  }

  // Update financial goal progress
  Future<void> updateFinancialGoal(String uid, String goalId, double amount) async {
    if (_userProfile != null) {
      final updatedGoals = _userProfile!.goals.map((goal) {
        if (goal.id == goalId) {
          return FinancialGoal(
            id: goal.id,
            name: goal.name,
            description: goal.description,
            targetAmount: goal.targetAmount,
            currentAmount: goal.currentAmount + amount,
            targetDate: goal.targetDate,
            category: goal.category,
            priority: goal.priority,
          );
        }
        return goal;
      }).toList();
      
      final updatedProfile = UserProfile(
        uid: _userProfile!.uid,
        email: _userProfile!.email,
        name: _userProfile!.name,
        monthlyIncome: _userProfile!.monthlyIncome,
        monthlyExpenses: _userProfile!.monthlyExpenses,
        currentSavings: _userProfile!.currentSavings,
        goals: updatedGoals,
        bills: _userProfile!.bills,
        createdAt: _userProfile!.createdAt,
        lastUpdated: DateTime.now(),
      );
      await saveUserProfile(updatedProfile);
    }
  }

  // Add bill
  Future<void> addBill(String uid, Bill bill) async {
    if (_userProfile != null) {
      final updatedBills = List<Bill>.from(_userProfile!.bills)
        ..add(bill);
      final updatedProfile = UserProfile(
        uid: _userProfile!.uid,
        email: _userProfile!.email,
        name: _userProfile!.name,
        monthlyIncome: _userProfile!.monthlyIncome,
        monthlyExpenses: _userProfile!.monthlyExpenses,
        currentSavings: _userProfile!.currentSavings,
        goals: _userProfile!.goals,
        bills: updatedBills,
        createdAt: _userProfile!.createdAt,
        lastUpdated: DateTime.now(),
      );
      await saveUserProfile(updatedProfile);
    }
  }

  // Generate AI insight based on spending patterns
  Future<void> _generateAIInsight() async {
    if (_userProfile == null) return;

    try {
      // Simple AI insight generation based on spending patterns
      final spendingPercentage = _userProfile!.monthlyExpenses / _userProfile!.monthlyIncome * 100;
      
      if (spendingPercentage > 90) {
        _aiInsight = "You're spending most of your income. Consider reviewing your expenses.";
      } else if (spendingPercentage > 70) {
        _aiInsight = "You're managing your expenses well. Keep up the good work!";
      } else {
        _aiInsight = "You're saving a good portion of your income. Great job!";
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error generating AI insight: $e');
    }
  }

  // Calculate net worth
  double get netWorth {
    if (_userProfile == null) return 0.0;
    
    final totalSavings = _userProfile!.goals.fold<double>(
      0, (sum, goal) => sum + goal.currentAmount);
    
    return _userProfile!.currentSavings + totalSavings;
  }

  // Calculate monthly balance
  double get monthlyBalance {
    if (_userProfile == null) return 0.0;
    
    return _userProfile!.monthlyIncome - _userProfile!.monthlyExpenses;
  }

  // Get upcoming bills
  List<Bill> get upcomingBills {
    if (_userProfile == null) return [];
    
    final now = DateTime.now();
    return _userProfile!.bills
        .where((bill) => bill.dueDate.isAfter(now) && !bill.isPaid)
        .toList()
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
  }

  // Get overdue bills
  List<Bill> get overdueBills {
    if (_userProfile == null) return [];
    
    final now = DateTime.now();
    return _userProfile!.bills
        .where((bill) => bill.dueDate.isBefore(now) && !bill.isPaid)
        .toList();
  }

  // Mock data for now
  Map<String, dynamic> get mockFinancialData => {
    'income': 5000,
    'expenses': 3000,
    'savings': 2000,
    'goals': [
      {'name': 'Emergency Fund', 'target': 10000, 'current': 5000},
      {'name': 'Vacation', 'target': 5000, 'current': 2000},
    ]
  };

  // Mock methods
  Future<Map<String, dynamic>> getFinancialData(String userId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return mockFinancialData;
  }

  Future<void> updateFinancialData(String userId, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Mock implementation
  }
} 