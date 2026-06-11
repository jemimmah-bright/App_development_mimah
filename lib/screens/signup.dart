import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import '../widgets/agtv_button.dart';
import '../services/user_state.dart';
import '../services/api_config.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Form Key and Controllers for all fields
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController(); 
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
    // State for password visibility
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;



  // Helper for consistent input field styling
  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: AGTVTheme.green, width: 2),
        borderRadius: BorderRadius.circular(10),
      ),
      prefixIcon: Icon(icon, color: AGTVTheme.green),
      suffixIcon: suffixIcon,
    );
  } // <-- End of _inputDecoration function

  // signUp method
Future<void> _signUp() async {
  if (_formKey.currentState?.validate() ?? false) {
    setState(() => _isLoading = true); // Assuming you add an _isLoading bool

   try {
  final response = await http.post(
    Uri.parse(ApiConfig.registerUrl),
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "username": _fullNameController.text.trim(),
      "email": _emailController.text.trim(),
      "password": _passwordController.text,
    }),
  ).timeout(const Duration(seconds: 50));

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        String token = data['token'];
        
        // Save the token and user details to your UserState
        await UserState.updateDetails(
          name: _fullNameController.text,
          userEmail: _emailController.text,
          phone: _phoneController.text,
          pass: _passwordController.text,
          authToken: token,
        );

        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      } else {
        String errorMsg = "Registration Failed. Please try again.";
        try {
          final Map<String, dynamic> errors = jsonDecode(response.body);
          List<String> messages = [];
          errors.forEach((key, value) {
            if (value is List) {
              messages.add("$key: ${value.join(', ')}");
            } else {
              messages.add("$key: $value");
            }
          });
          if (messages.isNotEmpty) {
            errorMsg = messages.join("\n");
          }
        } catch (_) {
          if (response.body.isNotEmpty && response.body.length < 120) {
            errorMsg = response.body;
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: Could not connect to server.")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}


  @override
  Widget build(BuildContext context) { // <-- This is where line 61 starts
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),
              Center(
                child: Text(
                  "AGtv",
                  style: TextStyle(
                    fontSize: 50,
                    fontWeight: FontWeight.w900,
                    color: AGTVTheme.green,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "Create Account",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Join the community of agriculture enthusiasts.",
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 30),

              // --- Full Name ---
              TextFormField(
                controller: _fullNameController,
                keyboardType: TextInputType.name,
                decoration: _inputDecoration(label: "Full Name", icon: Icons.person),
                validator: (value) => (value == null || value.isEmpty) ? 'Please enter your full name.' : null,
              ),
              const SizedBox(height: 20),

              // --- Email Address ---
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(label: "Email Address", icon: Icons.email),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter your email address.';
                  if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) return 'Please enter a valid email address.';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Phone Number ---
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: _inputDecoration(label: "Phone Number", icon: Icons.phone),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter your phone number.';
                  if (!RegExp(r'^\+?[0-9\s-]{10,}$').hasMatch(value)) return 'Please enter a valid phone number.';
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // --- Password ---
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: _inputDecoration(
                  label: "Password (min 8 characters)",
                  icon: Icons.lock,
                  suffixIcon: IconButton(
                    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                ),
                validator: (value) => (value == null || value.length < 8) ? 'Password must be at least 8 characters long.' : null,
              ),
              const SizedBox(height: 20),

              // --- Confirm Password ---
              TextFormField(
                controller: _confirmPasswordController,
                obscureText: _obscureConfirmPassword,
                decoration: _inputDecoration(
                  label: "Confirm Password",
                  icon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(_obscureConfirmPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                  ),
                ),
                validator: (value) => (value != _passwordController.text) ? 'Passwords do not match.' : null,
              ),
              const SizedBox(height: 40),

              // --- Sign Up Button ---
              AGTVButton(
                text: "Sign Up",
                onPressed: _signUp,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 20),

              // --- Back to Login (FIXED) ---
              Center(
                child: TextButton(
                  onPressed: () {
                    // Navigate back to the Login screen
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Already have an account? Login",
                    style: TextStyle(
                      color: AGTVTheme.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} // <-- End of _SignupScreenState class