// lib/screens/notifications.dart

import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        backgroundColor: AGTVTheme.green,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: Icon(Icons.circle_notifications, color: Colors.red),
            title: Text("Live Now: Evening News"),
            subtitle: Text("Tune in now for the daily updates."),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.alarm, color: AGTVTheme.yellow),
            title: Text("Reminder: Talk Show starts in 10m"),
            subtitle: Text("Your saved program is about to begin."),
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.favorite, color: Colors.pink),
            title: Text("New Episode: Smart Farming Techniques"),
            subtitle: Text("Watch the new season on demand now!"),
          ),
        ],
      ),
    );
  }
}