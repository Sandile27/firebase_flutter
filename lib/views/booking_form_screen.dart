import 'package:firebase_flutter_3/viewmodels/auth_view_model.dart';
import 'package:firebase_flutter_3/viewmodels/booking_view_model.dart';
import 'package:firebase_flutter_3/views/booking_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/booking_model.dart';


class BookingFormScreen extends StatefulWidget {
  final BookingModel? booking; // if passed, we are editing

  const BookingFormScreen({super.key, this.booking});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _lecturerList = ['Dr. Mabanza', 'Dr Nel', 'DR Akanabi'];
  String? _selectedLecturer;
  DateTime? _selectedDateTime;
  final _topicController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.booking != null) {
      _selectedLecturer = widget.booking!.lecturer;
      _selectedDateTime = widget.booking!.dateTime;
      _topicController.text = widget.booking!.topic;
      _notesController.text = widget.booking!.notes;
    }
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate() &&
        _selectedDateTime != null &&
        _selectedLecturer != null) {
      final bookingVM = Provider.of<BookingViewModel>(context, listen: false);
      final userId =
          Provider.of<AuthViewModel>(context, listen: false).currentUser!.uid;

      final booking = BookingModel(
        id: widget.booking?.id ?? '',
        studentId: userId,
        lecturer: _selectedLecturer!,
        dateTime: _selectedDateTime!,
        topic: _topicController.text,
        notes: _notesController.text,
        status: 'pending',
      );

      if (widget.booking == null) {
        await bookingVM.addBooking(booking);
        await bookingVM.fetchBookings(userId);

        // Grab the latest added booking (assumes it's last)
        final createdBooking = bookingVM.bookings.last;

        // ✅ Show success snackbar
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Booking successful")));

        // ✅ Navigate to booking details
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BookingDetailsScreen(booking: createdBooking),
          ),
        );
      } else {
        await bookingVM.updateBooking(widget.booking!.id, booking, userId);
        Navigator.pop(context);
      }
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      initialDate: now,
      lastDate: now.add(const Duration(days: 30)),
    );
    if (date != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        setState(() {
          _selectedDateTime = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.booking != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? "Edit Booking" : "New Booking")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _selectedLecturer,
                items:
                    _lecturerList
                        .map(
                          (lect) =>
                              DropdownMenuItem(value: lect, child: Text(lect)),
                        )
                        .toList(),
                onChanged: (val) => setState(() => _selectedLecturer = val),
                decoration: const InputDecoration(labelText: "Select Lecturer"),
                validator: (val) => val == null ? "Select a lecturer" : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(
                  _selectedDateTime == null
                      ? "Pick Date & Time"
                      : DateFormat.yMMMd().add_jm().format(_selectedDateTime!),
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickDateTime,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _topicController,
                decoration: const InputDecoration(
                  labelText: "Consultation Topic",
                ),
                validator:
                    (val) =>
                        val != null && val.length >= 20
                            ? null
                            : "Minimum 20 characters required",
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: "Additional Notes",
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submit,
                child: Text(isEdit ? "Update Booking" : "Save Booking"),
              ),
            ],
          ),
        ),
     ),
);
}
}
