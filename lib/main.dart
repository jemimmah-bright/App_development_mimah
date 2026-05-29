import 'package:flutter/material.dart';
import 'theme/agtv_theme.dart';

// Import all screens
import 'screens/splash_screen.dart';
import 'screens/onboarding/onboarding1.dart';
import 'screens/onboarding/onboarding2.dart';
import 'screens/onboarding/onboarding3.dart';
import 'screens/login_screen.dart';
import 'screens/signup.dart';
import 'screens/forgot_password_screen.dart';
import 'screens/home.dart';
import 'screens/notifications.dart';
import 'screens/admin_dashboard.dart';
import 'screens/admin_login_screen.dart';
import 'services/user_state.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserState.loadFromDisk();   // ✅ now exists
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AGtv',
      debugShowCheckedModeBanner: false,
      
      // Applying the custom AGTV branding
      theme: AGTVTheme.themeData,
      
      // Start with the Splash Screen
      initialRoute: '/',
      
      routes: {
        '/': (context) => SplashScreen(),
        
        // Onboarding sequence
        '/onboarding1': (context) => const Onboarding1(),
        '/onboarding2': (context) => const Onboarding2(),
        '/onboarding3': (context) => const Onboarding3(),
        
        // Authentication screens
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/forgot-password': (context) => const ForgotPasswordScreen(),
        
        // Main Application
        '/home': (context) => const HomeScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/admin-login': (context) => const AdminLoginScreen(),
        '/admin': (context) => const AdminDashboardScreen(),
      },
    );
  }
}