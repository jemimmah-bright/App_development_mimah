import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'api_config.dart';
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

  List<Map<String, dynamic>> _videos = [];

  Future<void> fetchVideos() async {
    try {
      final response = await http.get(Uri.parse(ApiConfig.videosUrl));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        _videos = List<Map<String, dynamic>>.from(data);
        notifyListeners();
      }
    } catch (e) {
      print("Error fetching videos: $e");
    }
  }

  List<Map<String, dynamic>> get videos => List.unmodifiable(_videos);

  void addVideo(Map<String, dynamic> videoData) {
    _videos.add(videoData);
    notifyListeners();
  }

  void deleteVideo(String title) {
    _videos.removeWhere((v) => v['title'] == title);
    notifyListeners();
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