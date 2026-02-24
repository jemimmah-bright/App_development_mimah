// lib/screens/category_shows_screen.dart

import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'video_detail_screen.dart'; // Add this import
import 'video_player_screen.dart';

class CategoryShowsScreen extends StatelessWidget {
  final String category;

  const CategoryShowsScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${category} Shows'),
        backgroundColor: AGTVTheme.green,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 8,
        itemBuilder: (context, index) {
          String showTitle = '$category Show Title ${index + 1}';
          
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.movie_filter, color: AGTVTheme.green),
              title: Text(showTitle),
              subtitle: Text('Episode ${index + 1}'),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                // FIXED NAVIGATION LOGIC
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VideoDetailScreen(
                      title: '$category Show Title ${index + 1}',
                      category: category,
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