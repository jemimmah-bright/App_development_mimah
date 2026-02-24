import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class WeatherService {
  // Get a free key at https://openweathermap.org/
  final String apiKey = "YOUR_OPENWEATHER_API_KEY"; 

  Future<Map<String, dynamic>> fetchAgriWeather() async {
    // 1. Get Location
    Position position = await _determinePosition();

    // 2. Fetch Data
    final url = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric'
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return {
        'temp': data['main']['temp'],
        'condition': data['weather'][0]['main'],
        'advice': _generateAdvice(data['weather'][0]['main'], data['main']['temp']),
      };
    } else {
      throw Exception('Failed to load weather');
    }
  }

  String _generateAdvice(String condition, double temp) {
    if (condition.contains('Rain')) return "Rain expected. Check drainage and delay spraying.";
    if (temp > 30) return "High heat. Increase irrigation for young crops.";
    if (condition.contains('Cloud')) return "Cloudy. Good for transplanting seedlings.";
    return "Clear sky. Ideal for sun-drying coffee or grains.";
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Location services disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return Future.error('Denied.');
    }
    return await Geolocator.getCurrentPosition();
  }
}