// lib/screens/onboarding_screen.dart

import 'package:flutter/material.dart'; 
import 'auth_screen_dark.dart'; 

class OnboardingScreen extends StatefulWidget { 
  const OnboardingScreen({super.key});

  @override 
  _OnboardingScreenState createState() => _OnboardingScreenState(); 
} 
  
class _OnboardingScreenState extends State<OnboardingScreen> { 
  final PageController _controller = PageController(); 
  int currentPage = 0; // Track current page index
  final int totalPages = 3;

  @override 
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToAuthScreen() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const AuthScreenDark()), 
      (Route<dynamic> route) => false,
    );
  }
 
  @override 
  Widget build(BuildContext context) { 
    bool isLastPage = currentPage == (totalPages - 1);
    final Color primaryColor = Theme.of(context).primaryColor;

    return Scaffold( 
      backgroundColor: Colors.black, // Dark background
      body: Container( 
        padding: const EdgeInsets.only(left: 20, right: 20, top: 50, bottom: 20),
        child: Column(
          children: [
            // --- PageView takes up most space ---
            Expanded(
              child: PageView( 
                controller: _controller, 
                onPageChanged: (index) { 
                  setState(() => currentPage = index); 
                }, 
                children: [ 
                  buildPage( 
                    icon: Icons.live_tv, 
                    title: "Live TV, Anywhere", 
                    description: "Watch your favorite AGtv programs live, right from your phone or tablet.", 
                  ), 
                  buildPage( 
                    icon: Icons.videocam, 
                    title: "Catch Up On Demand", 
                    description: "Access a library of recorded shows, past episodes, and exclusive AGtv content.", 
                  ), 
                  buildPage( 
                    icon: Icons.notifications_active, 
                    title: "Never Miss a Show", 
                    description: "Set personalized reminders for upcoming broadcasts and new episode releases.", 
                  ), 
                ], 
              ),
            ),

            // --- Bottom Controls ---
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Skip Button
                TextButton(
                  onPressed: _navigateToAuthScreen,
                  child: Text(
                    'Skip',
                    style: TextStyle(color: primaryColor, fontSize: 16),
                  ),
                ),

                // Dot Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(totalPages, (index) => buildDot(index, currentPage, primaryColor)),
                ),

                // Next/Done Button
                ElevatedButton(
                  onPressed: isLastPage
                      ? _navigateToAuthScreen
                      : () => _controller.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeIn,
                          ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 5,
                  ),
                  child: Text(isLastPage ? 'Get Started' : 'Next', style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Custom Dot Indicator Widget
  Widget buildDot(int index, int currentPage, Color activeColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4.0),
      height: 8.0,
      width: 8.0,
      decoration: BoxDecoration(
        color: index == currentPage ? activeColor : Colors.grey.shade700,
        borderRadius: BorderRadius.circular(4.0),
      ),
    );
  }

  Widget buildPage({ 
    required IconData icon, 
    required String title, 
    required String description, 
  }) { 
    return Column( 
      mainAxisAlignment: MainAxisAlignment.center, 
      children: [ 
        Icon(icon, size: 150, color: Theme.of(null!).primaryColor),
        const SizedBox(height: 40), 
        Text( 
          title, 
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.white), 
        ), 
        const SizedBox(height: 15), 
        Text( 
          description, 
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, color: Colors.white70), 
        ), 
      ], 
    ); 
  }
}