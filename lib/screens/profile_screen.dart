// lib/screens/profile_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/agtv_theme.dart';
import '../services/user_state.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  File? _profileImage;

  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: UserState.fullName.isNotEmpty ? UserState.fullName : UserState.username);
    _emailController = TextEditingController(text: UserState.email);
    _phoneController = TextEditingController(text: UserState.phoneNumber);
    
    if (UserState.profileImagePath.isNotEmpty) {
      _profileImage = File(UserState.profileImagePath);
    }
  }

  // --- LOGOUT LOGIC ---
  Future<void> _handleLogout() async {
    // Show confirmation dialog
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("Logout", style: TextStyle(color: Colors.red))
          ),
        ],
      ),
    );

    if (confirm == true) {
      await UserState.logout();
      if (mounted) {
        // Redirect to login and clear navigation history
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  Future<void> _saveProfile() async {
    await UserState.updateProfile(
      newName: _usernameController.text.trim(),
      newEmail: _emailController.text.trim(),
      newPhone: _phoneController.text.trim(),
      newProfileImagePath: _profileImage?.path,
    );
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: AGTVTheme.green,
        foregroundColor: AGTVTheme.white,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) _saveProfile();
              else setState(() => _isEditing = true);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildProfileHeader(),
            const SizedBox(height: 30),
            _buildEditableField("Full Name", _usernameController, Icons.person),
            _buildEditableField("Email Address", _emailController, Icons.email),
            _buildEditableField("Phone Number", _phoneController, Icons.phone),
            
            const SizedBox(height: 40),

            // --- ADMIN DASHBOARD / ADMIN LOGIN BUTTON ---
            if (!_isEditing)
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (UserState.isAdmin) {
                        Navigator.pushNamed(context, '/admin');
                      } else {
                        Navigator.pushNamed(context, '/admin-login');
                      }
                    },
                    icon: Icon(
                      UserState.isAdmin ? Icons.admin_panel_settings : Icons.lock,
                      color: Colors.white,
                    ),
                    label: Text(
                      UserState.isAdmin ? "Admin Dashboard" : "Admin Login",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: UserState.isAdmin ? AGTVTheme.green : AGTVTheme.yellow,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ),

            // --- LOGOUT BUTTON ---
            if (!_isEditing)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _handleLogout,
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text("Log Out", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ... (keep the _buildProfileHeader and _buildEditableField methods from previous version)
  Widget _buildProfileHeader() {
    return Stack(
      alignment: Alignment.bottomRight,
      children: [
        CircleAvatar(
          radius: 60,
          backgroundColor: AGTVTheme.green.withOpacity(0.1),
          backgroundImage: _profileImage != null ? FileImage(_profileImage!) : null,
          child: _profileImage == null ? const Icon(Icons.person, size: 60, color: AGTVTheme.green) : null,
        ),
        if (_isEditing)
          IconButton(
            onPressed: () async {
              final picker = ImagePicker();
              final picked = await picker.pickImage(source: ImageSource.gallery);
              if (picked != null) setState(() => _profileImage = File(picked.path));
            },
            icon: const CircleAvatar(backgroundColor: AGTVTheme.yellow, child: Icon(Icons.camera_alt, size: 20)),
          ),
      ],
    );
  }

  Widget _buildEditableField(String label, TextEditingController controller, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        enabled: _isEditing,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AGTVTheme.green),
          border: const OutlineInputBorder(),
          filled: !_isEditing,
          fillColor: _isEditing ? Colors.transparent : Colors.grey.shade100,
        ),
      ),
    );
  }
}