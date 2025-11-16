import 'package:firebase_flutter_3/viewmodels/auth_view_model.dart';
import 'package:firebase_flutter_3/views/admin_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _studentIdController = TextEditingController();
  final _contactController = TextEditingController();

  bool _isAdmin = false;
  bool _loading = false;

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _loading = true);
      final authVM = Provider.of<AuthViewModel>(context, listen: false);

      String? error;

      if (_isAdmin) {
        error = await authVM.registerAdmin(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        error = await authVM.registerStudent(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          studentId: _studentIdController.text.trim(),
          contact: _contactController.text.trim(),
        );
      }

      setState(() => _loading = false);

      if (error == null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder:
                (_) =>
                    _isAdmin
                        ? const AdminDashboardScreen()
                        : const HomeScreen(),
          ),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Registration failed: $error")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                shrinkWrap: true,
                children: [
                  ToggleButtons(
                    isSelected: [_isAdmin == false, _isAdmin == true],
                    onPressed: (index) {
                      setState(() => _isAdmin = index == 1);
                    },
                    borderRadius: BorderRadius.circular(8),
                    selectedColor: Colors.white,
                    fillColor: Theme.of(context).primaryColor,
                    children: const [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text("Student"),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: Text("Admin"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: "Email"),
                    validator:
                        (value) =>
                            value != null && value.contains('@')
                                ? null
                                : "Enter a valid email",
                  ),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "Password"),
                    validator: (value) {
                      if (value == null ||
                          value.length < 8 ||
                          !value.contains('@')) {
                        return "Min 8 characters and must include '@'";
                      }
                      return null;
                    },
                  ),
                  if (!_isAdmin) ...[
                    TextFormField(
                      controller: _studentIdController,
                      decoration: const InputDecoration(
                        labelText: "Student Number",
                      ),
                      validator:
                          (value) =>
                              value!.isEmpty ? "Student number is required" : null,
                    ),
                    TextFormField(
                      controller: _contactController,
                      decoration: const InputDecoration(
                        labelText: "Contact Number",
                      ),
                      keyboardType: TextInputType.phone,
                      validator:
                          (value) =>
                              value!.isEmpty ? "Contact number is required" : null,
                    ),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loading ? null : _register,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child:
                        _loading
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : Text(
                              _isAdmin
                                  ? "Register as Admin"
                                  : "Register as Student",
                            ),
                  ),
                  TextButton(
                    onPressed:
                        () => Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                    child: const Text("Already have an account? Login"),
                  ),
                ],
              ),
            ),
          ),
        ),
    ),
);
}
}
