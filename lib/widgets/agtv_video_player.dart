import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';

class AGTVVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool isLive;

  const AGTVVideoPlayer({super.key, required this.videoUrl, this.isLive = false});

  @override
  State<AGTVVideoPlayer> createState() => _AGTVVideoPlayerState();
}

class _AGTVVideoPlayerState extends State<AGTVVideoPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;
  bool _hasError = false;
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    initializePlayer();
  }

  Future<void> initializePlayer() async {
    try {
      // We use networkUrl to stream from your Django backend or a Live URL
      _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      
      await _videoPlayerController.initialize().timeout(const Duration(seconds: 8));

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController,
        autoPlay: true,
        looping: false,
        isLive: widget.isLive, // This handles the "Live" UI specifically
        aspectRatio: 16 / 9,
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Text(
              "Stream Error: $errorMessage",
              style: const TextStyle(color: Colors.white),
            ),
          );
        },
      );
    } catch (e) {
      print("Video Player Error: $e");
      _hasError = true;
      _errorMessage = e.toString();
    } finally {
      if (mounted) {
        setState(() {});
      }
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          color: Colors.black,
          alignment: Alignment.center,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 42),
              const SizedBox(height: 10),
              Text(
                "Unable to play video.\nURL: ${widget.videoUrl}",
                style: const TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: _chewieController != null && 
             _chewieController!.videoPlayerController.value.isInitialized
          ? Chewie(controller: _chewieController!)
          : const Center(child: CircularProgressIndicator(color: Colors.green)),
    );
  }
}