import 'package:flutter/foundation.dart';

class VideoService extends ChangeNotifier {
  // Singleton instance
  static final VideoService _instance = VideoService._internal();

  factory VideoService() {
    return _instance;
  }

  VideoService._internal();

  // ===============================
  // RECORDED VIDEOS
  // ===============================

  final List<String> _videos = [
    "Harvesting Techniques: Maize",
    "Pest Control in Vegetable Gardens",
    "Modern Irrigation Systems",
    "Livestock Management 101",
    "Market Trends for Export Crops",
    "Soil Testing and Fertilizers",
    "The History of Ugandan Agriculture",
    "Agri-Finance and Loans",
  ];

  List<String> get videos => List.unmodifiable(_videos);

  void addVideo(String title) {
    if (title.trim().isNotEmpty && !_videos.contains(title)) {
      _videos.add(title);
      notifyListeners();
    }
  }

  void deleteVideo(String title) {
    if (_videos.contains(title)) {
      _videos.remove(title);
      notifyListeners();
    }
  }

  // ===============================
  // LIVE TV STREAM
  // ===============================

  String _liveStreamUrl = "https://example.com/live/stream.m3u8";

  String get liveStreamUrl => _liveStreamUrl;

  Future<Map<String, dynamic>?> fetchLiveStream() async {
    await Future.delayed(const Duration(seconds: 1));

    return {
      "url": _liveStreamUrl,
      "title": "AGTV Live",
      "isLive": true
    };
  }

  void updateLiveStream(String url) {
    if (url.isNotEmpty) {
      _liveStreamUrl = url;
      notifyListeners();
    }
  }
}