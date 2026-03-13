import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/agtv_theme.dart';
import '../services/video_upload_service.dart'; // Ensure this matches your filename

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  // We use the new VideoService with Dio support
  final VideoService _apiService = VideoService();
  
  final TextEditingController _videoTitleController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  XFile? _selectedVideo;
  bool _isUploading = false;
  double _uploadProgress = 0.0; // New: Tracks 0.0 to 1.0
  String _selectedCategory = "News"; // Default category

  final List<String> _categories = ["News", "Sports", "Crops", "Livestock"];

  @override
  void dispose() {
    _videoTitleController.dispose();
    super.dispose();
  }

  void _showAddVideoDialog() {
    _videoTitleController.clear();
    _selectedVideo = null;
    setState(() {
      _isUploading = false;
      _uploadProgress = 0.0;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: const Text("Upload New Video"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _videoTitleController,
                    decoration: const InputDecoration(
                      labelText: "Video Title",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Category Dropdown
                  const Text("Category", style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedCategory,
                    items: _categories.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setDialogState(() => _selectedCategory = val!);
                    },
                  ),
                  const SizedBox(height: 16),

                  ElevatedButton.icon(
                    onPressed: _isUploading
                        ? null
                        : () async {
                            final XFile? video = await _picker.pickVideo(
                                source: ImageSource.gallery);
                            if (video != null) {
                              setDialogState(() => _selectedVideo = video);
                            }
                          },
                    icon: const Icon(Icons.video_file),
                    label: Text(_selectedVideo == null ? "Select Video" : "Change Video"),
                  ),
                  
                  if (_selectedVideo != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        "File: ${_selectedVideo!.name}",
                        style: const TextStyle(fontSize: 12, color: Colors.blueGrey),
                      ),
                    ),

                  // PROGRESS BAR SECTION
                  if (_isUploading) ...[
                    const SizedBox(height: 20),
                    LinearProgressIndicator(
                      value: _uploadProgress,
                      backgroundColor: Colors.grey[200],
                      color: AGTVTheme.green,
                      minHeight: 8,
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        "${(_uploadProgress * 100).toStringAsFixed(0)}% Uploading...",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ]
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: _isUploading ? null : () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AGTVTheme.green),
                onPressed: (_isUploading || _selectedVideo == null)
                    ? null
                    : () async {
                        final title = _videoTitleController.text.trim();
                        if (title.isEmpty) return;

                        setDialogState(() => _isUploading = true);

                        // Call the service
                        await _apiService.uploadVideo(
                          videoFile: File(_selectedVideo!.path), // Convert XFile to File
                          title: title,
                          category: _selectedCategory,
                          onProgress: (progress) {
                            // Update the dialog UI
                            setDialogState(() {
                              _uploadProgress = progress;
                            });
                          },
                          onComplete: (success) {
                            if (context.mounted) {
                              Navigator.pop(context); // Close Dialog
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(success ? "Uploaded Successfully!" : "Upload Failed"),
                                  backgroundColor: success ? AGTVTheme.green : Colors.red,
                                ),
                              );
                            }
                          },
                        );
                      },
                child: const Text("Start Upload", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        });
      },
    );
  }

  // Analytics UI remains similar to your original design
  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 30),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("AGtv Admin Control"),
        backgroundColor: AGTVTheme.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Performance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              children: [
                _buildAnalyticsCard("Live Now", "432", Icons.live_tv, Colors.red),
                _buildAnalyticsCard("Total Users", "12.5k", Icons.people, Colors.blue),
                _buildAnalyticsCard("Today's Likes", "1.2k", Icons.thumb_up, Colors.orange),
                _buildAnalyticsCard("System Health", "Good", Icons.check_circle, Colors.green),
              ],
            ),
            const SizedBox(height: 25),
            const Text("Quick Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListTile(
              tileColor: AGTVTheme.green.withOpacity(0.1),
              leading: const Icon(Icons.upload, color: AGTVTheme.green),
              title: const Text("Upload New Content"),
              subtitle: const Text("Add MP4 or HLS streams to the library"),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showAddVideoDialog,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddVideoDialog,
        label: const Text("Upload Video"),
        icon: const Icon(Icons.add),
        backgroundColor: AGTVTheme.yellow,
        foregroundColor: Colors.black,
      ),
    );
  }
}