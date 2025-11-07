// lib/main.dart (Ensure this file is correct)

import 'package:flutter/material.dart';
import 'auth_checker.dart'; // Ensure this points to the new file in lib/

void main() {
  runApp(const MimahFashionsApp());
}

class MimahFashionsApp extends StatelessWidget {
  const MimahFashionsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mimah Fashions',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      // Start the app with the checker
      home: AuthChecker(), 
    );
  }
}