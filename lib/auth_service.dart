import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Mock user model
class User {
  final String uid;
  final String email;
  final String displayName;

  User({
    required this.uid,
    required this.email,
    required this.displayName,
  });
}

// Mock authentication service
class AuthService {
  User? _currentUser;
  
  User? get currentUser => _currentUser;

  Future<User?> signInAnonymously() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));
    
    _currentUser = User(
      uid: 'mock_user_${DateTime.now().millisecondsSinceEpoch}',
      email: 'user@example.com',
      displayName: 'Mock User',
    );
    
    debugPrint('Mock user signed in: ${_currentUser!.uid}');
    return _currentUser;
  }

  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _currentUser = null;
    debugPrint('Mock user signed out');
  }

  Future<User?> getCurrentUser() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _currentUser;
  }
}

// Riverpod providers
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authStateProvider = StreamProvider<User?>((ref) async* {
  final authService = ref.read(authServiceProvider);
  
  // Initial state
  yield await authService.getCurrentUser();
  
  // For now, just return the current user
  // In a real app, this would be a stream of auth state changes
  yield authService.currentUser;
}); 