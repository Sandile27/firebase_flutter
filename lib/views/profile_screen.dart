import 'dart:io';
import 'package:firebase_flutter_3/viewmodels/auth_view_model.dart';
import 'package:firebase_flutter_3/viewmodels/profile_view_model.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactController = TextEditingController();
  final _studentIdController = TextEditingController();
  bool _editMode = false;
  String? _photoUrl;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthViewModel>(context, listen: false);
    Provider.of<ProfileViewModel>(
      context,
      listen: false,
    ).fetchProfile(auth.currentUser!.uid);
  }

  Future<void> _pickImage() async {
    final auth = Provider.of<AuthViewModel>(context, listen: false);
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final url = await Provider.of<ProfileViewModel>(
        context,
        listen: false,
      ).uploadProfileImage(auth.currentUser!.uid, File(picked.path));
      setState(() {
        _photoUrl = url;
      });
    }
  }

  void _toggleEdit() => setState(() => _editMode = !_editMode);

  void _save() async {
    if (_formKey.currentState!.validate()) {
      final auth = Provider.of<AuthViewModel>(context, listen: false);
      await Provider.of<ProfileViewModel>(context, listen: false).updateProfile(
        auth.currentUser!.uid,
        {
          'contact': _contactController.text,
          'studentId': _studentIdController.text,
        },
      );
      setState(() => _editMode = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileVM = Provider.of<ProfileViewModel>(context);
    final data = profileVM.profileData;

    if (data == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Initialize controllers only if not editing (to avoid overwriting edits)
    if (!_editMode) {
      _contactController.text = data['contact'] ?? '';
      _studentIdController.text = data['studentId'] ?? '';
      _photoUrl = data['photoUrl'];
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Profile"),
        actions: [
          IconButton(
            icon: Icon(_editMode ? Icons.close : Icons.edit),
            onPressed: _toggleEdit,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _editMode ? _pickImage : null,
                      child: CircleAvatar(
                        radius: 60,
                        backgroundImage:
                            _photoUrl != null ? NetworkImage(_photoUrl!) : null,
                        child:
                            _photoUrl == null
                                ? const Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.grey,
                                )
                                : null,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _studentIdController,
                      enabled: _editMode,
                      decoration: const InputDecoration(
                        labelText: "Student ID",
                        prefixIcon: Icon(Icons.badge),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contactController,
                      enabled: _editMode,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: "Contact Number",
                        prefixIcon: Icon(Icons.phone),
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) => val!.isEmpty ? "Required" : null,
                    ),
                    const SizedBox(height: 32),
                    if (_editMode)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _save,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            "Save Changes",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
     ),
);
}
}
