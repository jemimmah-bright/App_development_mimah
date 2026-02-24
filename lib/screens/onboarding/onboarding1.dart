import 'package:flutter/material.dart';
import '../../theme/agtv_theme.dart';
import '../../widgets/agtv_button.dart';

class Onboarding1 extends StatelessWidget {
  const Onboarding1({super.key});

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
            Icon(Icons.live_tv, size: 150, color: AGTVTheme.green), // Illustration placeholder
            const SizedBox(height: 40),
            Text(
              "Watch AGtv Anywhere",
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text(
              "Your TV in Your Pocket. Access live broadcasts and agriculture updates on the go.", //
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Spacer(),
            AGTVButton(
              text: "Next",
              onPressed: () => Navigator.pushNamed(context, '/onboarding2'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}