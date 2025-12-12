import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/user_role.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Cache the current user profile
  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;

  // Stream of user changes
  Stream<AppUser?> get userChanges {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user == null) {
        _currentUser = null;
        return null;
      }
      
      try {
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          _currentUser = AppUser.fromMap(doc.data() as Map<String, dynamic>);
          return _currentUser;
        }
      } catch (e) {
        debugPrint('Error fetching user profile: $e');
      }
      return null;
    });
  }

  // Sign Up
  Future<AppUser?> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
    String? district,
    String? block,
    String? municipality,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Create user profile in Firestore
        AppUser newUser = AppUser(
          uid: user.uid,
          email: email,
          displayName: name,
          role: role,
          district: district,
          block: block,
          municipality: municipality,
        );

        await _firestore.collection('users').doc(user.uid).set(newUser.toMap());
        _currentUser = newUser;
        return newUser;
      }
    } catch (e) {
      debugPrint('Error signing up: $e');
      rethrow;
    }
    return null;
  }

  // Sign In
  Future<AppUser?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        DocumentSnapshot doc =
            await _firestore.collection('users').doc(user.uid).get();
        if (doc.exists) {
          _currentUser = AppUser.fromMap(doc.data() as Map<String, dynamic>);
          return _currentUser;
        }
      }
    } catch (e) {
      debugPrint('Error signing in: $e');
      rethrow;
    }
    return null;
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
  }
}
