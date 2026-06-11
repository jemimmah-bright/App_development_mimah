// lib/screens/category_shows_screen.dart

import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'video_detail_screen.dart'; // Add this import
import 'video_player_screen.dart';
import '../services/video_service.dart';
import '../services/api_config.dart';

class CategoryShowsScreen extends StatelessWidget {
  final String category;

  const CategoryShowsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> filteredShows = VideoService().videos
        .where((v) => (v['category'] ?? '').toString().toLowerCase() == category.toLowerCase())
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('$category Shows'),
        backgroundColor: AGTVTheme.green,
        foregroundColor: Colors.white,
      ),
      body: filteredShows.isEmpty
          ? Center(child: Text("No shows found for $category."))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredShows.length,
              itemBuilder: (context, index) {
                final show = filteredShows[index];
                String showTitle = show['title'] ?? 'Unknown Title';
                
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: const Icon(Icons.movie_filter, color: AGTVTheme.green),
                    title: Text(showTitle),
                    subtitle: Text('Episode ${index + 1}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      final isLive = show['is_live'] ?? false;
                      final String hlsUrl = show['hls_playlist_url'] ?? '';
                      final String videoFile = show['video_file'] ?? '';
                      String videoUrl = '';
                      
                      if (hlsUrl.isNotEmpty) {
                        videoUrl = hlsUrl.startsWith('http') ? hlsUrl : ApiConfig.baseUrl + hlsUrl;
                      } else if (videoFile.isNotEmpty) {
                        videoUrl = videoFile.startsWith('http') ? videoFile : ApiConfig.baseUrl + videoFile;
                      }

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => VideoDetailScreen(
                            id: show['id'] ?? 0,
                            title: showTitle,
                            category: category,
                            videoUrl: videoUrl,
                            initialLikes: show['likes_count'] ?? 0,
                            initialShares: show['shares_count'] ?? 0,
                            initialUserLiked: show['user_liked'] ?? false,
                            isLive: isLive,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}