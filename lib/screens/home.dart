// lib/screens/home.dart

import 'dart:async'; // Required for the Timer
import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'live_tv.dart'; 
import 'shows_screen.dart'; 
import 'profile_screen.dart'; 
import 'notifications.dart'; 
import '../services/video_service.dart';

class HomeScreen extends StatefulWidget {
  final bool isAuthenticated;
  const HomeScreen({super.key, this.isAuthenticated = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  late ScrollController _tickerController;
  Timer? _timer;
  
  // Now populated dynamically in build or search
  List<String> get _allItems {
    return [
      ..._videoService.videos.map((v) => v['title'].toString()),
      "News", "Sports", "Crops", "Livestock"
    ];
  }

  List<String> _searchResults = [];
  bool _isSearching = false;

  late final VideoService _videoService;
  late final List<Widget> _screens; 

  @override
  void initState() {
    super.initState();
    _tickerController = ScrollController();
    _videoService = VideoService();
    _videoService.addListener(_onVideoChanged);
    _videoService.fetchVideos();
    
    _screens = [
      const LiveTvScreen(), 
      const ShowsScreen(),  
      const ProfileScreen(), 
    ];

    // Start the timer after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScroll());
  }

  // CORRECTED: Smooth pixel-by-pixel scrolling logic
  void _startAutoScroll() {
    _timer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_tickerController.hasClients) {
        double maxScroll = _tickerController.position.maxScrollExtent;
        double currentScroll = _tickerController.offset;

        // If we reach the end, jump back to start to loop
        if (currentScroll >= maxScroll) {
          _tickerController.jumpTo(0);
        } else {
          // Move by 1 pixel every 50ms. 
          // Decrease milliseconds or increase '+ 1' to make it faster.
          _tickerController.jumpTo(currentScroll + 1);
        }
      }
    });
  }

  void _onVideoChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _videoService.removeListener(_onVideoChanged);
    _timer?.cancel(); // Important: stop the timer when screen is closed
    _tickerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _isSearching = false;
        _searchResults = [];
      } else {
        _isSearching = true;
        _searchResults = _allItems
            .where((item) => item.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      _isSearching = false; 
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AGTVTheme.green,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Center(
            child: Text("AGtv", 
              style: TextStyle(color: AGTVTheme.yellow, fontWeight: FontWeight.bold, fontSize: 20)),
          ),
        ),
        leadingWidth: 70,
        title: Container(
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: _onSearchChanged, 
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Search items or shows...',
              hintStyle: TextStyle(color: Colors.white70, fontSize: 14),
              prefixIcon: Icon(Icons.search, color: Colors.white70, size: 20),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () => Navigator.push(context, 
              MaterialPageRoute(builder: (context) => const NotificationsScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!_isSearching && _selectedIndex == 0)
            Container(
              height: 40,
              color: AGTVTheme.yellow,
              child: ListView(
                controller: _tickerController,
                scrollDirection: Axis.horizontal,
                physics: const NeverScrollableScrollPhysics(), // Prevent manual dragging
                children: const [
                  _TickerItem(text: "• Maize: UGX 1,200/kg ↑ "),
                  _TickerItem(text: "• Coffee: UGX 8,500/kg ↓ "),
                  _TickerItem(text: "• Milk: UGX 1,500/L - "),
                  _TickerItem(text: "• Vanilla: UGX 55,000/kg ↑ "),
                  _TickerItem(text: "• Beans: UGX 3,000/kg ↑ "),
                  // Duplicate items so the list is wide enough to scroll
                  _TickerItem(text: "• Maize: UGX 1,200/kg ↑ "),
                  _TickerItem(text: "• Coffee: UGX 8,500/kg ↓ "),
                ],
              ),
            ),
          Expanded(
            child: _isSearching ? _buildSearchResults() : _screens[_selectedIndex],
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.black, 
        selectedItemColor: AGTVTheme.green,
        unselectedItemColor: Colors.white54,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.video_library), label: 'Shows'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_searchResults.isEmpty) {
      return const Center(child: Text("No items found matching your search."));
    }
    return ListView.builder(
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: const Icon(Icons.play_circle_fill, color: AGTVTheme.green),
          title: Text(_searchResults[index]),
          trailing: const Icon(Icons.arrow_forward_ios, size: 14),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Opening: ${_searchResults[index]}")),
            );
          },
        );
      },
    );
  }
}

class _TickerItem extends StatelessWidget {
  final String text;
  const _TickerItem({required this.text});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15), 
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black))
    )
  );
}