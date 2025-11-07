// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
// Ensure these paths are correct based on your structure
import 'smart_closet_screen.dart'; 
import '../auth_checker.dart'; // Needed for AuthState and navigating back to checker

// We use a StatefulWidget to manage the Bottom Navigation Bar state
class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // List of pages/widgets for the BottomNavigationBar
  static List<Widget> _widgetOptions = <Widget>[
    _ShopFeedWidget(), // Index 0: Main Shopping Feed (contains the button)
    SmartClosetScreen(), // Index 1: The Smart Closet feature
    _SocialFeedWidget(), // Index 2: Social Shopping Feed (OOTD)
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Function to handle the Logout process
  void _handleLogout() {
    // 1. Set the simulated login status to false
    AuthState.isLoggedIn = false;
    
    // 2. Navigate back to the AuthChecker, which will now see 'false' and show AuthScreen
    // pushAndRemoveUntil ensures the user cannot hit the back button to return to Home.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => AuthChecker()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? 'Mimah Fashions' : _selectedIndex == 1 ? 'Smart Closet' : 'Social Feed',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        // 💡 FIX: Add Logout Action Button to the AppBar
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_outlined),
            label: 'Shop',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checkroom), // Icon for Smart Closet
            label: 'Closet',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_alt_outlined), // Icon for Social/Influencer Mode
            label: 'Social',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}

// ------------------------------------------------------------------
// --- Placeholder Widget for the Main Shopping Feed (Shop Tab) ---
// ------------------------------------------------------------------
class _ShopFeedWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.diamond_outlined, size: 60, color: Colors.deepPurple),
        const SizedBox(height: 10),
        const Text(
          'Shop Smart. Slay Bold.', // Tagline
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        const Text('Explore the latest trends and local designs!', style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 30),
        
        // The Explore Latest Trends Button (FIXED)
        ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Navigating to the Trends Feed... (Feature placeholder)'),
                duration: Duration(seconds: 2),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'Explore Latest Trends',
            style: TextStyle(fontSize: 18, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------
// --- Placeholder Widget for the Social Feed (Social Tab) ---
// ------------------------------------------------------------------
class _SocialFeedWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.local_fire_department, size: 60, color: Colors.pinkAccent),
        SizedBox(height: 10),
        Text(
          'Outfit of the Day (OOTD)', // Social Feed Feature
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 10),
        Text('Post your look and explore influencer styles!', style: TextStyle(color: Colors.grey)),
      ],
    );
  }
}