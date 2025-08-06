import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/bill.dart';
import '../models/category.dart';
import '../models/goal.dart';

// Onboarding data model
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
}

// Step provider
final onboardingStepProvider = StateProvider<int>((ref) => 0);

// Data provider
final onboardingDataProvider = StateNotifierProvider<OnboardingDataNotifier, OnboardingData>((ref) {
  return OnboardingDataNotifier();
});

class OnboardingDataNotifier extends StateNotifier<OnboardingData> {
  OnboardingDataNotifier() : super(OnboardingData());

  void updateIncome(double income) {
    state = state.copyWith(income: income);
  }

  void addBill(Bill bill) {
    state = state.copyWith(bills: [...state.bills, bill]);
  }

  void removeBill(String billId) {
    state = state.copyWith(
      bills: state.bills.where((bill) => bill.id != billId).toList(),
    );
  }

  void addCategory(Category category) {
    state = state.copyWith(categories: [...state.categories, category]);
  }

  void removeCategory(String categoryId) {
    state = state.copyWith(
      categories: state.categories.where((category) => category.id != categoryId).toList(),
    );
  }

  void addGoal(Goal goal) {
    state = state.copyWith(goals: [...state.goals, goal]);
  }

  void removeGoal(String goalId) {
    state = state.copyWith(
      goals: state.goals.where((goal) => goal.id != goalId).toList(),
    );
  }

  void update(OnboardingData Function(OnboardingData) updater) {
    state = updater(state);
  }

  void reset() {
    state = OnboardingData();
  }
}