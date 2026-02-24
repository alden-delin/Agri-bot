import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  SupportedLanguage _currentLanguage = SupportedLanguage.english;

  final List<Widget> _screens = [
    const ChatScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final languageCode = StorageService().getLanguage() ?? 'en';
    setState(() {
      _currentLanguage = SupportedLanguage.values.firstWhere(
        (lang) => lang.code == languageCode,
        orElse: () => SupportedLanguage.english,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(_currentLanguage);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 14,
        unselectedFontSize: 12,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.chat_bubble_outline, size: 28),
            activeIcon: const Icon(Icons.chat_bubble, size: 28),
            label: localizations.chatTitle,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline, size: 28),
            activeIcon: const Icon(Icons.person, size: 28),
            label: localizations.profileTitle,
          ),
        ],
      ),
    );
  }
}
