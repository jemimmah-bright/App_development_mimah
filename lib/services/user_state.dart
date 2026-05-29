import 'package:shared_preferences/shared_preferences.dart';

class UserState {
  static String fullName = "";
  static String username = "";
  static String email = "";
  static String phoneNumber = "";
  static String password = "";
  static String profileImagePath = "";
  static String token = "";
  static bool isLoggedIn = false;
  static bool isAdmin = false;

  /// Load saved user data on app start
  static Future<void> loadFromDisk() async {
    final prefs = await SharedPreferences.getInstance();

    fullName = prefs.getString('fullName') ?? "";
    username = prefs.getString('username') ?? "";
    email = prefs.getString('email') ?? "";
    phoneNumber = prefs.getString('phone') ?? "";
    password = prefs.getString('password') ?? "";
    profileImagePath = prefs.getString('profileImage') ?? "";
    token = prefs.getString('token') ?? "";
    isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    isAdmin = prefs.getBool('isAdmin') ?? false;
  }

  /// SIGNUP
  static Future<void> updateDetails({
    required String name,
    required String userEmail,
    required String phone,
    required String pass,
    String authToken = "",
    bool admin = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    fullName = name;
    email = userEmail;
    phoneNumber = phone;
    password = pass;
    username = userEmail.split('@')[0];
    if (authToken.isNotEmpty) token = authToken;
    isAdmin = admin;
    isLoggedIn = true;

    await prefs.setString('fullName', fullName);
    await prefs.setString('username', username);
    await prefs.setString('email', email);
    await prefs.setString('phone', phoneNumber);
    await prefs.setString('password', password);
    await prefs.setString('token', token);
    await prefs.setBool('isAdmin', isAdmin);
    await prefs.setBool('isLoggedIn', true);
  }

  /// LOGIN VALIDATION
  static Future<bool> login(String emailOrPhone, String pass) async {
    if ((emailOrPhone == email || emailOrPhone == phoneNumber) &&
        pass == password) {
      final prefs = await SharedPreferences.getInstance();
      isLoggedIn = true;
      await prefs.setBool('isLoggedIn', true);
      return true;
    }
    return false;
  }

  /// UPDATE PROFILE FROM PROFILE SCREEN
  static Future<void> updateProfile({
    required String newName,
    required String newEmail,
    required String newPhone,
    String? newProfileImagePath,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    fullName = newName;
    email = newEmail;
    phoneNumber = newPhone;

    await prefs.setString('fullName', fullName);
    await prefs.setString('email', email);
    await prefs.setString('phone', phoneNumber);

    if (newProfileImagePath != null) {
      profileImagePath = newProfileImagePath;
      await prefs.setString('profileImage', profileImagePath);
    }
  }

  /// SAVE PROFILE IMAGE
  static Future<void> saveProfileImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    profileImagePath = path;
    await prefs.setString('profileImage', path);
  }

  /// RESET PASSWORD
  static Future<void> resetPassword(String newPass) async {
    final prefs = await SharedPreferences.getInstance();
    password = newPass;
    await prefs.setString('password', newPass);
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    fullName = "";
    username = "";
    email = "";
    phoneNumber = "";
    password = "";
    profileImagePath = "";
    token = "";
    isLoggedIn = false;
  }
}
