// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthService extends ChangeNotifier {
  // final FirebaseAuth _auth = FirebaseAuth.instance;
  // User? get user => _auth.currentUser;

  // Mock user for now
  bool get isAuthenticated => false;
  String? get userId => null;

  // Future<UserCredential?> signUp(String email, String password) async {
  //   try {
  //     UserCredential cred = await _auth.createUserWithEmailAndPassword(
  //       email: email,
  //       password: password,
  //     );
  //     await _createUserProfile(cred.user!.uid, email);
  //     return cred;
  //   } catch (e) {
  //     print('Error signing up: $e');
  //     return null;
  //   }
  // }

  // Future<UserCredential?> signIn(String email, String password) async {
  //   try {
  //     return await _auth.signInWithEmailAndPassword(
  //       email: email,
  //       password: password,
  //     );
  //   } catch (e) {
  //     print('Error signing in: $e');
  //     return null;
  //   }
  // }

  // Future<void> signOut() async {
  //   await _auth.signOut();
  // }

  // Future<void> _createUserProfile(String uid, String email) async {
  //   final doc = FirebaseFirestore.instance.collection('users').doc(uid);
  //   await doc.set({
  //     'email': email,
  //     'createdAt': FieldValue.serverTimestamp(),
  //     'lastUpdated': FieldValue.serverTimestamp(),
  //   });
  // }

  // Mock methods for now
  Future<bool> signUp(String email, String password) async {
    // Mock implementation
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  Future<bool> signIn(String email, String password) async {
    // Mock implementation
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }

  Future<void> signOut() async {
    // Mock implementation
    await Future.delayed(const Duration(milliseconds: 500));
  }
} 