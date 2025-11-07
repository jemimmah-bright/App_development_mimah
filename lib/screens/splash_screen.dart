// import 'dart:async'; 
// import 'package:flutter/material.dart'; 
// import 'onboarding_screen.dart'; 
 
// class SplashScreen extends StatefulWidget { 
//   @override 
//   _SplashScreenState createState() => _SplashScreenState(); 
// } 
 
// class _SplashScreenState extends State<SplashScreen> { 
//   @override 
//   void initState() { 
//   super.initState(); 
 
//     // Move to Onboarding after 3 seconds 
//     Timer(Duration(seconds: 3), () { 
//       Navigator.pushReplacement( 
//         context, 
//         MaterialPageRoute(builder: (context) => OnboardingScreen()), 
//       ); 
//     }); 
   
 
//   } 
 
//   @override 
//   Widget build(BuildContext context) { 
//     return Scaffold( 
//       backgroundColor: Colors.deepPurple, 
//       body: Center( 
//         child: Column( 
//           mainAxisAlignment: MainAxisAlignment.center, 
//           children: [ 
//             // App logo or icon 
//             Image.asset('assets/logo.png', height: 100), 
//             SizedBox(height: 20), 
//             Text( 
//               "My Awesome App", 
//               style: TextStyle( 
//                 color: Colors.white, 
//                 fontSize: 24, 
//                 fontWeight: FontWeight.bold, 
//               ), 
//             ), 
//             SizedBox(height: 40), 
//             CircularProgressIndicator(color: Colors.white), 
//           ], 
//         ), 
//       ), 
//     ); 
//   } 
// } 
import 'dart:async';
import 'package:flutter/material.dart';
import 'onboarding_screen.dart'; // Make sure this path is correct

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    // Move to Onboarding after 3 seconds
    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use Deep Purple/Rose Gold as per branding idea
      backgroundColor: Colors.deepPurple,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Placeholder for the "Mimah" logo with a diamond/crown icon
            // 
            Icon(
              Icons.diamond_outlined, // Diamond icon placeholder
              size: 100,
              color: Colors.white,
            ),
            SizedBox(height: 20),
            Text(
              "Mimah Fashions", // Updated App Name
              style: TextStyle(
                color: Colors.white,
                fontSize: 30, // Increased size for impact
                fontWeight: FontWeight.bold,
                // Consider adding a custom font here later
              ),
            ),
            Text(
              "Your Style, Your Way.", // Tagline added
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 40),
            CircularProgressIndicator(color: Colors.white),
          ],
        ),
      ),
    );
  }
}