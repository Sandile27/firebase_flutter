import 'package:firebase_flutter_3/views/admin_dashboard_screen.dart';
import 'package:firebase_flutter_3/views/booking_details_screen.dart';
import 'package:firebase_flutter_3/views/booking_form_screen.dart';
import 'package:flutter/material.dart';
import '../views/login_screen.dart';
import '../views/register_screen.dart';
import '../views/home_screen.dart';
import '../views/profile_screen.dart';
import '../views/admin_register_screen.dart';
import '../models/booking_model.dart';

class RouteManager {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String bookingForm = '/booking-form';
  static const String bookingDetails = '/booking-details';
  static const String adminRegister = '/admin-register';
  static const String adminDashboard = '/admin-dashboard';

 

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case bookingForm:
        return MaterialPageRoute(builder: (_) => const BookingFormScreen());
      case adminRegister:
        return MaterialPageRoute(builder: (_) => const AdminRegisterScreen());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboardScreen());
      case bookingDetails:
        final booking = settings.arguments as BookingModel;
        return MaterialPageRoute(
          builder: (_) => BookingDetailsScreen(booking: booking),
        );
      default:
        return MaterialPageRoute(
          builder:
              (_) => const Scaffold(
                body: Center(child: Text('404: Page Not Found')),
              ),
    );
}
}
}
