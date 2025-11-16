import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingViewModel extends ChangeNotifier {
  final _bookingRef = FirebaseFirestore.instance.collection('bookings');
  List<BookingModel> bookings = [];

  Future<void> fetchBookings(String studentId) async {
    final snapshot =
        await _bookingRef
            .where('studentId', isEqualTo: studentId)
            .orderBy('dateTime')
            .get();

    bookings =
        snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
            .toList();
    notifyListeners();
  }

  Stream<List<BookingModel>> streamBookings(String studentId) {
    return FirebaseFirestore.instance
        .collection('bookings')
        .where('studentId', isEqualTo: studentId)
        .orderBy('dateTime')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => BookingModel.fromMap(doc.data(), doc.id))
                  .toList(),
        );
  }

  Future<void> addBooking(BookingModel booking) async {
    await _bookingRef.add(booking.toMap());
    await fetchBookings(booking.studentId);
  }

  Future<void> deleteBooking(String bookingId, String studentId) async {
    await _bookingRef.doc(bookingId).delete();
    await fetchBookings(studentId);
  }

  Future<void> updateBooking(
    String bookingId,
    BookingModel updated,
    String studentId,
  ) async {
    await _bookingRef.doc(bookingId).update(updated.toMap());
    await fetchBookings(studentId);
}
}
