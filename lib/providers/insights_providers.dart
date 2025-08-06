import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/insight.dart';

// Mock insights data
final insightsProvider = FutureProvider<List<Insight>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    Insight(
      id: '1',
      title: 'Budget Optimization',
      description: 'Consider reducing your entertainment budget by 15% to meet your savings goal.',
      category: 'budgeting',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: false,
      actionText: 'Review Budget',
      actionUrl: '/budget',
      type: 'tip',
    ),
    Insight(
      id: '2',
      title: 'Emergency Fund Alert',
      description: 'Your emergency fund is below the recommended 3-month expense level.',
      category: 'savings',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: true,
      actionText: 'Boost Savings',
      actionUrl: '/savings',
      type: 'tip',
    ),
    Insight(
      id: '3',
      title: 'Spending Pattern Detected',
      description: 'You spend 40% more on weekends. Consider setting weekend spending limits.',
      category: 'spending',
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      isRead: false,
      actionText: 'Set Limits',
      actionUrl: '/limits',
      type: 'suggestion',
    ),
    Insight(
      id: '4',
      title: 'Investment Opportunity',
      description: 'With your current savings rate, you could start investing in index funds.',
      category: 'investing',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      actionText: 'Learn More',
      actionUrl: '/investing',
      type: 'suggestion',
    ),
    Insight(
      id: '5',
      title: 'Bill Payment Reminder',
      description: 'You have 3 bills due this week. Consider setting up automatic payments.',
      category: 'bills',
      createdAt: DateTime.now().subtract(const Duration(hours: 1)),
      isRead: false,
      actionText: 'Set Up Auto-Pay',
      actionUrl: '/bills',
      type: 'tip',
    ),
    Insight(
      id: '6',
      title: 'Goal Progress Update',
      description: 'You\'re 75% to your vacation fund goal. Great progress!',
      category: 'goals',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
      isRead: false,
      actionText: 'View Goals',
      actionUrl: '/goals',
      type: 'suggestion',
    ),
    Insight(
      id: '7',
      title: 'Credit Score Tip',
      description: 'Paying bills on time can improve your credit score by up to 50 points.',
      category: 'credit',
      createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
      isRead: false,
      actionText: 'Check Credit',
      actionUrl: '/credit',
      type: 'tip',
    ),
  ];
});

