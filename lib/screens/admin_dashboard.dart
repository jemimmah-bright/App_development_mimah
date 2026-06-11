import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'dart:convert';
import '../theme/agtv_theme.dart';
import '../services/video_upload_service.dart';
import '../services/api_config.dart';
import '../services/user_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final VideoService _apiService = VideoService();
  final TextEditingController _videoTitleController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  XFile? _selectedVideo;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  String _selectedCategory = "News";

  final List<String> _categories = ["News", "Sports", "Crops", "Livestock"];
  List<Map<String, dynamic>> _uploadedVideos = [];
  Map<String, dynamic>? _adminStats;
  bool _isLoadingContent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchAdminData();
    });
  }

  Future<void> _fetchAdminData() async {
    if (!UserState.isAdmin || UserState.token.isEmpty) {
      return;
    }

    setState(() => _isLoadingContent = true);
    try {
      final headers = {"Authorization": "Token ${UserState.token}"};
      final videosRes = await http.get(Uri.parse(ApiConfig.videosUrl), headers: headers);
      final statsRes = await http.get(Uri.parse(ApiConfig.adminStatsUrl), headers: headers);
      
      if (videosRes.statusCode == 200 && statsRes.statusCode == 200) {
        setState(() {
          _uploadedVideos = List<Map<String, dynamic>>.from(json.decode(videosRes.body));
          _adminStats = json.decode(statsRes.body);
        });
      } else if (statsRes.statusCode == 403 || statsRes.statusCode == 401) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Admin authorization failed")),
          );
        }
      }
    } catch (e) {
      print("Error fetching admin data: $e");
    } finally {
      if (mounted) setState(() => _isLoadingContent = false);
    }
  }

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
                    decoration: const InputDecoration(labelText: "Video Title", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  const Text("Category", style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedCategory,
                    items: _categories.map((String value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                    onChanged: (val) => setDialogState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _isUploading ? null : () async {
                      final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
                      if (video != null) setDialogState(() => _selectedVideo = video);
                    },
                    icon: const Icon(Icons.video_file),
                    label: Text(_selectedVideo == null ? "Select Video" : "Change Video"),
                  ),
                  if (_selectedVideo != null) Padding(padding: const EdgeInsets.only(top: 8.0), child: Text("File: ${_selectedVideo!.name}", style: const TextStyle(fontSize: 12, color: Colors.blueGrey))),
                  if (_isUploading) ...[
                    const SizedBox(height: 20),
                    LinearProgressIndicator(value: _uploadProgress, backgroundColor: Colors.grey[200], color: AGTVTheme.green, minHeight: 8),
                    const SizedBox(height: 8),
                    Center(child: Text("${(_uploadProgress * 100).toStringAsFixed(0)}% Uploading...", style: const TextStyle(fontWeight: FontWeight.bold))),
                  ]
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: _isUploading ? null : () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AGTVTheme.green),
                onPressed: (_isUploading || _selectedVideo == null) ? null : () async {
                  final title = _videoTitleController.text.trim();
                  if (title.isEmpty) return;
                  setDialogState(() => _isUploading = true);
                  await _apiService.uploadVideo(
                    videoFile: _selectedVideo!,
                    title: title,
                    category: _selectedCategory,
                    onProgress: (progress) => setDialogState(() => _uploadProgress = progress),
                    onComplete: (success) {
                      if (context.mounted) {
                        Navigator.pop(context);
                        _fetchAdminData();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? "Uploaded Successfully!" : "Upload Failed"), backgroundColor: success ? AGTVTheme.green : Colors.red));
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

  void _showExternalLiveLinkDialog() {
    _videoTitleController.clear();
    final TextEditingController urlController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            title: const Text("Link External Live Stream"),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _videoTitleController,
                    decoration: const InputDecoration(labelText: "Stream Title", border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 16),
                  const Text("Category", style: TextStyle(fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedCategory,
                    items: _categories.map((String value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                    onChanged: (val) => setDialogState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: urlController,
                    decoration: const InputDecoration(
                        labelText: "HLS Stream URL (.m3u8)",
                        hintText: "https://.../stream.m3u8",
                        border: OutlineInputBorder()),
                  ),
                  if (isSaving) ...[
                    const SizedBox(height: 20),
                    const Center(child: CircularProgressIndicator(color: AGTVTheme.green)),
                  ]
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: isSaving ? null : () => Navigator.pop(context), child: const Text("Cancel")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AGTVTheme.green),
                onPressed: isSaving ? null : () async {
                  final title = _videoTitleController.text.trim();
                  final url = urlController.text.trim();
                  if (title.isEmpty || url.isEmpty) return;
                  
                  setDialogState(() => isSaving = true);
                  final success = await _apiService.addExternalLiveStream(
                    title: title,
                    category: _selectedCategory,
                    hlsUrl: url,
                  );
                  
                  if (context.mounted) {
                    Navigator.pop(context);
                    _fetchAdminData();
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(success ? "Stream Linked Successfully!" : "Failed to Link Stream"),
                      backgroundColor: success ? AGTVTheme.green : Colors.red,
                    ));
                  }
                },
                child: const Text("Save Stream", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        });
      },
    );
  }

  void _promptRename(int id, String currentTitle) {
    final TextEditingController renameController = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Rename Video"),
        content: TextField(controller: renameController, decoration: const InputDecoration(labelText: "New Title")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              if (renameController.text.trim().isNotEmpty) {
                final success = await _apiService.renameVideo(id, renameController.text.trim());
                if (success) _fetchAdminData();
              }
            },
            child: const Text("Rename"),
          ),
        ],
      )
    );
  }

  void _promptDelete(int id, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Deletion"),
        content: Text("Are you sure you want to permanently delete '$title'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              final success = await _apiService.deleteVideo(id);
              if (success) _fetchAdminData();
            },
            child: const Text("Delete"),
          ),
        ],
      )
    );
  }

  void _promptSetLive(int id, String title) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Go Live"),
        content: Text("Are you sure you want to broadcast '$title' as the global Live Stream natively?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AGTVTheme.green),
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoadingContent = true);
              final success = await _apiService.setLiveStream(id);
              if (success) {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Stream is now natively LIVE globally!"), backgroundColor: AGTVTheme.green));
                 _fetchAdminData();
              } else {
                 setState(() => _isLoadingContent = false);
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to transition stream globally."), backgroundColor: Colors.red));
              }
            },
            child: const Text("Go Live"),
          ),
        ],
      )
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 16),
        child: Column(
          children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), radius: 32, child: Icon(icon, color: color, size: 32)),
            const SizedBox(height: 16),
            Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildLineChart() {
    List<dynamic> data = _adminStats?['viewers_over_time'] ?? [0,0,0,0,0,0,0];
    List<FlSpot> spots = [];
    for (int i=0; i<data.length; i++) spots.add(FlSpot(i.toDouble(), (data[i] as num).toDouble()));
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Viewers Over Time", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 22, getTitlesWidget: (val, _) => Padding(padding: const EdgeInsets.only(top: 8.0), child: Text("Day ${val.toInt()}", style: const TextStyle(fontSize: 10, color: Colors.grey))))),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.green,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      belowBarData: BarAreaData(show: true, color: Colors.green.withOpacity(0.1)),
                    ),
                  ]
                )
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarChart() {
    List<dynamic> data = _adminStats?['users_growth'] ?? [0,0,0,0];
    List<BarChartGroupData> groups = [];
    for (int i=0; i<data.length; i++) {
      groups.add(BarChartGroupData(x: i, barRods: [BarChartRodData(toY: (data[i] as num).toDouble(), color: Colors.blue, width: 22, borderRadius: BorderRadius.circular(4))]));
    }
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Users Growth", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, _) => Padding(padding: const EdgeInsets.only(top: 8.0), child: Text("Wk ${val.toInt()+1}", style: const TextStyle(fontSize: 10, color: Colors.grey))))),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: groups,
                )
              )
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftColumn() {
    final liveNowStr = _adminStats?['live_now']?.toString() ?? "0";
    final totalUsersStr = _adminStats?['total_users']?.toString() ?? "0";
    final liveLikesStr = _adminStats?['live_likes']?.toString() ?? "0";
    final liveSharesStr = _adminStats?['live_shares']?.toString() ?? "0";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Performance", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildStatCard("Live Now", liveNowStr, Icons.tv, Colors.red)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard("Total Users", totalUsersStr, Icons.people, Colors.blue)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildStatCard("Live Likes", liveLikesStr, Icons.favorite, Colors.pink)),
            const SizedBox(width: 16),
            Expanded(child: _buildStatCard("Live Shares", liveSharesStr, Icons.share, Colors.orange)),
          ],
        ),
        const SizedBox(height: 24),
        const Text("Quick Actions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AGTVTheme.green.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.upload, color: AGTVTheme.green, size: 28),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Upload New Content", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("Add MP4 or HLS streams to the library", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ]
                  )
                ),
                ElevatedButton.icon(
                  onPressed: _showAddVideoDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AGTVTheme.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                  ),
                  icon: const Icon(Icons.upload, size: 18),
                  label: const Text("Upload"),
                )
              ]
            )
          )
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AGTVTheme.yellow.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.link, color: AGTVTheme.yellow, size: 28),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Link Live Stream", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("Add a direct HLS (.m3u8) feed", style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ]
                  )
                ),
                ElevatedButton.icon(
                  onPressed: _showExternalLiveLinkDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AGTVTheme.yellow,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                  ),
                  icon: const Icon(Icons.link, size: 18),
                  label: const Text("Link"),
                )
              ]
            )
          )
        ),
        const SizedBox(height: 24),
        const Text("Manage Uploaded Videos", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _isLoadingContent 
            ? const Center(child: CircularProgressIndicator(color: AGTVTheme.green))
            : _uploadedVideos.isEmpty 
                ? const Text("No videos found.", style: TextStyle(color: Colors.grey))
                : Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _uploadedVideos.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final video = _uploadedVideos[index];
                        final id = video['id'];
                        final title = video['title'];
                        final category = video['category'];
                        final isLive = video['is_live'] ?? false;
                        
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: 60, height: 40,
                              color: Colors.grey[800],
                              child: const Icon(Icons.play_circle, color: Colors.white, size: 20),
                            )
                          ),
                          title: Row(
                            children: [
                              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (isLive) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(4)),
                                  child: const Text("LIVE", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                )
                              ]
                            ],
                          ),
                           subtitle: Text(
                            "$category • ID: $id • ❤️ ${video['likes_count'] ?? 0} • 🔗 ${video['shares_count'] ?? 0}",
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              InkWell(
                                onTap: () => _promptSetLive(id, title), 
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: isLive ? Colors.red.withOpacity(0.1) : Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                                  child: Row(children: [Icon(Icons.cell_tower, color: isLive ? Colors.red : Colors.grey, size: 14), const SizedBox(width: 4), Text(isLive ? "Broadcasting" : "Go Live", style: TextStyle(color: isLive ? Colors.red : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold))]),
                                )
                              ),
                              const SizedBox(width: 12),
                              InkWell(onTap: () => _promptRename(id, title), child: const Icon(Icons.edit, color: Colors.blue, size: 20)),
                              const SizedBox(width: 16),
                              InkWell(onTap: () => _promptDelete(id, title), child: const Icon(Icons.delete, color: Colors.red, size: 20)),
                            ],
                          ),
                        );
                      },
                    )
                  )
      ],
    );
  }

  Widget _buildRightColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLineChart(),
        const SizedBox(height: 16),
        _buildBarChart(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6F8), // Match specific light gray dashboard backdrop
      appBar: AppBar(
        title: const Text("AGtv Admin Control"),
        backgroundColor: AGTVTheme.green,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: "Back",
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            } else {
              Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: "Go to App Pages",
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: "Log Out",
            onPressed: () async {
              bool? confirm = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Logout"),
                  content: const Text("Are you sure you want to log out from the Admin Dashboard?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true), 
                      child: const Text("Logout", style: TextStyle(color: Colors.red))
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                UserState.isAdmin = false;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setBool('isAdmin', false);
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                }
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: UserState.isAdmin && UserState.token.isNotEmpty
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  bool isDesktop = constraints.maxWidth > 900;
                  if (isDesktop) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildLeftColumn()),
                        const SizedBox(width: 24),
                        Expanded(flex: 1, child: _buildRightColumn()),
                      ],
                    );
                  }
                  return Column(
                    children: [
                      _buildLeftColumn(),
                      const SizedBox(height: 24),
                      _buildRightColumn(),
                    ],
                  );
                },
              ),
            )
          : _buildUnauthorizedView(context),
      floatingActionButton: UserState.isAdmin && UserState.token.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: _showAddVideoDialog,
              label: const Text("Upload Video"),
              icon: const Icon(Icons.add),
              backgroundColor: AGTVTheme.yellow,
              foregroundColor: Colors.black,
            )
          : null,
    );
  }

  Widget _buildUnauthorizedView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 72, color: Colors.redAccent),
            const SizedBox(height: 24),
            const Text(
              "Admin access required",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const Text(
              "You must sign in as an admin to view this dashboard.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AGTVTheme.green,
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              ),
              onPressed: () => Navigator.pushNamed(context, '/admin-login'),
              child: const Text("Admin Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
