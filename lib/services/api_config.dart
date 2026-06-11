class ApiConfig {
  // Use http://10.0.2.2:8000 for Android emulator
  // Use http://192.168.1.90:8000 for local network / physical device
  // Replace with actual domain / IP when hosting immediately
  static const String baseUrl = "https://agtvbackend.onrender.com";
  
  static String get loginUrl => "$baseUrl/api/login/";
  static String get registerUrl => "$baseUrl/api/register/";
  static const String uploadUrl = "$baseUrl/api/upload/";
  static const String liveNowUrl = "$baseUrl/api/live-now/";
  static const String videosUrl = "$baseUrl/api/videos/";
  static const String adminStatsUrl = "$baseUrl/api/admin/stats/";
}
