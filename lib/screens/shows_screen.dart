import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'video_detail_screen.dart';
import 'category_shows_screen.dart';
import '../services/video_service.dart';
import '../services/api_config.dart';

class ShowsScreen extends StatefulWidget {
  const ShowsScreen({super.key});

  @override
  State<ShowsScreen> createState() => _ShowsScreenState();
}

class _ShowsScreenState extends State<ShowsScreen> {
  late final VideoService _videoService;

  final List<Map<String, dynamic>> _categories = [
    {"name": "News", "icon": Icons.article},
    {"name": "Sports", "icon": Icons.emoji_events},
    {"name": "Crops", "icon": Icons.agriculture},
    {"name": "Livestock", "icon": Icons.pets},
  ];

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
          _buildHeroCard(),
          const SizedBox(height: 24),
          ..._categories.map((cat) => _buildCategorySection(context, cat, recordedShows)),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AGTVTheme.green, Color(0xFF0F5A0A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AGTVTheme.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AGTVTheme.yellow,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "ON DEMAND",
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const Spacer(),
              const Icon(Icons.video_library, color: Colors.white70, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "AGtv Shows Library",
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "Learn, grow, and access educational farming and news content anytime, anywhere.",
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context, 
    Map<String, dynamic> cat, 
    List<Map<String, dynamic>> recordedShows,
  ) {
    final String catName = cat["name"];
    final IconData catIcon = cat["icon"];

    // Filter videos by category (case-insensitive)
    final categoryVideos = recordedShows
        .where((v) => (v['category'] ?? '').toString().toLowerCase() == catName.toLowerCase())
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(catIcon, color: AGTVTheme.green, size: 22),
                const SizedBox(width: 8),
                Text(
                  "$catName Shows",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CategoryShowsScreen(category: catName),
                  ),
                );
              },
              child: const Row(
                children: [
                  Text(
                    "See All",
                    style: TextStyle(color: AGTVTheme.green, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios, size: 12, color: AGTVTheme.green),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 175,
          child: categoryVideos.isEmpty
              ? _buildEmptyCategoryPlaceholder(catName)
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: categoryVideos.length,
                  itemBuilder: (context, index) {
                    final show = categoryVideos[index];
                    return _buildHorizontalShowCard(context, show);
                  },
                ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildEmptyCategoryPlaceholder(String categoryName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.video_library_outlined, size: 32, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text(
            "New $categoryName shows coming soon",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            "Check back later for tutorials and updates",
            style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalShowCard(BuildContext context, Map<String, dynamic> show) {
    final title = show['title'] ?? 'Unknown Show';
    final category = show['category'] ?? 'Show';
    final isLive = show['is_live'] ?? false;

    // Resolve URL from either hls_playlist_url or video_file
    final String hlsUrl = show['hls_playlist_url'] ?? '';
    final String videoFile = show['video_file'] ?? '';
    String videoUrl = '';
    
    if (hlsUrl.isNotEmpty) {
      videoUrl = hlsUrl.startsWith('http') ? hlsUrl : ApiConfig.baseUrl + hlsUrl;
    } else if (videoFile.isNotEmpty) {
      videoUrl = videoFile.startsWith('http') ? videoFile : ApiConfig.baseUrl + videoFile;
    }

    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => VideoDetailScreen(
                id: show['id'] ?? 0,
                title: title,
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
        borderRadius: BorderRadius.circular(12),
        child: Card(
          elevation: 2,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Thumbnail
              Stack(
                children: [
                  Container(
                    height: 85,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AGTVTheme.green.withOpacity(0.1), AGTVTheme.green.withOpacity(0.25)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    ),
                    child: const Center(
                      child: Icon(Icons.play_circle_outline, size: 32, color: AGTVTheme.green),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        category,
                        style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              // Details
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, height: 1.2),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.favorite, size: 10, color: Colors.red),
                        const SizedBox(width: 2),
                        Text(
                          "${show['likes_count'] ?? 0}",
                          style: const TextStyle(fontSize: 9, color: Colors.grey),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.share, size: 10, color: Colors.blue),
                        const SizedBox(width: 2),
                        Text(
                          "${show['shares_count'] ?? 0}",
                          style: const TextStyle(fontSize: 9, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}