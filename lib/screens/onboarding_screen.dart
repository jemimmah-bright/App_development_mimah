// import 'package:flutter/material.dart'; 
// import 'home_screen.dart'; 
// class OnboardingScreen extends StatefulWidget { 
// @override 
// _OnboardingScreenState createState() => _OnboardingScreenState(); 
// } 
  
 
   
 
 
// class _OnboardingScreenState extends State<OnboardingScreen> { 
//   final PageController _controller = PageController(); 
//   bool isLastPage = false; 
 
//   @override 
//   Widget build(BuildContext context) { 
//     return Scaffold( 
//       body: Container( 
//         padding: EdgeInsets.all(20), 
//         child: PageView( 
//           controller: _controller, 
//           onPageChanged: (index) { 
//             setState(() => isLastPage = index == 2); 
//           }, 
//           children: [ 
//             buildPage( 
//               image: 'assets/onboard1.png', 
//               title: 'Welcome to My App', 
//               description: 'Easily manage your tasks anywhere,  anytime.', 
//             ), 
//             buildPage( 
//               image: 'assets/onboard2.png', 
//               title: 'Stay Organized', 
//               description: 'Track your daily progress with smart reminders.', 
//             ), 
//             buildPage( 
//               image: 'assets/onboard3.png', 
  
 
   
 
//               title: 'Achieve Your Goals', 
//               description: 'Turn your plans into action effortlessly.', 
//             ), 
//           ], 
//         ), 
//       ), 
//       bottomSheet: isLastPage 
//           ? TextButton( 
//               onPressed: () { 
//                 Navigator.pushReplacement( 
//                   context, 
//                   MaterialPageRoute(builder: (_) => HomeScreen()), 
//                 ); 
//               }, 
//               child: Container( 
//                 width: double.infinity, 
//                 height: 60, 
//                 color: Colors.deepPurple, 
//                 alignment: Alignment.center, 
//                 child: Text( 
//                   'Get Started', 
//                   style: TextStyle(color: Colors.white, fontSize: 20), 
//                 ), 
//               ), 
//             ) 
//           : Container( 
//               height: 60, 
//               child: Row( 
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween, 
//                 children: [ 
  
 
   
 
//                   TextButton( 
//                     child: Text('Skip'), 
//                     onPressed: () => _controller.jumpToPage(2), 
//                   ), 
//                   Row( 
//                     children: [ 
//                       TextButton( 
//                         child: Text('Next'), 
//                         onPressed: () => _controller.nextPage( 
//                           duration: Duration(milliseconds: 500), 
//                           curve: Curves.easeInOut, 
//                         ), 
//                       ), 
//                     ], 
//                   ), 
//                 ], 
//               ), 
//             ), 
//     ); 
//   } 
 
//   Widget buildPage({ 
//     required String image, 
//     required String title, 
//     required String description, 
//   }) { 
//     return Column( 
//       mainAxisAlignment: MainAxisAlignment.center, 
//       children: [ 
//         Image.asset(image, height: 300), 
//         SizedBox(height: 30), 
 
 
   
 
//         Text( 
//           title, 
//           style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold), 
//         ), 
//         SizedBox(height: 15), 
//         Text( 
//           description, 
//           textAlign: TextAlign.center, 
//           style: TextStyle(fontSize: 18, color: Colors.grey[700]), 
//         ), 
//       ], 
//     ); 
//   } 
// }
import 'package:flutter/material.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
@override
_OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  bool isLastPage = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        padding: EdgeInsets.all(20),
        child: PageView(
          controller: _controller,
          onPageChanged: (index) {
            // Updated to check against index 2 for 3 pages (0, 1, 2)
            setState(() => isLastPage = index == 2);
          },
          children: [
            buildPage(
              icon: Icons.auto_fix_high,
              title: 'AI Virtual Stylist',
              description: 'Get personalized outfits recommended based on your body type and style.',
            ),
            buildPage(
              icon: Icons.checkroom,
              title: 'Smart Closet',
              description: 'Organize your purchases and mix & match new items with your existing wardrobe.',
            ),
            buildPage(
              icon: Icons.verified_user,
              title: 'Local Designer Hub',
              description: 'Discover and support unique, locally-made fashion from African designers.',
            ),
          ],
        ),
      ),
      bottomSheet: isLastPage
          ? Container(
              width: double.infinity,
              height: 60,
              // Use a slightly softer color for the button
              color: Colors.deepPurple,
              child: TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => HomeScreen()),
                  );
                },
                child: Text(
                  'Get Started - Shop Smart. Slay Bold.',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            )
          : Container(
              height: 60,
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    child: Text(
                      'Skip',
                      style: TextStyle(color: Colors.deepPurple, fontSize: 16),
                    ),
                    onPressed: () => _controller.jumpToPage(2),
                  ),
                  Row(
                    children: [
                      TextButton(
                        child: Text(
                          'Next',
                          style: TextStyle(color: Colors.deepPurple, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        onPressed: () => _controller.nextPage(
                          duration: Duration(milliseconds: 500),
                          curve: Curves.easeInOut,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }

  Widget buildPage({
    required IconData icon, // Changed from image path to an IconData for simplicity
    required String title,
    required String description,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Using a large icon as a placeholder for custom images
        Icon(icon, size: 150, color: Colors.deepPurple),
        SizedBox(height: 50), // Increased spacing
        Text(
          title,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        SizedBox(height: 15),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
        ),
      ],
    );
  }
}