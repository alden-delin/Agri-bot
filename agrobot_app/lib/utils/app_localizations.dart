import 'constants.dart';

class AppLocalizations {
  final SupportedLanguage language;

  AppLocalizations(this.language);

  // Language Selection Screen
  String get selectLanguage {
    switch (language) {
      case SupportedLanguage.english:
        return 'Select Your Language';
      case SupportedLanguage.hindi:
        return 'अपनी भाषा चुनें';
      case SupportedLanguage.malayalam:
        return 'നിങ്ങളുടെ ഭാഷ തിരഞ്ഞെടുക്കുക';
      case SupportedLanguage.tamil:
        return 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்';
      case SupportedLanguage.kannada:
        return 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ';
      case SupportedLanguage.telugu:
        return 'మీ భాషను ఎంచుకోండి';
    }
  }

  // Chat Screen
  String get chatTitle {
    switch (language) {
      case SupportedLanguage.english:
        return 'AgroBot';
      case SupportedLanguage.hindi:
        return 'एग्रोबॉट';
      case SupportedLanguage.malayalam:
        return 'അഗ്രോബോട്ട്';
      case SupportedLanguage.tamil:
        return 'அக்ரோபாட்';
      case SupportedLanguage.kannada:
        return 'ಅಗ್ರೋಬಾಟ್';
      case SupportedLanguage.telugu:
        return 'అగ్రోబాట్';
    }
  }

  String get holdToSpeak {
    switch (language) {
      case SupportedLanguage.english:
        return 'Hold to speak';
      case SupportedLanguage.hindi:
        return 'बोलने के लिए दबाएं';
      case SupportedLanguage.malayalam:
        return 'പറയാൻ പിടിക്കുക';
      case SupportedLanguage.tamil:
        return 'பேச பிடிக்கவும்';
      case SupportedLanguage.kannada:
        return 'ಮಾತನಾಡಲು ಹಿಡಿದುಕೊಳ್ಳಿ';
      case SupportedLanguage.telugu:
        return 'మాట్లాడటానికి పట్టుకోండి';
    }
  }

  String get recording {
    switch (language) {
      case SupportedLanguage.english:
        return 'Recording...';
      case SupportedLanguage.hindi:
        return 'रिकॉर्डिंग...';
      case SupportedLanguage.malayalam:
        return 'റെക്കോർഡിംഗ്...';
      case SupportedLanguage.tamil:
        return 'பதிவு செய்கிறது...';
      case SupportedLanguage.kannada:
        return 'ರೆಕಾರ್ಡಿಂಗ್...';
      case SupportedLanguage.telugu:
        return 'రికార్డింగ్...';
    }
  }

  String get processing {
    switch (language) {
      case SupportedLanguage.english:
        return 'Processing...';
      case SupportedLanguage.hindi:
        return 'प्रसंस्करण...';
      case SupportedLanguage.malayalam:
        return 'പ്രോസസ്സിംഗ്...';
      case SupportedLanguage.tamil:
        return 'செயலாக்கம்...';
      case SupportedLanguage.kannada:
        return 'ಪ್ರಕ್ರಿಯೆಗೊಳಿಸಲಾಗುತ್ತಿದೆ...';
      case SupportedLanguage.telugu:
        return 'ప్రాసెసింగ్...';
    }
  }

  // Weather Screen
  String get weatherTitle {
    switch (language) {
      case SupportedLanguage.english:
        return 'Weather';
      case SupportedLanguage.hindi:
        return 'मौसम';
      case SupportedLanguage.malayalam:
        return 'കാലാവസ്ഥ';
      case SupportedLanguage.tamil:
        return 'வானிலை';
      case SupportedLanguage.kannada:
        return 'ಹವಾಮಾನ';
      case SupportedLanguage.telugu:
        return 'వాతావరణం';
    }
  }

  String get currentWeather {
    switch (language) {
      case SupportedLanguage.english:
        return 'Current Weather';
      case SupportedLanguage.hindi:
        return 'वर्तमान मौसम';
      case SupportedLanguage.malayalam:
        return 'നിലവിലെ കാലാവസ്ഥ';
      case SupportedLanguage.tamil:
        return 'தற்போதைய வானிலை';
      case SupportedLanguage.kannada:
        return 'ಪ್ರಸ್ತುತ ಹವಾಮಾನ';
      case SupportedLanguage.telugu:
        return 'ప్రస్తుత వాతావరణం';
    }
  }

