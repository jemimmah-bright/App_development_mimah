import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'api_config.dart';
import 'user_state.dart';

class VideoService {
  final Dio _dio = Dio();

  // =========================
  // Upload Video
  // =========================
  Future<void> uploadVideo({
    required XFile videoFile,
    required String title,
    required String category,
    required Function(double) onProgress,
    required Function(bool) onComplete,
  }) async {
    try {
      String fileName = videoFile.name;
      final bytes = await videoFile.readAsBytes();

      FormData formData = FormData.fromMap({
        "title": title,
        "category": category,
        "video_file": MultipartFile.fromBytes(
          bytes,
          filename: fileName,
        ),
      });

      Response response = await _dio.post(
        ApiConfig.uploadUrl,
        data: formData,
        options: Options(headers: {
          "Authorization": "Token ${UserState.token}",
        }),
        onSendProgress: (sent, total) {
          double progress = sent / total;
          onProgress(progress);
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

  // =========================
  // Add External Live Stream
  // =========================
  Future<bool> addExternalLiveStream({
    required String title,
    required String category,
    required String hlsUrl,
  }) async {
    try {
      FormData formData = FormData.fromMap({
        "title": title,
        "category": category,
        "hls_playlist_url": hlsUrl,
      });

      Response response = await _dio.post(
        ApiConfig.uploadUrl,
        data: formData,
        options: Options(headers: {
          "Authorization": "Token ${UserState.token}",
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true;
      }
    } catch (e) {
      print("Add External Stream Error: $e");
    }
    return false;
  }

  // =========================
  // SET VIDEO AS LIVE  ✅ FIX ADDED
  // =========================
  Future<bool> setLiveStream(int id) async {
    try {
      final response = await _dio.post(
        "${ApiConfig.baseUrl}/api/videos/$id/set-live/",
        options: Options(headers: {
          "Authorization": "Token ${UserState.token}",
        }),
      );

      if (response.statusCode == 200) {
        return true;
      }
    } catch (e) {
      print("Set Live Error: $e");
    }
    return false;
  }

  // =========================
  // Rename Video
  // =========================
  Future<bool> renameVideo(int id, String newTitle) async {
    try {
      final response = await _dio.patch(
        "${ApiConfig.baseUrl}/api/videos/$id/",
        data: {"title": newTitle},
        options: Options(headers: {
          "Authorization": "Token ${UserState.token}",
        }),
      );

      if (response.statusCode == 200) {
        return true;
      }
    } catch (e) {
      print("Rename Error: $e");
    }
    return false;
  }

  // =========================
  // Delete Video
  // =========================
  Future<bool> deleteVideo(int id) async {
    try {
      final response =
          await _dio.delete("${ApiConfig.baseUrl}/api/videos/$id/",
            options: Options(headers: {
              "Authorization": "Token ${UserState.token}",
            }),
          );

      if (response.statusCode == 204) {
        return true;
      }
    } catch (e) {
      print("Error deleting video: $e");
    }
    return false;
  }

  // =========================
  // Fetch Live Stream
  // =========================
  Future<Map<String, dynamic>?> fetchLiveStream() async {
    try {
      final options = UserState.token.isNotEmpty
          ? Options(headers: {"Authorization": "Token ${UserState.token}"})
          : null;
      final response = await _dio.get(ApiConfig.liveNowUrl, options: options);

      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print("Error fetching live stream: $e");
    }

    return null;
  }

  // =========================
  // Like Video
  // =========================
  Future<Map<String, dynamic>?> likeVideo(int id) async {
    try {
      final response = await _dio.post(
        "${ApiConfig.baseUrl}/api/videos/$id/like/",
        options: Options(headers: {
          "Authorization": "Token ${UserState.token}",
        }),
      );

      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print("Like Error: $e");
    }
    return null;
  }

  // =========================
  // Share Video
  // =========================
  Future<Map<String, dynamic>?> shareVideo(int id) async {
    try {
      final response = await _dio.post(
        "${ApiConfig.baseUrl}/api/videos/$id/share/",
      );

      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      print("Share Error: $e");
    }
    return null;
  }

  // =========================
  // Download Video
  // =========================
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