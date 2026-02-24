import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/agtv_theme.dart';
import '../widgets/agtv_button.dart';
// FIX ATTEMPT: Changed import path to be more explicit (if co-located, this should be redundant, but we are fixing a file system lookup error)
import '../screens/reset_password_screen.dart'; 

class OtpVerificationScreen extends StatefulWidget {
  final String email;
  final String correctOtp;

  const OtpVerificationScreen({
    super.key,
    required this.email,
    required this.correctOtp,
  });

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  // Use a single controller for simpler state management
  final TextEditingController _otpController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final int otpLength = 4;

  void _verifyOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      String enteredOtp = _otpController.text.trim();

      if (enteredOtp == widget.correctOtp) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP Verified Successfully!'), backgroundColor: AGTVTheme.green),
        );
        // Navigate to the reset password screen (This class now exists due to the import)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => ResetPasswordScreen(email: widget.email)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid OTP. Please try again.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void handleVerify() {
    // For simplicity, we assume a single field is used for the full OTP
    if (_otpController.text.length == otpLength) {
      _verifyOtp();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a full 4-digit OTP.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify Code'),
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
              Icon(Icons.sms, size: 80, color: AGTVTheme.yellow),
              const SizedBox(height: 30),
              
              const Text(
                "Enter Verification Code",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  "We have sent a 4-digit code to ${widget.email}. Please enter it below.",
                  style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 40),

              // The single text field to enter the OTP
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: TextFormField(
                  controller: _otpController,
                  maxLength: otpLength,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 10),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: InputDecoration(
                    counterText: "",
                    hintText: "----",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AGTVTheme.green, width: 2),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
              
              AGTVButton(
                text: "Verify Code",
                onPressed: handleVerify,
                backgroundColor: AGTVTheme.green, 
              ),
            ],
          ),
        ),
      ),
    );
  }
}