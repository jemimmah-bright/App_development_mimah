import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../theme/agtv_theme.dart';
import '../widgets/agtv_video_player.dart';
import '../services/video_upload_service.dart';
import '../services/user_state.dart';

class VideoDetailScreen extends StatefulWidget {
  final int id;
  final String title;
  final String category;
  final String videoUrl;
  final int initialLikes;
  final int initialShares;
  final bool initialUserLiked;

  final bool isLive;

  const VideoDetailScreen({
    super.key, 
    required this.id,
    required this.title, 
    required this.category,
    required this.videoUrl,
    this.initialLikes = 0,
    this.initialShares = 0,
    this.initialUserLiked = false,
    this.isLive = false,
  });

  @override
  State<VideoDetailScreen> createState() => _VideoDetailScreenState();
}

class _VideoDetailScreenState extends State<VideoDetailScreen> {
  late bool _isLiked;
  late int _likesCount;
  late int _sharesCount;
  final VideoService _videoService = VideoService();

  @override
  void initState() {
    super.initState();
    _isLiked = widget.initialUserLiked;
    _likesCount = widget.initialLikes;
    _sharesCount = widget.initialShares;
  }

  Future<void> _handleLike() async {
    if (UserState.token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please register or log in to like videos.")),
      );
      return;
    }
    // Optimistic toggle
    final oldIsLiked = _isLiked;
    final oldLikesCount = _likesCount;
    setState(() {
      _isLiked = !_isLiked;
      _likesCount = _isLiked ? _likesCount + 1 : _likesCount - 1;
    });
    
    final result = await _videoService.likeVideo(widget.id);
    if (result != null) {
      setState(() {
        _isLiked = result['liked'] ?? !_isLiked;
        _likesCount = result['likes_count'] ?? _likesCount;
      });
    } else {
      // Revert on error
      setState(() {
        _isLiked = oldIsLiked;
        _likesCount = oldLikesCount;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update like status.")),
      );
    }
  }

  Future<void> _handleShareAPI() async {
    setState(() {
      _sharesCount += 1;
    });
    final result = await _videoService.shareVideo(widget.id);
    if (result != null) {
      setState(() {
        _sharesCount = result['shares_count'] ?? _sharesCount;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category),
        backgroundColor: AGTVTheme.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: 250,
              child: widget.videoUrl.isNotEmpty
                  ? AGTVVideoPlayer(videoUrl: widget.videoUrl, isLive: widget.isLive)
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
                    widget.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Category: ${widget.category}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  
                  // Interaction Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          IconButton(
                            icon: Icon(
                              _isLiked ? Icons.favorite : Icons.favorite_border,
                              color: _isLiked ? Colors.red : Colors.grey,
                            ),
                            onPressed: _handleLike,
                          ),
                          Text('Like ($_likesCount)'),
                        ],
                      ),
                      Column(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.share, color: Colors.blue),
                            onPressed: () async {
                              _handleShareAPI();
                              final text = "WATCHING: ${widget.title}\nWatch here: ${widget.videoUrl}";
                              await Share.share(text);
                            },
                          ),
                          Text('Share ($_sharesCount)'),
                        ],
                      ),
                    ],
                  ),
                  
                  const Divider(height: 30),
                  const Text(
                    "Description",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "This episode of ${widget.title} covers essential modern techniques for ${widget.category} in the current season. Watch to learn more about maximizing your yield.",
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}