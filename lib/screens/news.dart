import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'video_player_screen.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: 6,
      separatorBuilder: (ctx, i) => const Divider(),
      itemBuilder: (context, index) {
        // We define the title here so we can pass it to the player
        String newsTitle = "Agriculture News Headline #$index: New Irrigation Tech";

        return InkWell(
          onTap: () {
            // This is the "magic" that makes it non-static
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => VideoPlayerScreen(
                  title: newsTitle,
                  category: "News Updates",
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // Added a small icon so the placeholder doesn't look empty
                  child: const Icon(Icons.newspaper, color: Colors.grey),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        newsTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold, 
                          fontSize: 15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "2 hours ago", 
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.play_arrow_rounded, color: AGTVTheme.green),
              ],
            ),
          ),
        );
      },
    );
  }
}