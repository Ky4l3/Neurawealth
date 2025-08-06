import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SpendingCategory {
  final String name;
  final double amount;
  final Color color;
  final double percentage;

  SpendingCategory({
    required this.name,
    required this.amount,
    required this.color,
    required this.percentage,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      'color': color.value,
      'percentage': percentage,
    };
  }

  factory SpendingCategory.fromMap(Map<String, dynamic> map) {
    return SpendingCategory(
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      color: Color(map['color'] ?? 0xFF000000),
      percentage: (map['percentage'] ?? 0.0).toDouble(),
    );
  }
}

class Analytics {
  final String id;
  final double netWorth;
  final double monthlyBalance;
  final double totalIncome;
  final double totalExpenses;
  final double totalSavings;
  final List<SpendingCategory> spendingBreakdown;
  final DateTime createdAt;
  final DateTime lastUpdated;

  Analytics({
    required this.id,
    required this.netWorth,
    required this.monthlyBalance,
    required this.totalIncome,
    required this.totalExpenses,
    required this.totalSavings,
    required this.spendingBreakdown,
    required this.createdAt,
    required this.lastUpdated,
  });

  double get savingsRate => totalIncome > 0 ? (totalSavings / totalIncome) * 100 : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'netWorth': netWorth,
      'monthlyBalance': monthlyBalance,
      'totalIncome': totalIncome,
      'totalExpenses': totalExpenses,
      'totalSavings': totalSavings,
      'spendingBreakdown': spendingBreakdown.map((c) => c.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
    };
  }

  factory Analytics.fromMap(Map<String, dynamic> map) {
    return Analytics(
      id: map['id'] ?? '',
      netWorth: (map['netWorth'] ?? 0.0).toDouble(),
      monthlyBalance: (map['monthlyBalance'] ?? 0.0).toDouble(),
      totalIncome: (map['totalIncome'] ?? 0.0).toDouble(),
      totalExpenses: (map['totalExpenses'] ?? 0.0).toDouble(),
      totalSavings: (map['totalSavings'] ?? 0.0).toDouble(),
      spendingBreakdown: (map['spendingBreakdown'] as List<dynamic>?)
          ?.map((c) => SpendingCategory.fromMap(c as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastUpdated: map['lastUpdated'] is Timestamp 
          ? (map['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Analytics copyWith({
    String? id,
    double? netWorth,
    double? monthlyBalance,
    double? totalIncome,
    double? totalExpenses,
    double? totalSavings,
    List<SpendingCategory>? spendingBreakdown,
    DateTime? createdAt,
    DateTime? lastUpdated,
  }) {
    return Analytics(
      id: id ?? this.id,
      netWorth: netWorth ?? this.netWorth,
      monthlyBalance: monthlyBalance ?? this.monthlyBalance,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpenses: totalExpenses ?? this.totalExpenses,
      totalSavings: totalSavings ?? this.totalSavings,
      spendingBreakdown: spendingBreakdown ?? this.spendingBreakdown,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class MonthlyReport {
  final String id;
  final String month;
  final double totalIncome;
  final double totalExpenses;
  final double netSavings;
  final List<SpendingCategory> spendingBreakdown;
  final DateTime createdAt;
  final double income;
  final double expenses;
  final double savings;
  final double balance;

  MonthlyReport({
    required this.id,
    required this.month,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netSavings,
    required this.spendingBreakdown,
    required this.createdAt,
    required this.income,
    required this.expenses,
    required this.savings,
    required this.balance,
  });

  double get savingsRate => totalIncome > 0 ? (netSavings / totalIncome) * 100 : 0.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'month': month,
      'totalIncome': totalIncome,
      'totalExpenses': totalExpenses,
      'netSavings': netSavings,
      'spendingBreakdown': spendingBreakdown.map((c) => c.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'income': income,
      'expenses': expenses,
      'savings': savings,
      'balance': balance,
    };
  }

  factory MonthlyReport.fromMap(Map<String, dynamic> map) {
    return MonthlyReport(
      id: map['id'] ?? '',
      month: map['month'] ?? '',
      totalIncome: (map['totalIncome'] ?? 0.0).toDouble(),
      totalExpenses: (map['totalExpenses'] ?? 0.0).toDouble(),
      netSavings: (map['netSavings'] ?? 0.0).toDouble(),
      spendingBreakdown: (map['spendingBreakdown'] as List<dynamic>?)
          ?.map((c) => SpendingCategory.fromMap(c as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      income: (map['income'] ?? 0.0).toDouble(),
      expenses: (map['expenses'] ?? 0.0).toDouble(),
      savings: (map['savings'] ?? 0.0).toDouble(),
      balance: (map['balance'] ?? 0.0).toDouble(),
    );
  }
}

class FinancialTrend {
  final String id;
  final String type;
  final double value;
  final DateTime date;
  final String period;

  FinancialTrend({
    required this.id,
    required this.type,
    required this.value,
    required this.date,
    required this.period,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'value': value,
      'date': Timestamp.fromDate(date),
      'period': period,
    };
  }

  factory FinancialTrend.fromMap(Map<String, dynamic> map) {
    return FinancialTrend(
      id: map['id'] ?? '',
      type: map['type'] ?? '',
      value: (map['value'] ?? 0.0).toDouble(),
      date: map['date'] is Timestamp 
          ? (map['date'] as Timestamp).toDate()
          : DateTime.now(),
      period: map['period'] ?? '',
    );
  }
}

class GoalProgress {
  final String goalId;
  final String goalName;
  final double targetAmount;
  final double currentAmount;
  final double progressPercentage;
  final DateTime targetDate;
  final DateTime createdAt;
  final bool isOnTrack;
  final bool isBehind;
  final int daysRemaining;

  GoalProgress({
    required this.goalId,
    required this.goalName,
    required this.targetAmount,
    required this.currentAmount,
    required this.progressPercentage,
    required this.targetDate,
    required this.createdAt,
    required this.isOnTrack,
    required this.isBehind,
    required this.daysRemaining,
  });

  Map<String, dynamic> toMap() {
    return {
      'goalId': goalId,
      'goalName': goalName,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'progressPercentage': progressPercentage,
      'targetDate': Timestamp.fromDate(targetDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'isOnTrack': isOnTrack,
      'isBehind': isBehind,
      'daysRemaining': daysRemaining,
    };
  }

  factory GoalProgress.fromMap(Map<String, dynamic> map) {
    return GoalProgress(
      goalId: map['goalId'] ?? '',
      goalName: map['goalName'] ?? '',
      targetAmount: (map['targetAmount'] ?? 0.0).toDouble(),
      currentAmount: (map['currentAmount'] ?? 0.0).toDouble(),
      progressPercentage: (map['progressPercentage'] ?? 0.0).toDouble(),
      targetDate: map['targetDate'] is Timestamp 
          ? (map['targetDate'] as Timestamp).toDate()
          : DateTime.now(),
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isOnTrack: map['isOnTrack'] ?? false,
      isBehind: map['isBehind'] ?? false,
      daysRemaining: map['daysRemaining'] ?? 0,
    );
  }
} 