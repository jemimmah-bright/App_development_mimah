class ApiConfig {
  // Use http://10.0.2.2:8000 for Android emulator
  // Use http://127.0.0.1:8000 for iOS simulator / web
  // Replace with actual domain / IP when hosting immediately
  static const String baseUrl = "http://127.0.0.1:8000";
  
  static String get loginUrl => "$baseUrl/api/login/";
  static String get registerUrl => "$baseUrl/api/register/";
  static const String uploadUrl = "$baseUrl/api/upload/";
  static const String liveNowUrl = "$baseUrl/api/live-now/";
  static const String videosUrl = "$baseUrl/api/videos/";
  static const String adminStatsUrl = "$baseUrl/api/admin/stats/";
}
