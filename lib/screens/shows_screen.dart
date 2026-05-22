import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'video_player_screen.dart';
import '../services/video_service.dart';
import '../services/api_config.dart';

class ShowsScreen extends StatefulWidget {
  const ShowsScreen({super.key});

  @override
  State<ShowsScreen> createState() => _ShowsScreenState();
}

class _ShowsScreenState extends State<ShowsScreen> {
  late final VideoService _videoService;

  @override
  void initState() {
    super.initState();
    _videoService = VideoService();
    // Re-build when videos are added/removed
    _videoService.addListener(_onVideoChanged);
  }

  @override
  void dispose() {
    _videoService.removeListener(_onVideoChanged);
    super.dispose();
  }

  void _onVideoChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> recordedShows = _videoService.videos;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Recorded Shows & On-Demand",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AGTVTheme.green),
          ),
          const SizedBox(height: 20),
          
          // Grid View for Recorded Shows
          GridView.builder(
            shrinkWrap: true, // Allows GridView inside SingleChildScrollView
            physics: const NeverScrollableScrollPhysics(), // Disables GridView's own scrolling
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              childAspectRatio: 0.75, // Aspect ratio of cards
            ),
            itemCount: recordedShows.length,
            itemBuilder: (context, index) {
              final show = recordedShows[index];
              return _buildShowCard(context, show);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShowCard(BuildContext context, Map<String, dynamic> show) {
    final title = show['title'] ?? 'Unknown Show';
    final category = show['category'] ?? 'Recorded Show';
    final String videoPath = show['video_file'] ?? '';
    final videoUrl = videoPath.isNotEmpty 
        ? (videoPath.startsWith('http') ? videoPath : ApiConfig.baseUrl + videoPath) 
        : "";

  return InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(title: title, category: category, videoUrl: videoUrl),
        ),
      );
    },
    child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Placeholder
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: AGTVTheme.yellow.withOpacity(0.5),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: const Center(
                child: Icon(Icons.videocam, size: 40, color: AGTVTheme.green),
              ),
            ),
            
            // Show Details
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                title.toString(),
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
              child: Text(
                "Duration: 45 min",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}