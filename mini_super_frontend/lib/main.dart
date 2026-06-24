import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MiniSuperApp());
}

class MiniSuperApp extends StatelessWidget {
  const MiniSuperApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Súper De Paso',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const LoginScreen(),
    );
  }
}