// lib/screens/live_tv.dart

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/agtv_theme.dart';
import 'category_shows_screen.dart';
import '../services/weather_service.dart';
// Note: video_upload_service.dart has the active dio implementation for live stream fetch and download
import '../services/video_upload_service.dart';   
import '../widgets/agtv_video_player.dart'; 
import '../services/api_config.dart';
import '../services/user_state.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// Global list for recording simulation (deprecated, using local storage)
List<String> mySavedRecordings = [];

class LiveTvScreen extends StatefulWidget {
  const LiveTvScreen({super.key});

  @override
  State<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends State<LiveTvScreen>
    with SingleTickerProviderStateMixin {
  bool _isLiked = false;
  int _likesCount = 0;
  int _sharesCount = 0;
  int? _liveStreamId;
  String _streamTitle = "AGTV Live";
  String _videoUrl = "https://demo.unified-streaming.com/k8s/features/stable/video/tears-of-steel/tears-of-steel.ism/.m3u8";
  String _originalVideoUrl = "";

  bool _isRecording = false;
  bool _showAllCategories = false;
  double _downloadProgress = 0.0;
  bool _isDownloading = false;

  late AnimationController _pulseController;
  final String backendUrl = ApiConfig.baseUrl; 
  late Future<Map<String, dynamic>?> _liveStreamFuture;
  final WeatherService _weatherService = WeatherService();
  final VideoService _videoService = VideoService(); 

  @override
  void initState() {
    super.initState();
    _pulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat(reverse: true);
    _liveStreamFuture = _videoService.fetchLiveStream().then((data) {
      if (data != null) {
        setState(() {
          _liveStreamId = data['id'];
          _isLiked = data['user_liked'] ?? false;
          _likesCount = data['likes_count'] ?? 0;
          _sharesCount = data['shares_count'] ?? 0;
          _streamTitle = data['title'] ?? "AGTV Live";
          _videoUrl = data['hls_playlist_url'] ?? _videoUrl;
          if (data['video_file'] != null) {
            String path = data['video_file'];
            _originalVideoUrl = path.startsWith('http') ? path : "${ApiConfig.baseUrl}$path";
          }
        });
      }
      return data;
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _handleLike() async {
    if (_liveStreamId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No active stream found to like.")),
      );
      return;
    }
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
    
    final result = await _videoService.likeVideo(_liveStreamId!);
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
    if (_liveStreamId == null) return;
    setState(() {
      _sharesCount += 1;
    });
    final result = await _videoService.shareVideo(_liveStreamId!);
    if (result != null) {
      setState(() {
        _sharesCount = result['shares_count'] ?? _sharesCount;
      });
    }
  }

  ////////////////////////////////////////////////////////////
  /// SHARE SYSTEM
  ////////////////////////////////////////////////////////////

  void _onShare(String streamTitle, String streamUrl) {
    _showShareSheet(streamTitle, streamUrl);
  }

  void _showShareSheet(String streamTitle, String streamUrl) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Share AGTV Live",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 25,
                runSpacing: 20,
                children: [
                   _shareIcon(Icons.chat, "WhatsApp", Colors.green, streamTitle, streamUrl),
                  _shareIcon(Icons.camera_alt, "Instagram", Colors.purple, streamTitle, streamUrl),
                  _shareIcon(Icons.facebook, "Facebook", Colors.blue, streamTitle, streamUrl),
                  _shareIcon(Icons.play_arrow, "YouTube", Colors.red, streamTitle, streamUrl),
                  _shareIcon(Icons.music_note, "TikTok", Colors.black, streamTitle, streamUrl),
                  _shareIcon(Icons.forum, "Threads", Colors.black87, streamTitle, streamUrl),
                  _shareIcon(Icons.snapchat, "Snapchat", Colors.orange, streamTitle, streamUrl),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _shareIcon(IconData icon, String name, Color color, String streamTitle, String streamUrl) {
    return Column(
      children: [
        InkWell(
          onTap: () async {
            Navigator.pop(context);
            _handleShareAPI();
            final String text = "🔴 WATCHING LIVE: $streamTitle\nJoin now: $streamUrl";
            final String encodedText = Uri.encodeComponent(text);
            final String encodedUrl = Uri.encodeComponent(streamUrl);

            Uri? targetUri;
            if (name == "WhatsApp") {
              targetUri = Uri.parse("https://wa.me/?text=$encodedText");
            } else if (name == "Facebook") {
              targetUri = Uri.parse("https://www.facebook.com/sharer/sharer.php?u=$encodedUrl&quote=$encodedText");
            } else if (name == "Threads") {
              targetUri = Uri.parse("https://threads.net/intent/post?text=$encodedText");
            } 

            bool launched = false;
            if (targetUri != null) {
              try {
                if (await canLaunchUrl(targetUri)) {
                  await launchUrl(targetUri, mode: LaunchMode.externalApplication);
                  launched = true;
                }
              } catch (e) {
                // Ignore failure, fall through to native share sheet below
              }
            }
            
            // Native Share Fallback (Catches TikTok, Snapchat, YouTube, and any disabled targets)
            if (!launched) {
              await Share.share(text);
            }
          },
          borderRadius: BorderRadius.circular(50),
          child: CircleAvatar(
            radius: 28,
            backgroundColor: color.withOpacity(0.1),
            child: Icon(icon, color: color, size: 30),
          ),
        ),
        const SizedBox(height: 6),
        Text(name, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  /// WHATSAPP FEEDBACK
  ////////////////////////////////////////////////////////////

  Future<void> _launchWhatsApp(String streamTitle, String streamUrl) async {
    final Uri url = Uri.parse(
      "https://wa.me/256703908047?text=${Uri.encodeComponent("Hello AGTV, I am currently watching: $streamTitle.  $streamUrl")}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("WhatsApp is not installed")),
      );
    }
  }

  ////////////////////////////////////////////////////////////
  /// RECORD SYSTEM
  ////////////////////////////////////////////////////////////
  
  Future<void> _startRecording(String videoUrl, String streamTitle) async {
    if (_isDownloading) return;

    if (videoUrl.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No video file available for download.")),
       );
       return;
    }

    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
      _isRecording = true;
    });

    try {
      Directory appDocDir = await getApplicationDocumentsDirectory();
      String savePath = '${appDocDir.path}/recorded_${DateTime.now().millisecondsSinceEpoch}.mp4';

      await _videoService.downloadVideo(
        url: videoUrl,
        savePath: savePath,
        onProgress: (progress) {
          setState(() {
            _downloadProgress = progress;
          });
        },
        onComplete: (success) {
          setState(() {
            _isDownloading = false;
            _isRecording = false;
          });
          if (success) {
            mySavedRecordings.add(streamTitle); // Keep legacy list for now
             ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Recording saved as $streamTitle")),
            );
          } else {
             ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Recording failed to start.")),
            );
          }
        }
      );

    } catch (e) {
      setState(() {
        _isDownloading = false;
        _isRecording = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  ////////////////////////////////////////////////////////////
  /// UI BUILD
  ////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWeatherAdvice(),          /// LIVE PLAYER (UPDATED)
          FutureBuilder<Map<String, dynamic>?>(
            future: _liveStreamFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  height: 220,
                  color: Colors.black,
                  child: const Center(
                    child: CircularProgressIndicator(color: AGTVTheme.green),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      AGTVVideoPlayer(
                        videoUrl: _videoUrl,
                        isLive: true,
                      ),
                      Positioned(
                        top: 15,
                        left: 15,
                        child: _buildLiveBadge(),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      _streamTitle,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          /// ACTION BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _actionBtn(
                  icon: _isLiked ? Icons.favorite : Icons.favorite_border,
                  label: 'Like ($_likesCount)',
                  color: _isLiked ? Colors.red : Colors.grey,
                  onTap: _handleLike,
                ),
                Column(
                  children: [
                    IconButton(
                        icon: _isDownloading
                            ? Stack(
                                alignment: Alignment.center,
                                children: [
                                  CircularProgressIndicator(
                                      value: _downloadProgress,
                                      color: Colors.red),
                                  const Icon(Icons.stop, color: Colors.red),
                                ],
                              )
                            : Icon(Icons.fiber_manual_record,
                                color: _isRecording ? Colors.red : Colors.grey),
                        onPressed: () {
                          if (!_isDownloading) {
                            _startRecording(_originalVideoUrl, _streamTitle);
                          }
                        }),
                    Text(_isDownloading ? '${(_downloadProgress * 100).toStringAsFixed(0)}%' : 'Record'),
                  ],
                ),
                _actionBtn(
                  icon: Icons.share,
                  label: 'Share ($_sharesCount)',
                  color: Colors.blue,
                  onTap: () {
                     _onShare(_streamTitle, _videoUrl);
                  },
                ),
                _actionBtn(
                  icon: Icons.chat,
                  label: 'WhatsApp',
                  color: Colors.green,
                  onTap: () {
                     _launchWhatsApp(_streamTitle, _videoUrl);
                  },
                ),
              ],
            ),
          ),

          /// COMING UP
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Coming Up Next",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          _buildComingUpCarousel(),

          /// CATEGORIES
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Explore Categories",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => _showAllCategories = !_showAllCategories),
                  child: Text(
                    _showAllCategories ? "Hide" : "Show All",
                    style: const TextStyle(
                      color: AGTVTheme.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _buildCategoryGrid(),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// WEATHER CARD
  ////////////////////////////////////////////////////////////

  Widget _buildWeatherAdvice() {
    return FutureBuilder<Map<String, dynamic>>(
      future: _weatherService.fetchAgriWeather(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(color: AGTVTheme.green),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return _weatherCard("26°C", "Stable weather for farming.", Icons.wb_sunny);
        }
        final data = snapshot.data!;
        return _weatherCard(
          "${data['temp']}°C",
          data['advice'],
          _getWeatherIcon(data['condition']),
        );
      },
    );
  }

  Widget _weatherCard(String temp, String advice, IconData icon) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AGTVTheme.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AGTVTheme.green),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Today's Advice: $temp", style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(advice, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    if (condition.contains("Rain")) return Icons.umbrella;
    if (condition.contains("Cloud")) return Icons.cloud;
    return Icons.wb_sunny;
  }

  ////////////////////////////////////////////////////////////
  /// CAROUSEL & GRID
  ////////////////////////////////////////////////////////////

  Widget _buildComingUpCarousel() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        children: [
          _upcomingCard("Cattle Health", "14:00", Colors.brown),
          _upcomingCard("Market Trends", "15:30", Colors.blue),
          _upcomingCard("Soil Science", "17:00", Colors.green),
        ],
      ),
    );
  }

  Widget _upcomingCard(String title, String time, Color color) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(time, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    final categories = [
      {"name": "News", "icon": Icons.article},
      {"name": "Sports", "icon": Icons.emoji_events},
      {"name": "Crops", "icon": Icons.agriculture},
      {"name": "Livestock", "icon": Icons.pets},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _showAllCategories ? categories.length : 2,
      itemBuilder: (context, index) {
        final cat = categories[index];
        return InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CategoryShowsScreen(category: cat["name"] as String),
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AGTVTheme.green,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(cat["icon"] as IconData, color: AGTVTheme.yellow),
                const SizedBox(width: 8),
                Text(cat["name"] as String, style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionBtn({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return Column(
      children: [
        IconButton(icon: Icon(icon, color: color), onPressed: onTap),
        Text(label),
      ],
    );
  }

  Widget _buildLiveBadge() {
    return FadeTransition(
      opacity: _pulseController,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          "LIVE",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}