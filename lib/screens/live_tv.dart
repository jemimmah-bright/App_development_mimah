// lib/screens/live_tv.dart

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/agtv_theme.dart';
import 'category_shows_screen.dart';
import '../services/weather_service.dart';

/// Global list for recording simulation
List<String> mySavedRecordings = [];

class LiveTvScreen extends StatefulWidget {
  const LiveTvScreen({super.key});

  @override
  State<LiveTvScreen> createState() => _LiveTvScreenState();
}

class _LiveTvScreenState extends State<LiveTvScreen>
    with SingleTickerProviderStateMixin {
  bool _isLiked = false;
  bool _isRecording = false;
  bool _showAllCategories = false;

  late AnimationController _pulseController;

  final WeatherService _weatherService = WeatherService();

  /// INIT
  @override
  void initState() {
    super.initState();

    _pulseController =
        AnimationController(vsync: this, duration: const Duration(seconds: 1))
          ..repeat(reverse: true);
  }

  /// DISPOSE
  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  ////////////////////////////////////////////////////////////
  /// SHARE SYSTEM
  ////////////////////////////////////////////////////////////

  void _onShare() {
    _showShareSheet();
  }

  void _showShareSheet() {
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
                  _shareIcon(Icons.chat, "WhatsApp", Colors.green),
                  _shareIcon(Icons.camera_alt, "Instagram", Colors.purple),
                  _shareIcon(Icons.facebook, "Facebook", Colors.blue),
                  _shareIcon(Icons.play_arrow, "YouTube", Colors.red),
                  _shareIcon(Icons.music_note, "TikTok", Colors.black),
                  _shareIcon(Icons.forum, "Threads", Colors.black87),
                  _shareIcon(Icons.snapchat, "Snapchat", Colors.orange),
                ],
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _shareIcon(
    IconData icon,
    String name,
    Color color,
  ) {
    return Column(
      children: [
        InkWell(
          onTap: () async {
            Navigator.pop(context);

            await Share.share(
              "🔴 WATCHING LIVE: AGTV Morning Show\n"
              "Join now: https://agtv.live",
            );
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
  /// WHATSAPP FEEDBACK BUTTON
  ////////////////////////////////////////////////////////////

  Future<void> _launchWhatsApp() async {
    final Uri url = Uri.parse(
      "https://wa.me/256703908047?text=${Uri.encodeComponent("Hello AGTV, I would like to share feedback.")}",
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("WhatsApp is not installed"),
        ),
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
          _buildWeatherAdvice(),

          /// LIVE PLAYER
          Stack(
            children: [
              Container(
                height: 220,
                width: double.infinity,
                color: Colors.black,
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 60,
                ),
              ),
              Positioned(
                top: 15,
                left: 15,
                child: _buildLiveBadge(),
              ),
            ],
          ),

          /// ACTION BUTTONS
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _actionBtn(
                  icon: _isLiked
                      ? Icons.favorite
                      : Icons.favorite_border,
                  label: 'Like',
                  color: _isLiked ? Colors.red : Colors.grey,
                  onTap: () {
                    setState(() {
                      _isLiked = !_isLiked;
                    });
                  },
                ),

                _actionBtn(
                  icon: Icons.fiber_manual_record,
                  label: _isRecording ? 'Stop' : 'Record',
                  color: _isRecording ? Colors.red : Colors.grey,
                  onTap: () {
                    setState(() {
                      _isRecording = !_isRecording;

                      if (_isRecording) {
                        mySavedRecordings.add(
                          "Recording ${DateTime.now()}",
                        );
                      }
                    });
                  },
                ),

                _actionBtn(
                  icon: Icons.share,
                  label: 'Share',
                  color: Colors.blue,
                  onTap: _onShare,
                ),

                _actionBtn(
                  icon: Icons.chat,
                  label: 'WhatsApp',
                  color: Colors.green,
                  onTap: _launchWhatsApp,
                ),
              ],
            ),
          ),

          //////////////////////////////////////////////////////
          /// COMING UP
          //////////////////////////////////////////////////////

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              "Coming Up Next",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          _buildComingUpCarousel(),

          //////////////////////////////////////////////////////
          /// CATEGORIES
          //////////////////////////////////////////////////////

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Explore Categories",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                TextButton(
                  onPressed: () {
                    setState(() {
                      _showAllCategories =
                          !_showAllCategories;
                    });
                  },
                  child: Text(
                    _showAllCategories
                        ? "Hide"
                        : "Show All",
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
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: LinearProgressIndicator(
              color: AGTVTheme.green,
            ),
          );
        }

        if (snapshot.hasError ||
            !snapshot.hasData) {
          return _weatherCard(
            "26°C",
            "Stable weather for farming.",
            Icons.wb_sunny,
          );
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

  Widget _weatherCard(
    String temp,
    String advice,
    IconData icon,
  ) {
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
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  "Today's Advice: $temp",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  advice,
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getWeatherIcon(String condition) {
    if (condition.contains("Rain")) {
      return Icons.umbrella;
    }

    if (condition.contains("Cloud")) {
      return Icons.cloud;
    }

    return Icons.wb_sunny;
  }

  ////////////////////////////////////////////////////////////
  /// COMING UP CAROUSEL
  ////////////////////////////////////////////////////////////

  Widget _buildComingUpCarousel() {
    return SizedBox(
      height: 100,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.all(16),
        children: [
          _upcomingCard(
              "Cattle Health", "14:00", Colors.brown),

          _upcomingCard(
              "Market Trends", "15:30", Colors.blue),

          _upcomingCard(
              "Soil Science", "17:00", Colors.green),
        ],
      ),
    );
  }

  Widget _upcomingCard(
    String title,
    String time,
    Color color,
  ) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius:
            BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Text(
            time,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
                fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// CATEGORY GRID
  ////////////////////////////////////////////////////////////

  Widget _buildCategoryGrid() {
    final categories = [
      {"name": "News", "icon": Icons.article},
      {"name": "Sports", "icon": Icons.emoji_events},
      {"name": "Crops", "icon": Icons.agriculture},
      {"name": "Livestock", "icon": Icons.pets},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _showAllCategories
          ? categories.length
          : 2,
      itemBuilder: (context, index) {
        final category =
            categories[index];

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    CategoryShowsScreen(
                  category: category["name"]
                      as String,
                ),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: AGTVTheme.green,
              borderRadius:
                  BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                Icon(
                  category["icon"]
                      as IconData,
                  color: AGTVTheme.yellow,
                ),
                const SizedBox(width: 8),
                Text(
                  category["name"]
                      as String,
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  ////////////////////////////////////////////////////////////
  /// ACTION BUTTON
  ////////////////////////////////////////////////////////////

  Widget _actionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: color),
          onPressed: onTap,
        ),
        Text(label),
      ],
    );
  }

  ////////////////////////////////////////////////////////////
  /// LIVE BADGE
  ////////////////////////////////////////////////////////////

  Widget _buildLiveBadge() {
    return FadeTransition(
      opacity: _pulseController,
      child: Container(
        padding:
            const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius:
              BorderRadius.circular(4),
        ),
        child: const Text(
          "LIVE",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}