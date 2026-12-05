import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference<Map<String, dynamic>> _users = FirebaseFirestore
      .instance
      .collection('users');

  Future<AppUser?> currentUser() async {
    final user = await _auth.authStateChanges().first;
    if (user == null) return null;
    return _loadUser(user);
  }

  Future<AppUser> signIn(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _loadUser(credential.user!);
  }

  Future<AppUser> signUp(
    String displayName,
    String email,
    String password,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = AppUser(
      uid: credential.user!.uid,
      email: email,
      displayName: displayName,
      role: 'member',
    );
    try {
      await _users.doc(user.uid).set({
        ...user.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException {
      // The account exists, so a failed profile write must not block sign up.
    }
    return user;
  }

  Future<void> signOut() => _auth.signOut();

  Future<AppUser> _loadUser(User user) async {
    try {
      final doc = await _users.doc(user.uid).get();
      final data = doc.data();
      if (data != null) return AppUser.fromMap(user.uid, data);
    } on FirebaseException {
      // A missing or unreadable profile falls back to a plain member.
    }
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: '',
      role: 'member',
    );
  }
}

String authErrorMessage(Object error) {
  if (error is! FirebaseException) return 'Something went wrong. Try again.';
  switch (error.code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Email or password is incorrect.';
    case 'email-already-in-use':
      return 'An account with this email already exists. Log in instead.';
    case 'weak-password':
      return 'This password is too weak. Use at least 8 characters.';
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'network-request-failed':
    case 'unavailable':
      return 'No internet connection. Check your connection and try again.';
    case 'too-many-requests':
      return 'Too many attempts. Wait a moment and try again.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'operation-not-allowed':
      return 'Email sign-in is not enabled for this app.';
    default:
      return 'Something went wrong. Try again.';
  }
}
