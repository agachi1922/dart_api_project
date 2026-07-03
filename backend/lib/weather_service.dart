import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherService {
  Future<Map<String, dynamic>> getWeather() async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=-7.2575'
      '&longitude=112.7521'
      '&current_weather=true'
      '&timezone=Asia%2FJakarta',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Gagal mengambil data cuaca dari API luar');
    }

    final data = jsonDecode(response.body);
    final currentWeather = data['current_weather'];

    return {
      'city': 'Surabaya',
      'country': 'Indonesia',
      'temperature': currentWeather['temperature'],
      'windspeed': currentWeather['windspeed'],
      'winddirection': currentWeather['winddirection'],
      'weathercode': currentWeather['weathercode'],
      'time': currentWeather['time'],
      'source': 'Open-Meteo API',
    };
  }
}