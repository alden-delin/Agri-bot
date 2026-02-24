class WeatherData {
  final double temperature;
  final double humidity;
  final double windSpeed;
  final String description;
  final DateTime timestamp;

  WeatherData({
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.description,
    required this.timestamp,
  });

  // Create from JSON response
  factory WeatherData.fromJson(Map<String, dynamic> json) {
    return WeatherData(
      temperature: json['temperature']?.toDouble() ?? 0.0,
      humidity: json['humidity']?.toDouble() ?? 0.0,
      windSpeed: json['windSpeed']?.toDouble() ?? 0.0,
      description: json['description'] ?? '',
      timestamp: DateTime.now(),
    );
  }
}

class WeatherForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final String description;

  WeatherForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.description,
  });

  factory WeatherForecast.fromJson(Map<String, dynamic> json) {
    return WeatherForecast(
      date: DateTime.parse(json['date']),
      maxTemp: json['maxTemp']?.toDouble() ?? 0.0,
      minTemp: json['minTemp']?.toDouble() ?? 0.0,
      description: json['description'] ?? '',
    );
  }
}
