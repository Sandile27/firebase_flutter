import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // Register student with role saved in 'users' collection
  Future<String?> registerStudent({
    required String email,
    required String password,
    required String studentId,
    required String contact,
  }) async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCred.user!.uid;

      // Save student details in 'students' collection (optional)
      await _firestore.collection('students').doc(uid).set({
        'email': email,
        'studentId': studentId,
        'contact': contact,
        'uid': uid,
      });

      // Save role info in a common 'users' collection
      await _firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'student',
        'uid': uid,
      });

      return null; // success
    } on FirebaseAuthException catch (e) {
      print("❌ FirebaseAuthException: ${e.code} - ${e.message}");
      return e.message ?? "An error occurred during registration.";
    } catch (e) {
      print("❌ Unknown Error: $e");
      return "An unexpected error occurred.";
    }
  }

  // Register admin and save role in 'users' collection
  Future<String?> registerAdmin({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCred.user!.uid;

      // Save admin details in 'admins' collection (optional)
      await _firestore.collection('admins').doc(uid).set({
        'email': email,
        'isAdmin': true,
        'uid': uid,
      });

      // Save role info in 'users' collection
      await _firestore.collection('users').doc(uid).set({
        'email': email,
        'role': 'admin',
        'uid': uid,
      });

      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message ?? "Admin registration failed.";
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  /// Fetch the current user's role from 'users' collection
  Future<String> fetchUserRole() async {
    if (currentUser == null) {
      throw Exception("No user is currently logged in.");
    }
    final doc =
        await _firestore.collection('users').doc(currentUser!.uid).get();
    final data = doc.data();
    if (data == null || !data.containsKey('role')) {
      return 'student'; // default role
    }
    return data['role'] as String;
}
}
