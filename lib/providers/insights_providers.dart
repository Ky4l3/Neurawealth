import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/insight.dart';

// Provider for insights
final insightsProvider = FutureProvider<List<Insight>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('insights')) {
      final insightsData = doc.data()!['insights'] as List<dynamic>;
      return insightsData.map((insightData) => Insight.fromMap(insightData as Map<String, dynamic>)).toList();
    }
    return _generateDefaultInsights();
  } catch (e) {
    return _generateDefaultInsights();
  }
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
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        state = AsyncValue.data(_generateDefaultInsights());
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('insights')) {
        final insightsData = doc.data()!['insights'] as List<dynamic>;
        final insights = insightsData.map((insightData) => Insight.fromMap(insightData as Map<String, dynamic>)).toList();
        state = AsyncValue.data(insights);
      } else {
        state = AsyncValue.data(_generateDefaultInsights());
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> markAsRead(String insightId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentInsights = state.value ?? [];
      final updatedInsights = currentInsights.map((insight) {
        if (insight.id == insightId) {
          return insight.copyWith(isRead: true);
        }
        return insight;
      }).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'insights': updatedInsights.map((i) => i.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedInsights);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addInsight(Insight insight) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentInsights = state.value ?? [];
      final updatedInsights = [...currentInsights, insight];
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'insights': updatedInsights.map((i) => i.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedInsights);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> generateSmartInsight(String category) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final insight = _generateSmartInsight(category);
      await addInsight(insight);
    } catch (e) {
      // Handle error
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
    ),
    Insight(
      id: 'savings_tip',
      title: 'Savings Tip',
      description: 'Try the 50/30/20 rule: 50% for needs, 30% for wants, 20% for savings.',
      category: 'savings',
      type: 'tip',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Insight(
      id: 'bill_reminder',
      title: 'Bill Management',
      description: 'Set up recurring bills to never miss a payment and maintain a good credit score.',
      category: 'bills',
      type: 'suggestion',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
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
      );
    case 'bills':
      return Insight(
        id: 'bill_optimization_${now.millisecondsSinceEpoch}',
        title: 'Bill Optimization',
        description: 'Review your recurring bills monthly to identify potential savings opportunities.',
        category: 'bills',
        type: 'tip',
        createdAt: now,
      );
    case 'budget':
      return Insight(
        id: 'budget_insight_${now.millisecondsSinceEpoch}',
        title: 'Budget Insight',
        description: 'Track your spending patterns to identify areas where you can cut back.',
        category: 'budget',
        type: 'suggestion',
        createdAt: now,
      );
    default:
      return Insight(
        id: 'general_insight_${now.millisecondsSinceEpoch}',
        title: 'Financial Wellness',
        description: 'Regular financial check-ins help you stay on track with your goals.',
        category: 'general',
        type: 'tip',
        createdAt: now,
      );
  }
} 