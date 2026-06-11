import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import '../services/user_state.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // move to next screen after 3 seconds
    Future.delayed(Duration(seconds: 3), () {
      if (UserState.isLoggedIn) {
        if (UserState.isAdmin) {
          Navigator.pushReplacementNamed(context, '/admin');
        } else {
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        Navigator.pushReplacementNamed(context, '/onboarding1');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AGTVTheme.green,
              Color(0xFF23B718), // deep-to-light agriculture green
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              
              // Logo circle
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: AGTVTheme.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    "AGtv",
                    style: TextStyle(
                      fontSize: 70,
                      fontWeight: FontWeight.w900,
                      color: AGTVTheme.green,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 25),

              Text(
                "Your TV in Your Pocket",
                style: TextStyle(
                  fontSize: 22,
                  color: AGTVTheme.white,
                  fontWeight: FontWeight.w600,
                ),
              ),

              SizedBox(height: 40),

              // Loading dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dot(),
                  SizedBox(width: 8),
                  _dot(),
                  SizedBox(width: 8),
                  _dot(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot() {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: AGTVTheme.yellow,
        shape: BoxShape.circle,
      ),
    );
  }
}
