import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/achievement.dart';

// Provider for user points
final userPointsProvider = FutureProvider<int>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 0;

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('points')) {
      return doc.data()!['points'] ?? 0;
    }
    return 0;
  } catch (e) {
    return 0;
  }
});

// Provider for user streak
final userStreakProvider = FutureProvider<int>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 0;

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('streak')) {
      return doc.data()!['streak'] ?? 0;
    }
    return 0;
  } catch (e) {
    return 0;
  }
});

// Provider for achievements
final achievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('achievements')) {
      final achievementsData = doc.data()!['achievements'] as List<dynamic>;
      return achievementsData.map((achievementData) => Achievement.fromMap(achievementData as Map<String, dynamic>)).toList();
    }
    return _getDefaultAchievements();
  } catch (e) {
    return _getDefaultAchievements();
  }
});

// Provider for unlocked achievements
final unlockedAchievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  final achievementsAsync = ref.watch(achievementsProvider);
  return achievementsAsync.when(
    data: (achievements) => achievements.where((achievement) => achievement.isUnlocked).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Provider for total points earned
final totalPointsProvider = FutureProvider<int>((ref) async {
  final achievementsAsync = ref.watch(unlockedAchievementsProvider);
  return achievementsAsync.when(
    data: (achievements) => achievements.fold<int>(0, (sum, achievement) => sum + achievement.points),
    loading: () => 0,
    error: (_, __) => 0,
  );
});

// Provider for user level
final userLevelProvider = FutureProvider<int>((ref) async {
  final pointsAsync = ref.watch(userPointsProvider);
  return pointsAsync.when(
    data: (points) => (points / 100).floor() + 1, // Level up every 100 points
    loading: () => 1,
    error: (_, __) => 1,
  );
});

// Provider for progress to next level
final levelProgressProvider = FutureProvider<double>((ref) async {
  final pointsAsync = ref.watch(userPointsProvider);
  final levelAsync = ref.watch(userLevelProvider);
  
  return pointsAsync.when(
    data: (points) => levelAsync.when(
      data: (level) {
        final pointsForCurrentLevel = (level - 1) * 100;
        final pointsForNextLevel = level * 100;
        final progress = (points - pointsForCurrentLevel) / (pointsForNextLevel - pointsForCurrentLevel);
        return progress.clamp(0.0, 1.0);
      },
      loading: () => 0.0,
      error: (_, __) => 0.0,
    ),
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// StateNotifier for managing achievements
class GamificationNotifier extends StateNotifier<AsyncValue<List<Achievement>>> {
  GamificationNotifier() : super(const AsyncValue.loading());

  Future<void> loadAchievements() async {
    state = const AsyncValue.loading();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        state = AsyncValue.data(_getDefaultAchievements());
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('achievements')) {
        final achievementsData = doc.data()!['achievements'] as List<dynamic>;
        final achievements = achievementsData.map((achievementData) => Achievement.fromMap(achievementData as Map<String, dynamic>)).toList();
        state = AsyncValue.data(achievements);
      } else {
        state = AsyncValue.data(_getDefaultAchievements());
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateAchievementProgress(String achievementId, int progress) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentAchievements = state.value ?? [];
      final updatedAchievements = currentAchievements.map((achievement) {
        if (achievement.id == achievementId) {
          final newProgress = achievement.progress + progress;
          final isUnlocked = newProgress >= achievement.target && !achievement.isUnlocked;
          return achievement.copyWith(
            progress: newProgress,
            isUnlocked: isUnlocked,
            unlockedAt: isUnlocked ? DateTime.now() : achievement.unlockedAt,
          );
        }
        return achievement;
      }).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'achievements': updatedAchievements.map((a) => a.toMap()).toList()}, SetOptions(merge: true));

      state = AsyncValue.data(updatedAchievements);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addPoints(int points) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .get();

      final currentPoints = doc.exists ? (doc.data()!['points'] ?? 0) : 0;
      final newPoints = currentPoints + points;

      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'points': newPoints}, SetOptions(merge: true));
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateStreak(int streak) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({'streak': streak}, SetOptions(merge: true));
    } catch (e) {
      // Handle error
    }
  }
}

final gamificationNotifierProvider = StateNotifierProvider<GamificationNotifier, AsyncValue<List<Achievement>>>((ref) {
  return GamificationNotifier();
});

// Default achievements list
List<Achievement> _getDefaultAchievements() {
  return [
    Achievement(
      id: 'first_bill',
      title: 'First Bill',
      description: 'Add your first bill to the tracker',
      icon: 'receipt',
      points: 50,
      category: 'bills',
      target: 1,
    ),
    Achievement(
      id: 'bill_master',
      title: 'Bill Master',
      description: 'Add 10 bills to your tracker',
      icon: 'receipt_long',
      points: 200,
      category: 'bills',
      target: 10,
    ),
    Achievement(
      id: 'first_pot',
      title: 'First Pot',
      description: 'Create your first savings pot',
      icon: 'savings',
      points: 100,
      category: 'savings',
      target: 1,
    ),
    Achievement(
      id: 'savings_champion',
      title: 'Savings Champion',
      description: 'Create 5 savings pots',
      icon: 'savings',
      points: 300,
      category: 'savings',
      target: 5,
    ),
    Achievement(
      id: 'goal_reached',
      title: 'Goal Reached',
      description: 'Complete your first savings goal',
      icon: 'flag',
      points: 500,
      category: 'savings',
      target: 1,
    ),
    Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Maintain a 7-day streak',
      icon: 'local_fire_department',
      points: 150,
      category: 'streaks',
      target: 7,
    ),
    Achievement(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Maintain a 30-day streak',
      icon: 'local_fire_department',
      points: 500,
      category: 'streaks',
      target: 30,
    ),
    Achievement(
      id: 'points_1000',
      title: 'Point Collector',
      description: 'Earn 1000 points',
      icon: 'stars',
      points: 1000,
      category: 'points',
      target: 1000,
    ),
    Achievement(
      id: 'points_5000',
      title: 'Point Master',
      description: 'Earn 5000 points',
      icon: 'stars',
      points: 2000,
      category: 'points',
      target: 5000,
    ),
    Achievement(
      id: 'early_bird',
      title: 'Early Bird',
      description: 'Complete onboarding',
      icon: 'wb_sunny',
      points: 100,
      category: 'onboarding',
      target: 1,
    ),
  ];
} 