import 'package:flutter/material.dart';
import '../../theme/agtv_theme.dart';
import '../../widgets/agtv_button.dart';

class Onboarding3 extends StatelessWidget {
  const Onboarding3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            Icon(Icons.notifications_active, size: 150, color: AGTVTheme.green),
            const SizedBox(height: 40),
            Text(
              "Stay Updated",
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text(
              "Get personalized reminders for upcoming shows and breaking news alerts.", //
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Spacer(),
            AGTVButton(
              text: "Get Started",
              // Navigate to Login/Home
              onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}