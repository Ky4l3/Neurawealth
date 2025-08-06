import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/achievement.dart';

// Mock user points
final userPointsProvider = FutureProvider<int>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return 1250;
});

// Mock user level
final userLevelProvider = FutureProvider<int>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return 13;
});

// Mock user streak
final userStreakProvider = FutureProvider<int>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  return 7;
});

// Mock achievements
final userAchievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    Achievement(
      id: '1',
      title: 'First Steps',
      description: 'Complete your first budget setup',
      icon: '🎯',
      pointsReward: 100,
      isUnlocked: true,
      unlockedAt: DateTime.now().subtract(const Duration(days: 30)),
      category: 'onboarding',
    ),
    Achievement(
      id: '2',
      title: 'Saver',
      description: 'Save money for 7 consecutive days',
      icon: '💰',
      pointsReward: 200,
      isUnlocked: true,
      unlockedAt: DateTime.now().subtract(const Duration(days: 7)),
      category: 'saving',
    ),
    Achievement(
      id: '3',
      title: 'Budget Master',
      description: 'Stay within budget for a month',
      icon: '📊',
      pointsReward: 500,
      isUnlocked: false,
      category: 'budgeting',
    ),
  ];
});

// Alias for achievements provider
final achievementsProvider = userAchievementsProvider;

// Calculate level progress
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
      await Future.delayed(const Duration(seconds: 1));
      final achievements = [
        Achievement(
          id: '1',
          title: 'First Steps',
          description: 'Complete your first budget setup',
          icon: '🎯',
          pointsReward: 100,
          isUnlocked: true,
          unlockedAt: DateTime.now().subtract(const Duration(days: 30)),
          category: 'onboarding',
        ),
        Achievement(
          id: '2',
          title: 'Saver',
          description: 'Save money for 7 consecutive days',
          icon: '💰',
          pointsReward: 200,
          isUnlocked: true,
          unlockedAt: DateTime.now().subtract(const Duration(days: 7)),
          category: 'saving',
        ),
      ];
      state = AsyncValue.data(achievements);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> unlockAchievement(String achievementId) async {
    try {
      final currentAchievements = state.value ?? [];
      final updatedAchievements = currentAchievements.map((achievement) {
        if (achievement.id == achievementId) {
          return achievement.copyWith(
            isUnlocked: true,
            unlockedAt: DateTime.now(),
          );
        }
        return achievement;
      }).toList();
      state = AsyncValue.data(updatedAchievements);
      
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addPoints(int points) async {
    try {
      // Simulate adding points
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      // Handle error
    }
  }

  Future<void> updateStreak(int streak) async {
    try {
      // Simulate updating streak
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      // Handle error
    }
  }
}

final gamificationNotifierProvider = StateNotifierProvider<GamificationNotifier, AsyncValue<List<Achievement>>>((ref) {
  return GamificationNotifier();
}); 