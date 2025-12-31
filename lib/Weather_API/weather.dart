import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class WeatherScreen extends StatefulWidget {
  @override
  _WeatherScreenState createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  String temperature = "Loading...";
  String condition = "Loading...";
  String windSpeed = "Loading...";

  @override
  void initState() {
    super.initState();
    fetchWeatherData();
  }

  // Fetch weather data from API (using Kathmandu coordinates)
  Future<void> fetchWeatherData() async {
    final response = await http.get(
      Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=27.7172&longitude=85.3240&current_weather=true'),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        temperature = data['current_weather']['temperature'].toString() + "°C";
        condition = _getWeatherCondition(data['current_weather']['weathercode']);
        windSpeed = data['current_weather']['windspeed'].toString() + " km/h";
      });
    } else {
      throw Exception('Failed to load weather data');
    }
  }

  // Map weather code to a readable condition
  String _getWeatherCondition(int weatherCode) {
    switch (weatherCode) {
      case 0:
        return 'Clear';
      case 1:
      case 2:
      case 3:
        return 'Partly Cloudy';
      case 45:
      case 48:
        return 'Foggy';
      case 51:
      case 53:
      case 55:
        return 'Drizzle';
      case 56:
      case 57:
        return 'Freezing Drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing Rain';
      case 71:
      case 73:
      case 75:
        return 'Snow';
      case 77:
        return 'Hail';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3C72), Color(0xFF2A5298), Color(0xFF7E8BA3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 20),
                Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.white70, size: 24),
                    SizedBox(width: 8),
                    Text(
                      'Kathmandu, Nepal',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.white70,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 40),
                Center(
                  child: Column(
                    children: [
                      Icon(
                        _getWeatherIcon(condition),
                        size: 120,
                        color: Colors.white,
                      ),
                      SizedBox(height: 20),
                      Text(
                        temperature,
                        style: TextStyle(
                          fontSize: 72,
                          fontWeight: FontWeight.w300,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        condition,
                        style: TextStyle(
                          fontSize: 28,
                          color: Colors.white70,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeatherDetail(Icons.air, 'Wind Speed', windSpeed),
                      Container(
                        height: 50,
                        width: 1,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildWeatherDetail(Icons.thermostat, 'Feels Like', temperature),
                    ],
                  ),
                ),
                SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherDetail(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 28),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.white60,
            letterSpacing: 0.5,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  IconData _getWeatherIcon(String condition) {
    if (condition.contains('Clear')) return Icons.wb_sunny;
    if (condition.contains('Cloudy')) return Icons.wb_cloudy;
    if (condition.contains('Rain')) return Icons.water_drop;
    if (condition.contains('Snow')) return Icons.ac_unit;
    if (condition.contains('Foggy')) return Icons.cloud;
    if (condition.contains('Drizzle')) return Icons.grain;
    return Icons.wb_sunny;
  }
}