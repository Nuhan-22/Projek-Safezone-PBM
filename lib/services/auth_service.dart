import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'firestore_service.dart';
import 'notification_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AppUser?> fetchUserProfile(String uid) {
    return FirestoreService().getUserProfile(uid);
  }

  Future<AppUser?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = credential.user?.uid;
    if (uid == null) return null;
    await NotificationService.saveTokenForUser(uid);
    return fetchUserProfile(uid);
  }

  Future<AppUser?> register(String name, String email, String password) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final uid = credential.user?.uid;
    if (uid == null) return null;

    final user = AppUser(
      uid: uid,
      name: name,
      email: email,
      role: 'user',
    );

    await FirestoreService().createUserProfile(user);
    await NotificationService.saveTokenForUser(uid);
    return user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
