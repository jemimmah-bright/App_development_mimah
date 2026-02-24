import 'package:flutter/material.dart';
import '../theme/agtv_theme.dart';
import 'video_player_screen.dart';

class ShowsScreen extends StatelessWidget {
  // MUST have a const constructor to be used in the const list in home.dart
  const ShowsScreen({super.key}); 

  // Dummy list of recorded show titles
  final List<String> recordedShows = const [
    "Harvesting Techniques: Maize",
    "Pest Control in Vegetable Gardens",
    "Modern Irrigation Systems",
    "Livestock Management 101",
    "Market Trends for Export Crops",
    "Soil Testing and Fertilizers",
    "The History of Ugandan Agriculture",
    "Agri-Finance and Loans",
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Recorded Shows & On-Demand",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AGTVTheme.green),
          ),
          const SizedBox(height: 20),
          
          // Grid View for Recorded Shows
          GridView.builder(
            shrinkWrap: true, // Allows GridView inside SingleChildScrollView
            physics: const NeverScrollableScrollPhysics(), // Disables GridView's own scrolling
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 10.0,
              childAspectRatio: 0.75, // Aspect ratio of cards
            ),
            itemCount: recordedShows.length,
            itemBuilder: (context, index) {
              return _buildShowCard(context, recordedShows[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildShowCard(BuildContext context, String title) {
  return InkWell(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(title: title, category: "Recorded Show"),
        ),
      );
    },
    child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Placeholder
            Container(
              height: 100,
              decoration: BoxDecoration(
                color: AGTVTheme.yellow.withOpacity(0.5),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
              ),
              child: const Center(
                child: Icon(Icons.videocam, size: 40, color: AGTVTheme.green),
              ),
            ),
            
            // Show Details
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
              child: Text(
                "Duration: 45 min",
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}