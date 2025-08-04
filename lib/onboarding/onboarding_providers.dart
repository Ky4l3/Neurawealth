import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bill.dart';
import '../models/category.dart';
import '../models/goal.dart';

final onboardingStepProvider = StateProvider<int>((ref) => 0);

class OnboardingData {
  final double? income;
  final List<Bill> bills;
  final List<Category> categories;
  final List<Goal> goals;

  OnboardingData({
    this.income,
    this.bills = const [],
    this.categories = const [],
    this.goals = const [],
  });

  OnboardingData copyWith({
    double? income,
    List<Bill>? bills,
    List<Category>? categories,
    List<Goal>? goals,
  }) {
    return OnboardingData(
      income: income ?? this.income,
      bills: bills ?? this.bills,
      categories: categories ?? this.categories,
      goals: goals ?? this.goals,
    );
  }

  Map<String, dynamic> toMap() => {
    'income': income,
    'bills': bills.map((b) => b.toMap()).toList(),
    'categories': categories.map((c) => c.toMap()).toList(),
    'goals': goals.map((g) => g.toMap()).toList(),
  };
}

class OnboardingDataNotifier extends StateNotifier<OnboardingData> {
  OnboardingDataNotifier() : super(OnboardingData());

  void setIncome(double income) => state = state.copyWith(income: income);
  void setBills(List<Bill> bills) => state = state.copyWith(bills: bills);
  void setCategories(List<Category> categories) => state = state.copyWith(categories: categories);
  void setGoals(List<Goal> goals) => state = state.copyWith(goals: goals);
}

final onboardingDataProvider = StateNotifierProvider<OnboardingDataNotifier, OnboardingData>((ref) {
  return OnboardingDataNotifier();
});