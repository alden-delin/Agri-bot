class AppConstants {
  // API Configuration
  static const String baseUrl = 'http://192.168.0.117:8000'; // Change this to your backend URL
  
  // API Endpoints
  static const String voiceChatEndpoint = '/voice/chat';
  static const String textChatEndpoint = '/text/chat';
  
  // Storage Keys
  static const String keyLanguage = 'selected_language';
  static const String keyDeviceId = 'device_id';
  static const String keyFirstLaunch = 'is_first_launch';
  static const String keyChatHistory = 'chat_history';
  static const String keyLatitude = 'last_latitude';
  static const String keyLongitude = 'last_longitude';
  
  // Chat Configuration
  static const int maxChatHistory = 30; // Keep last 30 messages for demo
}

// Supported Languages
enum SupportedLanguage {
  english('English', 'English', 'en'),
  hindi('Hindi', 'हिन्दी', 'hi'),
  malayalam('Malayalam', 'മലയാളം', 'ml'),
  tamil('Tamil', 'தமிழ்', 'ta'),
  kannada('Kannada', 'ಕನ್ನಡ', 'kn'),
  telugu('Telugu', 'తెలుగు', 'te');

  final String englishName;
  final String nativeName;
  final String code;

  const SupportedLanguage(this.englishName, this.nativeName, this.code);
}
