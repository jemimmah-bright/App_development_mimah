import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: 10,
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AGTVTheme.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "${12 + index}:00 PM",
                  style: const TextStyle(color: AGTVTheme.green, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text("Program Title #$index"),
              subtitle: const Text("Category: Education"),
              trailing: IconButton(
                icon: const Icon(Icons.notifications_none),
                color: AGTVTheme.green,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Reminder set for this program!")),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}