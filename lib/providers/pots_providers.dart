import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/pot.dart';
import 'package:flutter/material.dart'; // Added for Colors

// Mock user subscription status
final userSubscriptionProvider = FutureProvider<bool>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));
  return false; // Free user
});

// Mock pots data
final potsProvider = FutureProvider<List<Pot>>((ref) async {
  // Simulate network delay
  await Future.delayed(const Duration(seconds: 1));
  
  return [
    Pot(
      id: '1',
      name: 'Emergency Fund',
      color: Colors.blue,
      targetAmount: 10000.0,
      currentAmount: 3500.0,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      targetDate: DateTime.now().add(const Duration(days: 180)),
      description: 'Save for unexpected expenses',
    ),
    Pot(
      id: '2',
      name: 'Vacation Fund',
      color: Colors.green,
      targetAmount: 5000.0,
      currentAmount: 1200.0,
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      targetDate: DateTime.now().add(const Duration(days: 90)),
      description: 'Save for summer vacation',
    ),
    Pot(
      id: '3',
      name: 'New Car',
      color: Colors.orange,
      targetAmount: 25000.0,
      currentAmount: 8000.0,
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      targetDate: DateTime.now().add(const Duration(days: 365)),
      description: 'Save for a new car',
    ),
  ];
});

// Dynamic pot limit based on subscription
final potLimitProvider = Provider<int>((ref) {
  final subscriptionAsync = ref.watch(userSubscriptionProvider);
  return subscriptionAsync.when(
    data: (isPremium) => isPremium ? 10 : 3,
    loading: () => 3,
    error: (_, __) => 3,
  );
});

// Calculate remaining pot slots
final remainingPotsProvider = Provider<int>((ref) {
  final limitAsync = ref.watch(potLimitProvider);
  final potsAsync = ref.watch(potsProvider);
  
  return potsAsync.when(
    data: (pots) => (limitAsync - pots.length).clamp(0, limitAsync),
    loading: () => limitAsync,
    error: (_, __) => limitAsync,
  );
});

// StateNotifier for managing pots
class PotsNotifier extends StateNotifier<AsyncValue<List<Pot>>> {
  PotsNotifier() : super(const AsyncValue.loading());

  Future<void> loadPots() async {
    state = const AsyncValue.loading();
    try {
      // Simulate loading from local storage
      await Future.delayed(const Duration(seconds: 1));
      final pots = [
        Pot(
          id: '1',
          name: 'Emergency Fund',
          color: Colors.blue,
          targetAmount: 10000.0,
          currentAmount: 3500.0,
          createdAt: DateTime.now().subtract(const Duration(days: 30)),
          targetDate: DateTime.now().add(const Duration(days: 180)),
          description: 'Save for unexpected expenses',
        ),
        Pot(
          id: '2',
          name: 'Vacation Fund',
          color: Colors.green,
          targetAmount: 5000.0,
          currentAmount: 1200.0,
          createdAt: DateTime.now().subtract(const Duration(days: 15)),
          targetDate: DateTime.now().add(const Duration(days: 90)),
          description: 'Save for summer vacation',
        ),
      ];
      state = AsyncValue.data(pots);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addPot(Pot pot) async {
    try {
      final currentPots = state.value ?? [];
      final updatedPots = [...currentPots, pot];
      state = AsyncValue.data(updatedPots);
      
      // Simulate saving to local storage
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> updatePot(Pot pot) async {
    try {
      final currentPots = state.value ?? [];
      final updatedPots = currentPots.map((p) => p.id == pot.id ? pot : p).toList();
      state = AsyncValue.data(updatedPots);
      
      // Simulate saving to local storage
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> deletePot(String potId) async {
    try {
      final currentPots = state.value ?? [];
      final updatedPots = currentPots.where((p) => p.id != potId).toList();
      state = AsyncValue.data(updatedPots);
      
      // Simulate saving to local storage
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> addToPot(String potId, double amount) async {
    try {
      final currentPots = state.value ?? [];
      final updatedPots = currentPots.map((pot) {
        if (pot.id == potId) {
          return pot.copyWith(currentAmount: pot.currentAmount + amount);
        }
        return pot;
      }).toList();
      state = AsyncValue.data(updatedPots);
      
      // Simulate saving to local storage
      await Future.delayed(const Duration(milliseconds: 500));
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }
}

final potsNotifierProvider = StateNotifierProvider<PotsNotifier, AsyncValue<List<Pot>>>((ref) {
  return PotsNotifier();
}); 