// Sandile Sibeko 221001446 backend coder and firebase intergrator
// Nkosinathi Vilane 222001265  front end coder
// Nthako TS 222001080 ui and logic coder
import 'package:firebase_flutter_3/routes/route_manager.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'viewmodels/auth_view_model.dart';
import 'viewmodels/booking_view_model.dart';
import 'viewmodels/profile_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
       apiKey: "AIzaSyB9f69bS8uBFFRFcvnW72YYcyoY0WcGcIg",
  authDomain: "consultationapp-91601.firebaseapp.com",
  projectId: "consultationapp-91601",
  storageBucket: "consultationapp-91601.appspot.com",
  messagingSenderId: "290119779007",
  appId: "1:290119779007:web:4b6a203ef15f0e46b3bc0a"
      ),
    );
  } else {
    await Firebase.initializeApp();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => BookingViewModel()),
        ChangeNotifierProvider(create: (_) => ProfileViewModel()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'My Consultation Application',
        theme: ThemeData(
          primaryColor: const Color.fromARGB(255, 58, 156, 183),
          colorScheme: ColorScheme.fromSwatch(
            primarySwatch: Colors.deepPurple,
          ).copyWith(secondary: const Color.fromARGB(255, 77, 171, 253)),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(255, 46, 149, 189),
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color.fromARGB(255, 56, 159, 185),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: const Color.fromARGB(255, 70, 158, 199)
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color.fromARGB(255, 58, 131, 183),
            foregroundColor: Colors.white,
          ),
        ),
        initialRoute: RouteManager.login,
        onGenerateRoute: RouteManager.generateRoute,
    ),
);
}
}