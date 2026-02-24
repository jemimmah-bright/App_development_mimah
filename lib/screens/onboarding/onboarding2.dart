import 'package:flutter/material.dart';
import '../../theme/agtv_theme.dart';
import '../../widgets/agtv_button.dart';

class Onboarding2 extends StatelessWidget {
  const Onboarding2({super.key});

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
            // Visualizing the recording feature
            Icon(Icons.video_settings, size: 150, color: AGTVTheme.yellow), 
            const SizedBox(height: 40),
            Text(
              "Record & Watch Later",
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const Text(
              "Missed a show? Record live programs and watch them offline whenever you want.", //
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const Spacer(),
            AGTVButton(
              text: "Next",
              onPressed: () => Navigator.pushNamed(context, '/onboarding3'),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}