// Provider for unread insights
final unreadInsightsProvider = FutureProvider<List<Insight>>((ref) async {
  final insightsAsync = ref.watch(insightsProvider);
  return insightsAsync.when(
    data: (insights) => insights.where((insight) => !insight.isRead).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for insights by category
final insightsByCategoryProvider = FutureProvider.family<List<Insight>, String>((ref, category) async {
  final insightsAsync = ref.watch(insightsProvider);
  return insightsAsync.when(
    data: (insights) => insights.where((insight) => insight.category == category).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for recent insights (last 7 days)
final recentInsightsProvider = FutureProvider<List<Insight>>((ref) async {
  final insightsAsync = ref.watch(insightsProvider);
  return insightsAsync.when(
    data: (insights) {
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      return insights.where((insight) => insight.createdAt.isAfter(sevenDaysAgo)).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

// StateNotifier for managing insights
class InsightsNotifier extends StateNotifier<AsyncValue<List<Insight>>> {
  InsightsNotifier() : super(const AsyncValue.loading());

  Future<void> loadInsights() async {
    state = const AsyncValue.loading();
    try {
      await Future.delayed(const Duration(seconds: 1));
      final insights = [
        Insight(
          id: '1',
          title: 'Spending Alert',
          description: 'Your entertainment spending is 20% higher than last month. Consider reviewing your subscriptions.',
          category: 'spending',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          isRead: false,
          actionText: 'Review Subscriptions',
          actionUrl: '/subscriptions',
          type: 'alert',
        ),
        Insight(
          id: '2',
          title: 'Savings Opportunity',
          description: 'You could save \$150/month by reducing dining out expenses. Try cooking at home more often.',
          category: 'savings',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          isRead: true,
          actionText: 'Set Budget Goal',
          actionUrl: '/goals',
          type: 'tip',
        ),
      ];
      state = AsyncValue.data(insights);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> markAsRead(String insightId) async {
    try {
      final currentInsights = state.value ?? [];
      final updatedInsights = currentInsights.map((insight) {
        if (insight.id == insightId) {
          return insight.copyWith(isRead: true);
        }
        return insight;
      }).toList();
      state = AsyncValue.data(updatedInsights);
      
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addInsight(Insight insight) async {
    try {
      final currentInsights = state.value ?? [];
      final updatedInsights = [...currentInsights, insight];
      state = AsyncValue.data(updatedInsights);
      
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deleteInsight(String insightId) async {
    try {
      final currentInsights = state.value ?? [];
      final updatedInsights = currentInsights.where((i) => i.id != insightId).toList();
      state = AsyncValue.data(updatedInsights);
      
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final insightsNotifierProvider = StateNotifierProvider<InsightsNotifier, AsyncValue<List<Insight>>>((ref) {
  return InsightsNotifier();
});

// Default insights generation
List<Insight> _generateDefaultInsights() {
  return [
    Insight(
      id: 'welcome_insight',
      title: 'Welcome to NeuraWealth!',
      description: 'Start by adding your bills and creating savings pots to get personalized insights.',
      category: 'onboarding',
      type: 'tip',
      createdAt: DateTime.now(),
      isRead: false,
      actionText: 'Get Started',
      actionUrl: '/onboarding',
    ),
    Insight(
      id: 'savings_tip',
      title: 'Savings Tip',
      description: 'Try the 50/30/20 rule: 50% for needs, 30% for wants, 20% for savings.',
      category: 'savings',
      type: 'tip',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      isRead: false,
      actionText: 'Learn More',
      actionUrl: '/savings-tips',
    ),
    Insight(
      id: 'bill_reminder',
      title: 'Bill Management',
      description: 'Set up recurring bills to never miss a payment and maintain a good credit score.',
      category: 'bills',
      type: 'suggestion',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      isRead: false,
      actionText: 'Add Bills',
      actionUrl: '/bills',
    ),
  ];
}

// Smart insight generation based on user data
Insight _generateSmartInsight(String category) {
  final now = DateTime.now();
  
  switch (category) {
    case 'savings':
      return Insight(
        id: 'smart_savings_${now.millisecondsSinceEpoch}',
        title: 'Smart Savings Strategy',
        description: 'Consider automating your savings by setting up automatic transfers to your pots.',
        category: 'savings',
        type: 'suggestion',
        createdAt: now,
        isRead: false,
        actionText: 'Set Up Auto-Save',
        actionUrl: '/pots',
      );
    case 'bills':
      return Insight(
        id: 'bill_optimization_${now.millisecondsSinceEpoch}',
        title: 'Bill Optimization',
        description: 'Review your recurring bills monthly to identify potential savings opportunities.',
        category: 'bills',
        type: 'tip',
        createdAt: now,
        isRead: false,
        actionText: 'Review Bills',
        actionUrl: '/bills',
      );
    case 'budget':
      return Insight(
        id: 'budget_insight_${now.millisecondsSinceEpoch}',
        title: 'Budget Insight',
        description: 'Track your spending patterns to identify areas where you can cut back.',
        category: 'budget',
        type: 'suggestion',
        createdAt: now,
        isRead: false,
        actionText: 'View Analytics',
        actionUrl: '/analytics',
      );
    default:
      return Insight(
        id: 'general_insight_${now.millisecondsSinceEpoch}',
        title: 'Financial Wellness',
        description: 'Regular financial check-ins help you stay on track with your goals.',
        category: 'general',
        type: 'tip',
        createdAt: now,
        isRead: false,
        actionText: 'Check Dashboard',
        actionUrl: '/dashboard',
      );
  }
} 