import 'package:flutter/material.dart';
import 'screens/main_shell.dart';

void main() {
  runApp(const CampusMartApp());
}

class CampusMartApp extends StatelessWidget {
  const CampusMartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CampusMart',
      theme: ThemeData(useMaterial3: true),
      home: const MainShell(),
    );
  }
}
