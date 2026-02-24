import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'services/storage_service.dart';
import 'providers/language_provider.dart';
import 'screens/language_selection_screen.dart';
import 'screens/new_chat_screen.dart';
import 'screens/weather_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';
import 'utils/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize storage service
  await StorageService().init();
  
  runApp(const AgroBotApp());
}

class AgroBotApp extends StatelessWidget {
  const AgroBotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: MaterialApp(
        title: 'AgroBot',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Wait a moment for splash
    await Future.delayed(const Duration(milliseconds: 1500));

    // Check if first launch
    final isFirstLaunch = StorageService().isFirstLaunch();

    if (mounted) {
      if (isFirstLaunch) {
        // Show language selection
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const LanguageSelectionScreen(),
          ),
        );
      } else {
        // Go to main home screen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainHomeScreen(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // App Icon/Logo
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.agriculture,
                  size: 90,
                  color: AppTheme.primaryGreen,
                ),
              ).animate().scale(
                duration: 600.ms,
                curve: Curves.easeOut,
              ),
              const SizedBox(height: 32),
              Text(
                'AgroBot',
                style: AppTheme.headingLarge.copyWith(
                  fontSize: 56,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(delay: 200.ms, duration: 600.ms),
              const SizedBox(height: 12),
              Text(
                'Agriculture Assistant',
                style: AppTheme.bodyLarge.copyWith(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 20,
                ),
              ).animate().fadeIn(delay: 400.ms, duration: 600.ms),
              const SizedBox(height: 60),
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ).animate().fadeIn(delay: 600.ms),
            ],
          ),
        ),
      ),
    );
  }
}

// Main home screen with top navigation
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _currentView = 0; // 0: Chat, 1: Weather, 2: Profile

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        final localizations = AppLocalizations(languageProvider.currentLanguage);
        
        return Scaffold(
          appBar: _currentView == 0 ? AppBar(
            title: Text(
              localizations.chatTitle,
              style: AppTheme.headingMedium.copyWith(color: Colors.white),
            ),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
              ),
            ),
            actions: [
              // Weather icon
              IconButton(
                icon: const Icon(Icons.wb_sunny, color: Colors.white),
                tooltip: localizations.weatherTitle,
                onPressed: () {
                  setState(() {
                    _currentView = 1;
                  });
                },
              ),
              // Profile icon
              IconButton(
                icon: const Icon(Icons.person, color: Colors.white),
                tooltip: localizations.profileTitle,
                onPressed: () {
                  setState(() {
                    _currentView = 2;
                  });
                },
              ),
            ],
          ) : null,
          body: IndexedStack(
            index: _currentView,
            children: [
              const NewChatScreen(),
              Consumer<LanguageProvider>(
                builder: (context, provider, child) => const WeatherScreen(),
              ),
              Consumer<LanguageProvider>(
                builder: (context, provider, child) => const ProfileScreen(),
              ),
            ],
          ),
          // Show back button in weather and profile screens
          floatingActionButton: _currentView != 0
              ? FloatingActionButton(
                  onPressed: () {
                    setState(() {
                      _currentView = 0;
                    });
                  },
                  backgroundColor: AppTheme.primaryGreen,
                  child: const Icon(Icons.chat, color: Colors.white),
                )
              : null,
        );
      },
    );
  }
}
