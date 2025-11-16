import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileViewModel extends ChangeNotifier {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;

  Map<String, dynamic>? profileData;

  Future<void> fetchProfile(String uid) async {
    final doc = await _firestore.collection('students').doc(uid).get();
    profileData = doc.data();
    notifyListeners();
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> updates) async {
    await _firestore.collection('students').doc(uid).update(updates);
    await fetchProfile(uid);
  }

  Future<String> uploadProfileImage(String uid, File imageFile) async {
    final ref = _storage.ref().child('profile_images').child('$uid.jpg');
    await ref.putFile(imageFile);
    final url = await ref.getDownloadURL();
    await updateProfile(uid, {'photoUrl': url});
    return url;
}
}