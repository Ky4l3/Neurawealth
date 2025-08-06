import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String name;
  final double monthlyIncome;
  final double monthlyExpenses;
  final double currentSavings;
  final DateTime createdAt;
  final DateTime lastUpdated;
  final bool isPremium;
  final bool hasCompletedOnboarding;

  UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.currentSavings,
    required this.createdAt,
    required this.lastUpdated,
    this.isPremium = false,
    this.hasCompletedOnboarding = false,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      monthlyIncome: (map['monthlyIncome'] ?? 0.0).toDouble(),
      monthlyExpenses: (map['monthlyExpenses'] ?? 0.0).toDouble(),
      currentSavings: (map['currentSavings'] ?? 0.0).toDouble(),
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      lastUpdated: map['lastUpdated'] is Timestamp 
          ? (map['lastUpdated'] as Timestamp).toDate()
          : DateTime.now(),
      isPremium: map['isPremium'] ?? false,
      hasCompletedOnboarding: map['hasCompletedOnboarding'] ?? false,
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
      'createdAt': Timestamp.fromDate(createdAt),
      'lastUpdated': Timestamp.fromDate(lastUpdated),
      'isPremium': isPremium,
      'hasCompletedOnboarding': hasCompletedOnboarding,
    };
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? name,
    double? monthlyIncome,
    double? monthlyExpenses,
    double? currentSavings,
    DateTime? createdAt,
    DateTime? lastUpdated,
    bool? isPremium,
    bool? hasCompletedOnboarding,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      monthlyExpenses: monthlyExpenses ?? this.monthlyExpenses,
      currentSavings: currentSavings ?? this.currentSavings,
      createdAt: createdAt ?? this.createdAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      isPremium: isPremium ?? this.isPremium,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }
} 