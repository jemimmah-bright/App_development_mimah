import 'package:flutter/material.dart';
import '../../theme/agtv_theme.dart';
import '../../widgets/agtv_button.dart';

class OnboardingWrapper extends StatefulWidget {
  const OnboardingWrapper({super.key});

  @override
  State<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends State<OnboardingWrapper> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<Map<String, dynamic>> _pages = [
    {
      "title": "Watch AGtv Anywhere",
      "desc": "Your TV in Your Pocket. Access live broadcasts on the go.",
      "icon": Icons.live_tv,
      "color": AGTVTheme.green
    },
    {
      "title": "Record & Watch Later",
      "desc": "Missed a show? Record live programs and watch them offline.",
      "icon": Icons.video_settings,
      "color": AGTVTheme.yellow
    },
    {
      "title": "Stay Updated",
      "desc": "Get personalized reminders and breaking news alerts.",
      "icon": Icons.notifications_active,
      "color": AGTVTheme.green
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            onPageChanged: (idx) => setState(() => _currentPage = idx),
            itemCount: _pages.length,
            itemBuilder: (context, i) => _buildPage(_pages[i]),
          ),
          Positioned(
            bottom: 50,
            left: 24,
            right: 24,
            child: AGTVButton(
              text: _currentPage == 2 ? "Get Started" : "Next",
              onPressed: () {
                if (_currentPage < 2) {
                  _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                } else {
                  Navigator.pushReplacementNamed(context, '/login');
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> data) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(data['icon'], size: 150, color: data['color']),
          const SizedBox(height: 40),
          Text(data['title'], style: AGTVTheme.themeData.textTheme.headlineMedium, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Text(data['desc'], textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.grey)),
        ],
      ),
    );
  }
}