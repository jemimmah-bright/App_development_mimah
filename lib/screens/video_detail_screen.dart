import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import '../widgets/agtv_video_player.dart';

class VideoDetailScreen extends StatelessWidget {
  final String title;
  final String category;
  final String videoUrl;

  const VideoDetailScreen({
    super.key, 
    required this.title, 
    required this.category,
    required this.videoUrl,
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
          SizedBox(
            width: double.infinity,
            height: 250,
            child: videoUrl.isNotEmpty
                ? AGTVVideoPlayer(videoUrl: videoUrl)
                : Container(
                    color: Colors.black,
                    child: const Center(
                      child: Text("No Video Available", style: TextStyle(color: Colors.white)),
                    ),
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