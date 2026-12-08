import 'package:flutter/material.dart';
import 'screens/main_shell_screen.dart';

void main() {
  runApp(const PointageNfcApp());
}

class PointageNfcApp extends StatelessWidget {
  const PointageNfcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pointage NFC — SaaS RH',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),
      home: const MainShellScreen(),
    );
  }
}