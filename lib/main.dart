// lib/main.dart

import 'package:flutter/material.dart';
import 'screens/login.dart';

void main() {
  runApp(const BMOSApp());
}

class BMOSApp extends StatelessWidget {
  const BMOSApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMOS System',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      debugShowCheckedModeBanner: false,
      home: const LoginScreen(),
    );
  }
}
