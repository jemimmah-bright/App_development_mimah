// lib/screens/auth_screen_dark.dart

import 'package:flutter/material.dart';
import '../auth_checker.dart'; 
import 'home_screen.dart';

// Note: AuthChecker and AuthState are still required for login logic.

class AuthScreenDark extends StatefulWidget {
  @override
  _AuthScreenDarkState createState() => _AuthScreenDarkState();
}

class _AuthScreenDarkState extends State<AuthScreenDark> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0); 
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    // 💡 SET LOGIN STATUS: This is the core authentication check.
    AuthState.isLoggedIn = true; 

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (Route<dynamic> route) => false,
    );
  }
  
  // Custom button style based on your sample images
  ButtonStyle _purpleButtonStyle() {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.deepPurple, // Using deepPurple to match brand
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 0,
    );
  }

  // --- UI Build Methods ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      appBar: AppBar(
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false, // Hide back button on initial screen
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context), // Example: Close to return to Onboarding
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.deepPurple,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Log In'),
            Tab(text: 'Sign Up'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoginView(context),
          _buildSignUpView(context),
        ],
      ),
    );
  }

  // --- 1. LOGIN View (Based on WhatsApp Image 2025-11-07 at 11.50.47_cac57c31.jpg) ---
  Widget _buildLoginView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Placeholder for the icon graphics
          Image.asset('assets/placeholder_icons.png', height: 100, color: Colors.white), 
          const SizedBox(height: 30),
          const Text(
            'Log in to continue your style journey',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 30),

          TextFormField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              labelStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.deepPurple)),
            ),
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: _navigateToHome, // Login success
            style: _purpleButtonStyle(),
            child: const Text('Log in', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          
          const SizedBox(height: 30),
          const Text('Other login options', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 15),

          // Social Login Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(icon: const Icon(Icons.g_mobiledata, size: 40, color: Colors.white)),
              IconButton(icon: const Icon(Icons.facebook, size: 30, color: Colors.white)),
              IconButton(icon: const Icon(Icons.apple, size: 30, color: Colors.white)),
            ],
          ),

          const SizedBox(height: 50),
          // Don't have an account link
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don't have an account?", style: TextStyle(color: Colors.white)),
              TextButton(
                onPressed: () => _tabController.animateTo(1), 
                child: const Text('Sign up', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- 2. SIGN UP View (Based on WhatsApp Image 2025-11-07 at 11.50.47_6918de15.jpg) ---
  Widget _buildSignUpView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          // Placeholder for the icon graphics
          Image.asset('assets/placeholder_icons.png', height: 100, color: Colors.white), 
          const SizedBox(height: 30),
          const Text(
            'Sign up with email',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 8),
          const Text(
            'We\'ll email you a code for a secure passwordless sign-up.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 30),

          TextFormField(
            decoration: const InputDecoration(
              labelText: 'Full name',
              labelStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.deepPurple)),
            ),
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 15),
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email',
              labelStyle: TextStyle(color: Colors.grey),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.deepPurple)),
            ),
            style: const TextStyle(color: Colors.white),
          ),
          
          const SizedBox(height: 40),
          ElevatedButton(
            onPressed: () {
              // Simulate proceeding to password screen (WhatsApp Image 0217094f.jpg)
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _CreatePasswordScreen()));
            },
            style: _purpleButtonStyle(),
            child: const Text('Continue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),

          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Already have an account?", style: TextStyle(color: Colors.white)),
              TextButton(
                onPressed: () => _tabController.animateTo(0), 
                child: const Text('Log in', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Placeholder for the "Create Password" screen (Based on WhatsApp Image 2025-11-07 at 11.50.47_0217094f.jpg) ---
class _CreatePasswordScreen extends StatelessWidget {
  const _CreatePasswordScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 50),
            const Text(
              'Create password',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 10),
            const Text(
              'Please create a secure password for jemimmabright@gmail.com', // Placeholder email
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            TextFormField(
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password (8+ characters)',
                labelStyle: TextStyle(color: Colors.grey),
                suffixIcon: Icon(Icons.visibility_off, color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
                focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.deepPurple)),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                // Final successful sign up
                AuthState.isLoggedIn = true;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => HomeScreen()),
                  (Route<dynamic> route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                elevation: 0,
              ),
              child: const Text('Sign up', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}