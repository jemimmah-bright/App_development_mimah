import 'package:flutter/material.dart';

// You will need to import your existing screens if you link back to them, 
// but for this example, we focus on the Smart Closet structure.

class SmartClosetScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // For 'My Items' and 'Planned Outfits'
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Smart Closet 🗄️',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelStyle: TextStyle(fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'My Items', icon: Icon(Icons.checkroom)),
              Tab(text: 'Planned Outfits', icon: Icon(Icons.calendar_today)),
            ],
          ),
        ),
        
        // Action Button - Floating Action Button for the main feature (Mix & Match)
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            // TODO: Implement navigation to the AI Stylist recommendation screen
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('AI Stylist is generating a new look!')),
            );
          },
          label: const Text('Mix & Match', style: TextStyle(fontSize: 16)),
          icon: const Icon(Icons.auto_fix_high), // AI Stylist icon
          backgroundColor: Colors.deepPurpleAccent,
          foregroundColor: Colors.white,
        ),

        body: TabBarView(
          children: [
            // --- Tab 1: My Items (Digital Closet) ---
            _buildMyItemsTab(),
            
            // --- Tab 2: Planned Outfits ---
            _buildPlannedOutfitsTab(),
          ],
        ),
      ),
    );
  }

  // --- Helper Widget for the 'My Items' Tab ---
  Widget _buildMyItemsTab() {
    // Placeholder items to simulate the user's digital closet [cite: 13]
    final List<String> closetItems = [
      'Deep Purple Dress', 
      'Beige Trousers', 
      'Rose Gold Necklace', 
      'African Print Scarf', 
      'Leather Sandals',
      'White Blouse',
    ];

    return GridView.builder(
      padding: const EdgeInsets.all(12.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // Three items per row
        crossAxisSpacing: 10.0,
        mainAxisSpacing: 10.0,
        childAspectRatio: 0.7, // Adjust ratio for better look
      ),
      itemCount: closetItems.length,
      itemBuilder: (context, index) {
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Placeholder for item image 
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                  ),
                  child: Icon(
                    Icons.inventory_2_outlined, 
                    size: 40, 
                    color: Colors.deepPurple.withOpacity(0.5),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text(
                  closetItems[index],
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Helper Widget for the 'Planned Outfits' Tab ---
  Widget _buildPlannedOutfitsTab() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        // Card for planning an outfit for an event [cite: 15]
        _buildOutfitPlanCard(
          title: 'Weekend Casual Look',
          items: 'Trousers, Blouse, Sandals',
          date: 'Sat, Nov 9',
          color: Colors.orange.shade100,
        ),
        // Card for planning an outfit for work/travel [cite: 15]
        _buildOutfitPlanCard(
          title: 'Office Presentation',
          items: 'Deep Purple Dress, Rose Gold Necklace',
          date: 'Mon, Nov 11',
          color: Colors.deepPurple.shade100,
        ),
        // Share button to fulfill the "share looks with friends" feature [cite: 15]
        const SizedBox(height: 20),
        ElevatedButton.icon(
          onPressed: () {
            ScaffoldMessenger.of(null!).showSnackBar(
              const SnackBar(content: Text('Sharing your planned looks!')),
            );
          },
          icon: const Icon(Icons.share, color: Colors.white),
          label: const Text('Share Looks with Friends', style: TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.pinkAccent, // A soft Rose Gold proxy
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ],
    );
  }

  Widget _buildOutfitPlanCard({
    required String title,
    required String items,
    required String date,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      color: color,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.check_circle_outline, color: Colors.deepPurple),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text('Items: $items'),
        trailing: Text(date, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}