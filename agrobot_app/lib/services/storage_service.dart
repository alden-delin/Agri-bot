import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/message.dart';
import '../utils/constants.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    
    // Generate device ID if not exists
    if (getDeviceId() == null) {
      final uuid = const Uuid().v4();
      await _prefs!.setString(AppConstants.keyDeviceId, uuid);
    }
  }

  // Device ID
  String? getDeviceId() {
    return _prefs?.getString(AppConstants.keyDeviceId);
  }

  // Language
  Future<void> setLanguage(String languageCode) async {
    await _prefs?.setString(AppConstants.keyLanguage, languageCode);
  }

  String? getLanguage() {
    return _prefs?.getString(AppConstants.keyLanguage);
  }

  // First Launch
  Future<void> setFirstLaunchComplete() async {
    await _prefs?.setBool(AppConstants.keyFirstLaunch, false);
  }

  bool isFirstLaunch() {
    return _prefs?.getBool(AppConstants.keyFirstLaunch) ?? true;
  }

  // Location
  Future<void> saveLocation(double latitude, double longitude) async {
    await _prefs?.setDouble(AppConstants.keyLatitude, latitude);
    await _prefs?.setDouble(AppConstants.keyLongitude, longitude);
  }

  double? getLatitude() {
    return _prefs?.getDouble(AppConstants.keyLatitude);
  }

  double? getLongitude() {
    return _prefs?.getDouble(AppConstants.keyLongitude);
  }

  // Chat History
  Future<void> saveChatHistory(List<Message> messages) async {
    // Keep only last N messages
    final messagesToSave = messages.length > AppConstants.maxChatHistory
        ? messages.sublist(messages.length - AppConstants.maxChatHistory)
        : messages;

    final jsonList = messagesToSave.map((m) => m.toJson()).toList();
    await _prefs?.setString(AppConstants.keyChatHistory, jsonEncode(jsonList));
  }

  List<Message> getChatHistory() {
    final jsonString = _prefs?.getString(AppConstants.keyChatHistory);
    if (jsonString == null) return [];

    try {
      final jsonList = jsonDecode(jsonString) as List;
      return jsonList.map((json) => Message.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  // Clear all data
  Future<void> clearAll() async {
    await _prefs?.clear();
  }
}
