import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String studentId;
  final String lecturer;
  final DateTime dateTime;
  final String topic;
  final String notes;
  final String status;

  BookingModel({
    required this.id,
    required this.studentId,
    required this.lecturer,
    required this.dateTime,
    required this.topic,
    required this.notes,
    required this.status,
  });

  factory BookingModel.fromMap(Map<String, dynamic> data, String id) {
    return BookingModel(
      id: id,
      studentId: data['studentId'] ?? '',
      lecturer: data['lecturer'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      topic: data['topic'] ?? '',
      notes: data['notes'] ?? '',
      status: data['status'] ?? 'pending',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'lecturer': lecturer,
      'dateTime': dateTime,
      'topic': topic,
      'notes': notes,
      'status': status,
};
}
}
