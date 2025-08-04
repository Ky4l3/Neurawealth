// import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String name;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double currentSavings;
  final List<FinancialGoal> goals;
  final List<Bill> bills;
  final DateTime createdAt;
  final DateTime lastUpdated;

  UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.currentSavings,
    required this.goals,
    required this.bills,
    required this.createdAt,
    required this.lastUpdated,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      monthlyIncome: (map['monthlyIncome'] ?? 0.0).toDouble(),
      monthlyExpenses: (map['monthlyExpenses'] ?? 0.0).toDouble(),
      currentSavings: (map['currentSavings'] ?? 0.0).toDouble(),
      goals: List<FinancialGoal>.from(
        (map['goals'] ?? []).map((x) => FinancialGoal.fromMap(x)),
      ),
      bills: List<Bill>.from(
        (map['bills'] ?? []).map((x) => Bill.fromMap(x)),
      ),
      // createdAt: (map['createdAt'] as Timestamp).toDate(),
      // lastUpdated: (map['lastUpdated'] as Timestamp).toDate(),
      createdAt: DateTime.now(), // Mock for now
      lastUpdated: DateTime.now(), // Mock for now
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'monthlyIncome': monthlyIncome,
      'monthlyExpenses': monthlyExpenses,
      'currentSavings': currentSavings,
      'goals': goals.map((x) => x.toMap()).toList(),
      'bills': bills.map((x) => x.toMap()).toList(),
      'createdAt': createdAt,
      'lastUpdated': lastUpdated,
    };
  }
}

class FinancialGoal {
  final String id;
  final String name;
  final String description;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;
  final String category;
  final String priority;

  FinancialGoal({
    required this.id,
    required this.name,
    required this.description,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
    required this.category,
    required this.priority,
  });

  factory FinancialGoal.fromMap(Map<String, dynamic> map) {
    return FinancialGoal(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      targetAmount: (map['targetAmount'] ?? 0.0).toDouble(),
      currentAmount: (map['currentAmount'] ?? 0.0).toDouble(),
      // targetDate: (map['targetDate'] as Timestamp).toDate(),
      targetDate: DateTime.now(), // Mock for now
      category: map['category'] ?? '',
      priority: map['priority'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'targetDate': targetDate,
      'category': category,
      'priority': priority,
    };
  }
}

class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String category;
  final bool isPaid;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.isPaid,
  });

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      // dueDate: (map['dueDate'] as Timestamp).toDate(),
      dueDate: DateTime.now(), // Mock for now
      category: map['category'] ?? '',
      isPaid: map['isPaid'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'dueDate': dueDate,
      'category': category,
      'isPaid': isPaid,
    };
  }
} 