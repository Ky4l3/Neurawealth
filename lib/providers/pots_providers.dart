import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/pot.dart';

// Provider for user subscription status
final userSubscriptionProvider = FutureProvider<bool>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('subscription')) {
      return doc.data()!['subscription'] == 'premium';
    }
    return false;
  } catch (e) {
    return false;
  }
});

// Provider for pots data
final potsProvider = FutureProvider<List<Pot>>((ref) async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return [];

    final doc = await FirebaseFirestore.instance
        .collection('user_profiles')
        .doc(uid)
        .get();

    if (doc.exists && doc.data()!.containsKey('pots')) {
      final potsData = doc.data()!['pots'] as List<dynamic>;
      return potsData.map((potData) => Pot.fromMap(potData as Map<String, dynamic>)).toList();
    }
    return [];
  } catch (e) {
    return [];
  }
});

// Provider for pot limit based on subscription
final potLimitProvider = Provider<int>((ref) {
  final subscriptionAsync = ref.watch(userSubscriptionProvider);
  return subscriptionAsync.when(
    data: (isPremium) => isPremium ? 999 : 3, // Free: 3 pots, Premium: unlimited
    loading: () => 3,
    error: (_, __) => 3,
  );
});

// Provider for remaining pot slots
final remainingPotsProvider = Provider<int>((ref) {
  final potsAsync = ref.watch(potsProvider);
  final limit = ref.watch(potLimitProvider);
  
  return potsAsync.when(
    data: (pots) => (limit - pots.length).clamp(0, limit),
    loading: () => limit,
    error: (_, __) => limit,
  );
});

// StateNotifier for managing pots
class PotsNotifier extends StateNotifier<AsyncValue<List<Pot>>> {
  PotsNotifier() : super(const AsyncValue.loading());

  Future<void> loadPots() async {
    state = const AsyncValue.loading();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        state = const AsyncValue.data([]);
        return;
      }

      final doc = await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .get();

      if (doc.exists && doc.data()!.containsKey('pots')) {
        final potsData = doc.data()!['pots'] as List<dynamic>;
        final pots = potsData.map((potData) => Pot.fromMap(potData as Map<String, dynamic>)).toList();
        state = AsyncValue.data(pots);
      } else {
        state = const AsyncValue.data([]);
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addPot(Pot pot) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentPots = state.value ?? [];
      final updatedPots = [...currentPots, pot];
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({
        'pots': updatedPots.map((p) => p.toMap()).toList(),
      }, SetOptions(merge: true));

      state = AsyncValue.data(updatedPots);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updatePot(Pot pot) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentPots = state.value ?? [];
      final updatedPots = currentPots.map((p) => p.id == pot.id ? pot : p).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({
        'pots': updatedPots.map((p) => p.toMap()).toList(),
      }, SetOptions(merge: true));

      state = AsyncValue.data(updatedPots);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deletePot(String potId) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentPots = state.value ?? [];
      final updatedPots = currentPots.where((p) => p.id != potId).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({
        'pots': updatedPots.map((p) => p.toMap()).toList(),
      }, SetOptions(merge: true));

      state = AsyncValue.data(updatedPots);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addToPot(String potId, double amount) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;

      final currentPots = state.value ?? [];
      final updatedPots = currentPots.map((pot) {
        if (pot.id == potId) {
          return pot.copyWith(currentAmount: pot.currentAmount + amount);
        }
        return pot;
      }).toList();
      
      await FirebaseFirestore.instance
          .collection('user_profiles')
          .doc(uid)
          .set({
        'pots': updatedPots.map((p) => p.toMap()).toList(),
      }, SetOptions(merge: true));

      state = AsyncValue.data(updatedPots);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final potsNotifierProvider = StateNotifierProvider<PotsNotifier, AsyncValue<List<Pot>>>((ref) {
  return PotsNotifier();
}); 