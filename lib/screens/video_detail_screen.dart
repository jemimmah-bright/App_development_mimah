import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';

class VideoDetailScreen extends StatelessWidget {
  final String title;
  final String category;

  const VideoDetailScreen({
    super.key, 
    required this.title, 
    required this.category
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(category),
        backgroundColor: AGTVTheme.green,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Simulated Video Player Area
          Container(
            width: double.infinity,
            height: 250,
            color: Colors.black,
            child: const Center(
              child: Icon(Icons.play_circle_fill, size: 80, color: AGTVTheme.yellow),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Published 2 hours ago • 45 minutes",
                  style: TextStyle(color: Colors.grey),
                ),
                const Divider(height: 30),
                const Text(
                  "Description",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "This episode of $title covers essential modern techniques for $category in the current season. Watch to learn more about maximizing your yield.",
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}