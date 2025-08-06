import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/user_profile.dart';
import '../models/bill.dart';
import '../models/pot.dart';
import '../models/category.dart';
import '../models/goal.dart';
import '../models/insight.dart';
import '../models/achievement.dart';
import '../models/analytics.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  // Authentication Methods
  Future<UserCredential?> signInAnonymously() async {
    try {
      return await _auth.signInAnonymously();
    } catch (e) {
      throw Exception('Failed to sign in anonymously: $e');
    }
  }

  Future<UserCredential> signInWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      throw Exception('Failed to sign in with email and password: $e');
    }
  }

  Future<UserCredential> createUserWithEmailAndPassword(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      throw Exception('Failed to create user with email and password: $e');
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      // This would need Google Sign-In implementation
      // For now, throw an exception indicating it needs to be implemented
      throw Exception('Google Sign-In not implemented yet');
    } catch (e) {
      throw Exception('Failed to sign in with Google: $e');
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Failed to sign out: $e');
    }
  }

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // User Profile Methods
  Future<void> createUserProfile(UserProfile profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.uid)
          .set(profile.toMap());
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserProfile.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user profile: $e');
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.uid)
          .update(profile.toMap());
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  Stream<UserProfile?> getUserProfileStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? UserProfile.fromMap(doc.data()!) : null);
  }

  // Bills Methods
  Future<void> addBill(String uid, Bill bill) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('bills')
          .doc(bill.id)
          .set(bill.toMap());
    } catch (e) {
      throw Exception('Failed to add bill: $e');
    }
  }

  Future<void> updateBill(String uid, Bill bill) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('bills')
          .doc(bill.id)
          .update(bill.toMap());
    } catch (e) {
      throw Exception('Failed to update bill: $e');
    }
  }

  Future<void> deleteBill(String uid, String billId) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('bills')
          .doc(billId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete bill: $e');
    }
  }

  Stream<List<Bill>> getBillsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('bills')
        .orderBy('dueDate')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Bill.fromMap(doc.data()))
            .toList());
  }

  Future<List<Bill>> getBills(String uid) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('bills')
          .orderBy('dueDate')
          .get();
      return snapshot.docs
          .map((doc) => Bill.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get bills: $e');
    }
  }

  // Pots Methods
  Future<void> addPot(String uid, Pot pot) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('pots')
          .doc(pot.id)
          .set(pot.toMap());
    } catch (e) {
      throw Exception('Failed to add pot: $e');
    }
  }

  Future<void> updatePot(String uid, Pot pot) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('pots')
          .doc(pot.id)
          .update(pot.toMap());
    } catch (e) {
      throw Exception('Failed to update pot: $e');
    }
  }

  Future<void> deletePot(String uid, String potId) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('pots')
          .doc(potId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete pot: $e');
    }
  }

  Stream<List<Pot>> getPotsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('pots')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Pot.fromMap(doc.data()))
            .toList());
  }

  Future<List<Pot>> getPots(String uid) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('pots')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => Pot.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get pots: $e');
    }
  }

  // Categories Methods
  Future<void> addCategory(String uid, Category category) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('categories')
          .doc(category.id)
          .set(category.toMap());
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }

  Future<void> updateCategory(String uid, Category category) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('categories')
          .doc(category.id)
          .update(category.toMap());
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }

  Future<void> deleteCategory(String uid, String categoryId) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('categories')
          .doc(categoryId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }

  Stream<List<Category>> getCategoriesStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('categories')
        .orderBy('name')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Category.fromMap(doc.data()))
            .toList());
  }

  Future<List<Category>> getCategories(String uid) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('categories')
          .orderBy('name')
          .get();
      return snapshot.docs
          .map((doc) => Category.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }

  // Goals Methods
  Future<void> addGoal(String uid, Goal goal) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('goals')
          .doc(goal.id)
          .set(goal.toMap());
    } catch (e) {
      throw Exception('Failed to add goal: $e');
    }
  }

  Future<void> updateGoal(String uid, Goal goal) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('goals')
          .doc(goal.id)
          .update(goal.toMap());
    } catch (e) {
      throw Exception('Failed to update goal: $e');
    }
  }

  Future<void> deleteGoal(String uid, String goalId) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('goals')
          .doc(goalId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete goal: $e');
    }
  }

  Stream<List<Goal>> getGoalsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('goals')
        .orderBy('targetDate')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Goal.fromMap(doc.data()))
            .toList());
  }

  // Insights Methods
  Future<void> addInsight(String uid, Insight insight) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('insights')
          .doc(insight.id)
          .set(insight.toMap());
    } catch (e) {
      throw Exception('Failed to add insight: $e');
    }
  }

  Future<void> markInsightAsRead(String uid, String insightId) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('insights')
          .doc(insightId)
          .update({'isRead': true});
    } catch (e) {
      throw Exception('Failed to mark insight as read: $e');
    }
  }

  Stream<List<Insight>> getInsightsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('insights')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Insight.fromMap(doc.data()))
            .toList());
  }

  // Achievements Methods
  Future<void> addAchievement(String uid, Achievement achievement) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('achievements')
          .doc(achievement.id)
          .set(achievement.toMap());
    } catch (e) {
      throw Exception('Failed to add achievement: $e');
    }
  }

  Stream<List<Achievement>> getAchievementsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('achievements')
        .orderBy('unlockedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Achievement.fromMap(doc.data()))
            .toList());
  }

  // Analytics Methods
  Future<void> addAnalytics(String uid, Analytics analytics) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('analytics')
          .doc(analytics.id)
          .set(analytics.toMap());
    } catch (e) {
      throw Exception('Failed to add analytics: $e');
    }
  }

  Stream<Analytics?> getAnalyticsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('analytics')
        .doc('current')
        .snapshots()
        .map((doc) => doc.exists ? Analytics.fromMap(doc.data()!) : null);
  }

  // Utility Methods
  String generateId() => _uuid.v4();

  // Subscription Status
  Future<bool> isPremiumUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return doc.data()?['isPremium'] ?? false;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Transaction Methods
  Future<void> addTransaction(String uid, Map<String, dynamic> transaction) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('transactions')
          .add({
        ...transaction,
        'id': _uuid.v4(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }

  Stream<List<Map<String, dynamic>>> getTransactionsStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList());
  }
}

// Riverpod Providers
final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
}); 