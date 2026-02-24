import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/audio_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/voice_button.dart';
import 'weather_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _audioService = AudioService();
  final _apiService = ApiService();
  final _locationService = LocationService();
  final _storageService = StorageService();

  List<Message> _messages = [];
  bool _isRecording = false;
  bool _isProcessing = false;
  SupportedLanguage _currentLanguage = SupportedLanguage.english;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Load language
    final languageCode = _storageService.getLanguage() ?? 'en';
    _currentLanguage = SupportedLanguage.values.firstWhere(
      (lang) => lang.code == languageCode,
      orElse: () => SupportedLanguage.english,
    );

    // Load chat history
    _messages = _storageService.getChatHistory();

    setState(() {});

    // Request location permission
    await _locationService.requestPermission();
  }

  Future<void> _startRecording() async {
    final success = await _audioService.startRecording();
    if (success) {
      setState(() {
        _isRecording = true;
      });
    }
  }

  Future<void> _stopRecording() async {
    setState(() {
      _isRecording = false;
      _isProcessing = true;
    });

    final audioPath = await _audioService.stopRecording();
    
    if (audioPath != null) {
      await _sendVoiceMessage(audioPath);
    }

    setState(() {
      _isProcessing = false;
    });
  }

  Future<void> _sendVoiceMessage(String audioPath) async {
    try {
      // Get location
      final position = await _locationService.getCurrentPosition() ??
          await _locationService.getLastKnownPosition();

      if (position == null) {
        _showError('Location permission required');
        return;
      }

      // Get device ID
      final deviceId = _storageService.getDeviceId();
      if (deviceId == null) {
        _showError('Device ID not found');
        return;
      }

      // Send to API
      final response = await _apiService.sendVoiceChat(
        audioFilePath: audioPath,
        language: _currentLanguage.englishName,
        deviceId: deviceId,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (response != null) {
        // Save user message
        final userMessage = Message(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: response.userTranscript,
          isUser: true,
          timestamp: DateTime.now(),
        );

        // Save bot response audio to permanent location
        final directory = await getApplicationDocumentsDirectory();
        final botAudioPath = '${directory.path}/bot_${DateTime.now().millisecondsSinceEpoch}.wav';
        final botAudioFile = File(botAudioPath);
        await botAudioFile.writeAsBytes(response.audioBytes);

        // Create bot message
        final botMessage = Message(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          text: response.botReply,
          isUser: false,
          timestamp: DateTime.now(),
          audioPath: botAudioPath,
        );

        // Update messages
        setState(() {
          _messages.add(userMessage);
          _messages.add(botMessage);
        });

        // Save to storage
        await _storageService.saveChatHistory(_messages);

        // Scroll to bottom
        _scrollToBottom();

        // Auto-play bot response
        await _audioService.playAudio(botAudioPath);
      } else {
        _showError('Failed to get response');
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(_currentLanguage);

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.chatTitle),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Weather Icon
          IconButton(
            icon: const Icon(Icons.wb_sunny),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WeatherScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat Messages
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Text(
                      localizations.holdToSpeak,
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      return ChatBubble(message: _messages[index]);
                    },
                  ),
          ),
          // Processing Indicator
          if (_isProcessing)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(width: 16),
                  Text(localizations.processing),
                ],
              ),
            ),
          // Voice Button
          if (!_isProcessing)
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: VoiceButton(
                isRecording: _isRecording,
                onLongPressStart: _startRecording,
                onLongPressEnd: _stopRecording,
                language: _currentLanguage,
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
