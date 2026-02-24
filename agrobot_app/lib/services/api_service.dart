import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'dart:async';
import '../utils/constants.dart';
import '../models/weather_data.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // Test backend connection
  Future<bool> testConnection() async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}/docs');
      final response = await http.get(uri).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          throw Exception('Connection timeout');
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Backend connection test failed: $e');
      return false;
    }
  }

  // Send voice chat request
  Future<VoiceChatResponse?> sendVoiceChat({
    required String audioFilePath,
    required String language,
    required String deviceId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.voiceChatEndpoint}');
      
      var request = http.MultipartRequest('POST', uri);
      
      // Add audio file
      request.files.add(
        await http.MultipartFile.fromPath('audio', audioFilePath),
      );
      
      // Add form fields
      request.fields['language'] = language;
      request.fields['device_id'] = deviceId;
      request.fields['latitude'] = latitude.toString();
      request.fields['longitude'] = longitude.toString();

      // Send request with timeout
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout - backend not responding');
        },
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        // Get transcript and reply from headers
        final userTranscript = response.headers['x-user-transcript'] ?? '';
        final botReply = response.headers['x-bot-reply'] ?? '';
        
        // Audio response is in the body
        return VoiceChatResponse(
          userTranscript: userTranscript,
          botReply: botReply,
          audioBytes: response.bodyBytes,
        );
      } else {
        print('Error: ${response.statusCode} - ${response.body}');
        throw Exception('Backend error: ${response.statusCode}');
      }
    } on SocketException {
      print('No internet connection');
      throw Exception('No internet connection. Please check your network.');
    } on HttpException {
      print('HTTP error occurred');
      throw Exception('Could not connect to server. Is the backend running?');
    } catch (e) {
      print('Error sending voice chat: $e');
      rethrow;
    }
  }

  // Send text chat request
  Future<String?> sendTextChat({
    required String message,
    required String language,
    required String deviceId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      print('📤 Sending text: \"$message\" to ${AppConstants.baseUrl}${AppConstants.textChatEndpoint}');
      
      final uri = Uri.parse('${AppConstants.baseUrl}${AppConstants.textChatEndpoint}');
      
      final response = await http.post(
        uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'message': message,
          'language': language,
          'device_id': deviceId,
          'latitude': latitude,
          'longitude': longitude,
        }),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          print('❌ Request timeout after 30 seconds');
          throw Exception('Request timeout');
        },
      );

      print('📥 Response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('✅ Got reply: ${data['reply']?.toString().substring(0, 50) ?? 'No reply'}...');
        return data['reply'];
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
        throw Exception('Backend error: ${response.statusCode}');
      }
    } on SocketException catch (e) {
      print('❌ No internet: $e');
      throw Exception('No internet connection');
    } on HttpException catch (e) {
      print('❌ Cannot connect: $e');
      throw Exception('Could not connect to server');
    } on TimeoutException catch (e) {
      print('❌ Timeout: $e');
      throw Exception('Request timed out');
    } catch (e) {
      print('❌ Error sending text chat: $e');
      rethrow;
    }
  }

  // Get weather data by asking the bot
  Future<WeatherInfo?> getWeather({
    required String language,
    required String deviceId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      print('🌤️ Requesting weather for location: ($latitude, $longitude)');
      
      // Ask the bot about weather
      final reply = await sendTextChat(
        message: 'What is the current weather and 3-day forecast for my location?',
        language: language,
        deviceId: deviceId,
        latitude: latitude,
        longitude: longitude,
      );

      if (reply != null) {
        print('✅ Weather data received: ${reply.substring(0, reply.length > 100 ? 100 : reply.length)}...');
        return WeatherInfo(
          currentWeather: reply,
          forecast: [],
        );
      }
      
      print('⚠️ No weather data received from backend');
      return null;
    } on SocketException catch (e) {
      print('❌ Weather fetch failed: No internet connection - $e');
      throw Exception('No internet connection. Please check your network.');
    } on HttpException catch (e) {
      print('❌ Weather fetch failed: Cannot reach server - $e');
      throw Exception('Cannot connect to weather service. Is the backend running?');
    } catch (e) {
      print('❌ Error getting weather: $e');
      rethrow;
    }
  }
}

// Response models
class VoiceChatResponse {
  final String userTranscript;
  final String botReply;
  final List<int> audioBytes;

  VoiceChatResponse({
    required this.userTranscript,
    required this.botReply,
    required this.audioBytes,
  });
}

class WeatherInfo {
  final String currentWeather;
  final List<WeatherForecast> forecast;

  WeatherInfo({
    required this.currentWeather,
    required this.forecast,
  });
}
