// lib/auth_checker.dart

import 'package:flutter/material.dart';
// These imports are correct because they start from lib/
import 'screens/auth_screen.dart'; 
import 'screens/home_screen.dart';

// SIMULATION: This class defines the global login status.
class AuthState {
  // Set to false initially, forcing the user to log in.
  static bool isLoggedIn = false;
}

class AuthChecker extends StatefulWidget {
  @override
  _AuthCheckerState createState() => _AuthCheckerState();
}

class _AuthCheckerState extends State<AuthChecker> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() {
    // Simulate a network delay for checking the persistent login token
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      // Show a simple loading screen
      return const Scaffold(
        backgroundColor: Colors.deepPurple,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 20),
              Text('Checking access...', style: TextStyle(color: Colors.white70)),
            ],
          ),
        ),
      );
    }
    
    // Core logic: If logged in, show Home. Otherwise, show AuthScreen.
    if (AuthState.isLoggedIn) {
      return HomeScreen();
    } else {
      return AuthScreen();
    }
  }
}