// lib/screens/recorded.dart

import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'live_tv.dart'; // Import to access mySavedRecordings

class RecordedScreen extends StatefulWidget {
  const RecordedScreen({super.key});

  @override
  State<RecordedScreen> createState() => _RecordedScreenState();
}

class _RecordedScreenState extends State<RecordedScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            labelColor: AGTVTheme.green,
            indicatorColor: AGTVTheme.yellow,
            tabs: [
              Tab(text: "Recent Shows"),
              Tab(text: "My Recordings"),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildShowList(false), // All Shows (Static dummy data)
                _buildShowList(true),  // Dynamic My Recordings (Actual logic)
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShowList(bool isMyRecording) {
    // Determine which list to use
    final displayList = isMyRecording ? mySavedRecordings : ["Farming News", "Crops Weekly"];

    if (isMyRecording && displayList.isEmpty) {
      return const Center(child: Text("You haven't recorded any shows yet."));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: displayList.length,
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 15),
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: ListTile(
            leading: const Icon(Icons.play_circle_fill, color: AGTVTheme.green, size: 40),
            title: Text(displayList[index], style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(isMyRecording ? "Saved on Device" : "Aired Yesterday"),
            trailing: isMyRecording 
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    setState(() {
                      mySavedRecordings.removeAt(index);
                    });
                  },
                )
              : const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }
}