  String get forecast {
    switch (language) {
      case SupportedLanguage.english:
        return '3-Day Forecast';
      case SupportedLanguage.hindi:
        return '3 दिन का पूर्वानुमान';
      case SupportedLanguage.malayalam:
        return '3 ദിവസത്തെ പ്രവചനം';
      case SupportedLanguage.tamil:
        return '3 நாள் முன்னறிவிப்பு';
      case SupportedLanguage.kannada:
        return '3 ದಿನಗಳ ಮುನ್ಸೂಚನೆ';
      case SupportedLanguage.telugu:
        return '3 రోజుల అంచనా';
    }
  }

  // Profile Screen
  String get profileTitle {
    switch (language) {
      case SupportedLanguage.english:
        return 'Profile';
      case SupportedLanguage.hindi:
        return 'प्रोफ़ाइल';
      case SupportedLanguage.malayalam:
        return 'പ്രൊഫൈൽ';
      case SupportedLanguage.tamil:
        return 'சுயவிவரம்';
      case SupportedLanguage.kannada:
        return 'ಪ್ರೊಫೈಲ್';
      case SupportedLanguage.telugu:
        return 'ప్రొఫైల్';
    }
  }

  String get languageLabel {
    switch (language) {
      case SupportedLanguage.english:
        return 'Language';
      case SupportedLanguage.hindi:
        return 'भाषा';
      case SupportedLanguage.malayalam:
        return 'ഭാഷ';
      case SupportedLanguage.tamil:
        return 'மொழி';
      case SupportedLanguage.kannada:
        return 'ಭಾಷೆ';
      case SupportedLanguage.telugu:
        return 'భాష';
    }
  }

  String get location {
    switch (language) {
      case SupportedLanguage.english:
        return 'Location';
      case SupportedLanguage.hindi:
        return 'स्थान';
      case SupportedLanguage.malayalam:
        return 'സ്ഥലം';
      case SupportedLanguage.tamil:
        return 'இடம்';
      case SupportedLanguage.kannada:
        return 'ಸ್ಥಳ';
      case SupportedLanguage.telugu:
        return 'స్థానం';
    }
  }

  // Common
  String get error {
    switch (language) {
      case SupportedLanguage.english:
        return 'Error';
      case SupportedLanguage.hindi:
        return 'त्रुटि';
      case SupportedLanguage.malayalam:
        return 'പിശക്';
      case SupportedLanguage.tamil:
        return 'பிழை';
      case SupportedLanguage.kannada:
        return 'ದೋಷ';
      case SupportedLanguage.telugu:
        return 'లోపం';
    }
  }

  String get retry {
    switch (language) {
      case SupportedLanguage.english:
        return 'Retry';
      case SupportedLanguage.hindi:
        return 'पुनः प्रयास करें';
      case SupportedLanguage.malayalam:
        return 'വീണ്ടും ശ്രമിക്കുക';
      case SupportedLanguage.tamil:
        return 'மீண்டும் முயற்சிக்கவும்';
      case SupportedLanguage.kannada:
        return 'ಮರುಪ್ರಯತ್ನಿಸಿ';
      case SupportedLanguage.telugu:
        return 'మళ్లీ ప్రయత్నించండి';
    }
  }

  String get noInternet {
    switch (language) {
      case SupportedLanguage.english:
        return 'No internet connection';
      case SupportedLanguage.hindi:
        return 'इंटरनेट कनेक्शन नहीं';
      case SupportedLanguage.malayalam:
        return 'ഇന്റർനെറ്റ് കണക്ഷൻ ഇല്ല';
      case SupportedLanguage.tamil:
        return 'இணைய இணைப்பு இல்லை';
      case SupportedLanguage.kannada:
        return 'ಇಂಟರ್ನೆಟ್ ಸಂಪರ್ಕವಿಲ್ಲ';
      case SupportedLanguage.telugu:
        return 'ఇంటర్నెట్ కనెక్షన్ లేదు';
    }
  }
}
