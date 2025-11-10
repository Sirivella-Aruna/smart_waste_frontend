import 'package:flutter/material.dart';
// Import your new login screen file
import 'package:smart_waste_app/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Waste App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      // This is the important change:
      home: const LoginScreen(), // This makes the login screen the first one
      debugShowCheckedModeBanner: false,
    );
  }
}