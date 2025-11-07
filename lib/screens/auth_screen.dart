// lib/screens/auth_screen.dart

import 'package:flutter/material.dart';
// Ensure these paths are correct
import '../auth_checker.dart'; 
import 'home_screen.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loginFormKey = GlobalKey<FormState>();
  final _signupFormKey = GlobalKey<FormState>();
  final _forgotFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    // 0: Login, 1: Sign Up, 2: Forgot Password
    _tabController = TabController(length: 3, vsync: this, initialIndex: 0); 
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- Utility Function for Navigation ---
  void _navigateToHome() {
    AuthState.isLoggedIn = true;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => HomeScreen()),
      (Route<dynamic> route) => false,
    );
  }
  
  // --- UI Build Methods ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50, // Light neutral background
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 200.0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.deepPurple,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              title: const Text(
                'Mimah Fashions',
                style: TextStyle(
                  color: Colors.deepPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple.shade900, Colors.deepPurple.shade700],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.diamond_outlined, // Crown/Diamond Icon for brand
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabController,
              indicatorColor: Colors.pinkAccent, // Rose Gold accent
              labelColor: Colors.deepPurple,
              unselectedLabelColor: Colors.grey,
              tabs: const [
                Tab(text: 'Log In'),
                Tab(text: 'Sign Up'),
                Tab(text: 'Forgot Password'),
              ],
            ),
          ),
          
          SliverFillRemaining(
            child: Padding(
              padding: const EdgeInsets.only(top: 24.0),
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildLoginView(context),
                  _buildSignUpView(context),
                  _buildForgotPasswordView(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper for consistent, professional text fields
  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.deepPurple, width: 2),
      ),
    );
  }
  
  // --- 1. LOGIN View ---
  Widget _buildLoginView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _loginFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text(
              'Welcome Back! Enter your credentials.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.deepPurple),
            ),
            const SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration('Email Address'),
              validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 15),
            TextFormField(
              obscureText: true,
              decoration: _inputDecoration('Password'),
              validator: (value) => (value == null || value.length < 6) ? 'Password must be 6+ characters' : null,
            ),
            
            // Forgot Password Link
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _tabController.animateTo(2), 
                child: const Text('Forgot Password?', style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold)),
              ),
            ),
            
            ElevatedButton(
              onPressed: () {
                if (_loginFormKey.currentState!.validate()) {
                  _navigateToHome(); 
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 5,
              ),
              child: const Text('LOG IN SECURELY', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            
            const Divider(height: 40, thickness: 1.5),

            // Phone Login Option
            const Text('OR Use Phone and Code for Quick Access:', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.deepPurple)),
            const SizedBox(height: 15),
            TextFormField(
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration('Phone Number (e.g., +256...)'),
              validator: (value) => (value == null || value.length < 10) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Verification code sent to your phone.')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent, 
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('RECEIVE CODE & LOG IN', style: TextStyle(fontSize: 16)),
            ),

            // Sign Up Link
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => _tabController.animateTo(1), 
              child: const Text('New here? Create an Account', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- 2. SIGN UP View ---
  Widget _buildSignUpView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _signupFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Join the Mimah Fashions community!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.deepPurple)),
            const SizedBox(height: 20),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration('Email Address (Optional)'),
            ),
            const SizedBox(height: 15),
            TextFormField(
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration('Phone Number (Required for Security)'),
              validator: (value) => (value == null || value.length < 10) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 15),
            TextFormField(
              obscureText: true,
              decoration: _inputDecoration('Create Password'),
              validator: (value) => (value == null || value.length < 6) ? 'Password must be 6+ characters' : null,
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (_signupFormKey.currentState!.validate()) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Account created! Logging in...')),
                  );
                  _navigateToHome(); 
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 5,
              ),
              child: const Text('CREATE ACCOUNT', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            // Login Link
            const SizedBox(height: 20),
            TextButton(
              onPressed: () => _tabController.animateTo(0), 
              child: const Text('Already have an account? Log In', style: TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // --- 3. FORGOT PASSWORD View ---
  Widget _buildForgotPasswordView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _forgotFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('We can help you reset your password using email or phone.', style: TextStyle(fontSize: 16, color: Colors.deepPurple)),
            const SizedBox(height: 20),

            // Reset via Email
            const Text('Option 1: Reset via Email', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            TextFormField(
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDecoration('Email Address'),
              validator: (value) => (value == null || !value.contains('@')) ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password reset code sent to email.')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('SEND CODE TO EMAIL'),
            ),
            
            const Divider(height: 40, thickness: 1),

            // Reset via Phone
            const Text('Option 2: Reset via Phone', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            TextFormField(
              keyboardType: TextInputType.phone,
              decoration: _inputDecoration('Phone Number (e.g., +256...)'),
              validator: (value) => (value == null || value.length < 10) ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Password reset code sent to phone.')),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('SEND CODE TO PHONE'),
            ),
          ],
        ),
      ),
    );
  }
}