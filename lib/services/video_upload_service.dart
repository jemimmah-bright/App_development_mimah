import 'dart:io';
import 'package:dio/dio.dart';

class VideoService {
  final Dio _dio = Dio();

  Future<void> uploadVideo({
    required File videoFile,
    required String title,
    required String category,
    required Function(double) onProgress, // Callback for the progress bar
    required Function(bool) onComplete,
  }) async {
    try {
      String fileName = videoFile.path.split('/').last;

      // Create the form data
      FormData formData = FormData.fromMap({
        "title": title,
        "category": category,
        "video_file": await MultipartFile.fromFile(videoFile.path, filename: fileName),
      });

      // Send the request with progress tracking
      Response response = await _dio.post(
        "http://192.168.3.19:8000/api/upload/", // Use your IP from api_config.dart
        data: formData,
        onSendProgress: (int sent, int total) {
          double progress = sent / total;
          onProgress(progress); // Send 0.0 to 1.0 to the UI
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        onComplete(true);
      } else {
        onComplete(false);
      }
    } catch (e) {
      print("Upload Error: $e");
      onComplete(false);
    }
  }

  // Added inside the class
  Future<Map<String, dynamic>?> fetchLiveStream() async {
    try {
      // Replaced with your actual server IP
      final response = await _dio.get("http://192.168.3.19:8000/api/live-now/");

      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print("Error fetching live stream: $e");
    }

    return null;
  }

  // Record/Download Video
  Future<void> downloadVideo({
    required String url,
    required String savePath,
    required Function(double) onProgress,
    required Function(bool) onComplete,
  }) async {
    try {
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            onProgress(received / total);
          }
        },
      );
      onComplete(true);
    } catch (e) {
      print("Download Error: $e");
      onComplete(false);
    }
  }
}