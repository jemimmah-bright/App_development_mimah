import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/agtv_theme.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String title;
  final String category;

  const VideoPlayerScreen({
    super.key,
    required this.title,
    required this.category,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  bool _isFullScreen = false;

  // Function to handle the transition back to portrait/normal mode
  Future<void> _exitFullScreen() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    setState(() {
      _isFullScreen = false;
    });
  }

  void _toggleFullScreen() {
    if (_isFullScreen) {
      _exitFullScreen();
    } else {
      setState(() {
        _isFullScreen = true;
      });
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  @override
  void dispose() {
    // Force reset when leaving the screen entirely
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // PopScope prevents the user from accidentally exiting the app 
    // while in full screen; it minimizes first.
    return PopScope(
      canPop: !_isFullScreen,
      onPopInvokedWithResult: (didPop, result) {
        if (_isFullScreen) {
          _exitFullScreen();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          top: !_isFullScreen,
          child: Column(
            children: [
              // THE PLAYER AREA
              Expanded(
                flex: _isFullScreen ? 1 : 0,
                child: Stack(
                  children: [
                    // Video Content Placeholder
                    AspectRatio(
                      aspectRatio: _isFullScreen 
                          ? MediaQuery.of(context).size.aspectRatio 
                          : 16 / 9,
                      child: Container(
                        color: Colors.grey[900],
                        child: const Center(
                          child: Icon(Icons.play_circle_outline, 
                              size: 80, color: AGTVTheme.yellow),
                        ),
                      ),
                    ),
                    
                    // Back Button (Visible when NOT full screen or as an overlay)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () {
                            if (_isFullScreen) {
                              _exitFullScreen();
                            } else {
                              Navigator.pop(context);
                            }
                          },
                        ),
                      ),
                    ),

                    // Fullscreen Toggle Button
                    Positioned(
                      bottom: 10,
                      right: 10,
                      child: IconButton(
                        icon: Icon(
                          _isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: _toggleFullScreen,
                      ),
                    ),
                  ],
                ),
              ),

              // INFO SECTION (Hidden in Full Screen)
              if (!_isFullScreen)
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.category.toUpperCase(),
                            style: const TextStyle(
                                color: AGTVTheme.green, 
                                fontWeight: FontWeight.bold, 
                                letterSpacing: 1.2)),
                        const SizedBox(height: 10),
                        Text(widget.title,
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold)),
                        const Divider(height: 30),
                        const Text(
                          "Tap the back arrow to return to the news list, or use the square icon to expand the video to full screen.",
                          style: TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}