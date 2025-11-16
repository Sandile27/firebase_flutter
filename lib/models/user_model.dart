import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String email; // User's email address
  final String name; // User's name
  final DateTime createdAt; // Timestamp of when the user was created

  // Constructor to initialize the AppUser object
  AppUser({required this.email, required this.name, required this.createdAt});

  // Factory method to create an AppUser from Firestore document data
  factory AppUser.fromFirestore(Map<String, dynamic> data) {
    return AppUser(
      email: data['email'],
      name: data['name'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  // Method to convert AppUser to a Firestore document format
  Map<String, dynamic> toFirestore() {
    return {'email': email, 'name': name, 'createdAt': createdAt};
}
}