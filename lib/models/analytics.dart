import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SpendingCategory {
  final String name;
  final double amount;
  final double percentage;
  final Color color;

  SpendingCategory({
    required this.name,
    required this.amount,
    required this.percentage,
    required this.color,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      'percentage': percentage,
      'color': color.value,
    };
  }

  factory SpendingCategory.fromMap(Map<String, dynamic> map) {
    return SpendingCategory(
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      percentage: (map['percentage'] ?? 0).toDouble(),
      color: Color(map['color'] ?? 0xFF000000),
    );
  }
}

class MonthlyReport {
  final String month;
  final double income;
  final double expenses;
  final double savings;
  final double netWorth;
  final List<SpendingCategory> categories;

  MonthlyReport({
    required this.month,
    required this.income,
    required this.expenses,
    required this.savings,
    required this.netWorth,
    required this.categories,
  });

  double get balance => income - expenses;
  double get savingsRate => income > 0 ? (savings / income) * 100 : 0;

  Map<String, dynamic> toMap() {
    return {
      'month': month,
      'income': income,
      'expenses': expenses,
      'savings': savings,
      'netWorth': netWorth,
      'categories': categories.map((c) => c.toMap()).toList(),
    };
  }

  factory MonthlyReport.fromMap(Map<String, dynamic> map) {
    return MonthlyReport(
      month: map['month'] ?? '',
      income: (map['income'] ?? 0).toDouble(),
      expenses: (map['expenses'] ?? 0).toDouble(),
      savings: (map['savings'] ?? 0).toDouble(),
      netWorth: (map['netWorth'] ?? 0).toDouble(),
      categories: (map['categories'] as List<dynamic>?)
          ?.map((c) => SpendingCategory.fromMap(c as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}

class FinancialTrend {
  final DateTime date;
  final double value;
  final String type; // 'income', 'expenses', 'savings', 'netWorth'

  FinancialTrend({
    required this.date,
    required this.value,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'value': value,
      'type': type,
    };
  }

  factory FinancialTrend.fromMap(Map<String, dynamic> map) {
    return FinancialTrend(
      date: (map['date'] as Timestamp).toDate(),
      value: (map['value'] ?? 0).toDouble(),
      type: map['type'] ?? '',
    );
  }
}

class GoalProgress {
  final String goalName;
  final double currentAmount;
  final double targetAmount;
  final DateTime targetDate;
  final double progressPercentage;

  GoalProgress({
    required this.goalName,
    required this.currentAmount,
    required this.targetAmount,
    required this.targetDate,
    required this.progressPercentage,
  });

  bool get isOnTrack => progressPercentage >= 80;
  bool get isBehind => progressPercentage < 50;
  int get daysRemaining => targetDate.difference(DateTime.now()).inDays;

  Map<String, dynamic> toMap() {
    return {
      'goalName': goalName,
      'currentAmount': currentAmount,
      'targetAmount': targetAmount,
      'targetDate': Timestamp.fromDate(targetDate),
      'progressPercentage': progressPercentage,
    };
  }

  factory GoalProgress.fromMap(Map<String, dynamic> map) {
    return GoalProgress(
      goalName: map['goalName'] ?? '',
      currentAmount: (map['currentAmount'] ?? 0).toDouble(),
      targetAmount: (map['targetAmount'] ?? 0).toDouble(),
      targetDate: (map['targetDate'] as Timestamp).toDate(),
      progressPercentage: (map['progressPercentage'] ?? 0).toDouble(),
    );
  }
} 