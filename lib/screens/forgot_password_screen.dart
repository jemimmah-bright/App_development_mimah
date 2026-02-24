import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import '../widgets/agtv_button.dart';
// Updated to use explicit relative import (optional, but good practice if co-located)
import './otp_verification_screen.dart'; 

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void _sendOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      String email = _emailController.text.trim();
      
      // --- SIMULATION ---
      // In a real application, the backend generates and sends the OTP.
      // We simulate a hardcoded OTP '1234' for local testing.
      const String simulatedOtp = "1234";

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Verification code sent to $email. (Demo OTP: $simulatedOtp)'),
          backgroundColor: AGTVTheme.green,
        ),
      );
      // --- END SIMULATION ---

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OtpVerificationScreen(
            email: email, 
            correctOtp: simulatedOtp,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Forgot Password'),
        backgroundColor: AGTVTheme.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              // Placeholder Icon
              Icon(Icons.lock_open, size: 80, color: AGTVTheme.green),
              const SizedBox(height: 30),
              
              const Text(
                "Reset Your Password",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Enter the email address associated with your account to receive a verification code.",
                style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "Email Address",
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  focusedBorder: OutlineInputBorder(
                    borderSide: const BorderSide(color: AGTVTheme.green, width: 2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  prefixIcon: const Icon(Icons.email, color: AGTVTheme.green),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email address.';
                  }
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                    return 'Please enter a valid email address.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 40),
              
              AGTVButton(
                text: "Send Verification Code",
                onPressed: _sendOtp,
                // FIX: Changed 'color' to 'backgroundColor'
                backgroundColor: AGTVTheme.green, 
              ),
            ],
          ),
        ),
      ),
    );
  }
}