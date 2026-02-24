import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/audio_service.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';
import '../providers/language_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/modern_chat_bubble.dart';
import '../widgets/typing_indicator.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _audioService = AudioService();
  final _apiService = ApiService();
  final _locationService = LocationService();
  final _storageService = StorageService();
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  List<Message> _messages = [];
  bool _isRecording = false;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _loadData();
    _checkBackendConnection();
  }

  Future<void> _loadData() async {
    // Load chat history
    _messages = _storageService.getChatHistory();
    setState(() {});

    // Request location permission
    await _locationService.requestPermission();
  }

  Future<void> _checkBackendConnection() async {
    final isConnected = await _apiService.testConnection();
    if (!isConnected && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('⚠️ Cannot connect to backend. Check if server is running.'),
          backgroundColor: Colors.orange,
          action: SnackBarAction(
            label: 'Retry',
            textColor: Colors.white,
            onPressed: _checkBackendConnection,
          ),
          duration: const Duration(seconds: 5),
        ),
      );
    }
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
      _isTyping = true;
    });

    final audioPath = await _audioService.stopRecording();
    
    if (audioPath != null) {
      await _sendVoiceMessage(audioPath);
    }

    setState(() {
      _isTyping = false;
    });
  }

  Future<void> _sendTextMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    setState(() {
      _isTyping = true;
    });

    try {
      // Get location
      final position = await _locationService.getCurrentPosition() ??
          await _locationService.getLastKnownPosition();

      if (position == null) {
        _showError('Location permission required');
        setState(() {
          _isTyping = false;
        });
        return;
      }

      // Get device ID and language
      final deviceId = _storageService.getDeviceId();
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      
      if (deviceId == null) {
        _showError('Device ID not found');
        setState(() {
          _isTyping = false;
        });
        return;
      }

      // Add user message
      final userMessage = Message(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      );

      setState(() {
        _messages.add(userMessage);
      });
      _scrollToBottom();

      // Send to API
      final response = await _apiService.sendTextChat(
        message: text,
        language: languageProvider.currentLanguage.englishName,
        deviceId: deviceId,
        latitude: position.latitude,
        longitude: position.longitude,
      );

      if (response != null) {
        // Add bot message
        final botMessage = Message(
          id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
          text: response,
          isUser: false,
          timestamp: DateTime.now(),
        );

        setState(() {
          _messages.add(botMessage);
          _isTyping = false;
        });

        // Save to storage
        await _storageService.saveChatHistory(_messages);
        _scrollToBottom();
      } else {
        _showError('Failed to get response');
        setState(() {
          _isTyping = false;
        });
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
      setState(() {
        _isTyping = false;
      });
    }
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

      // Get device ID and language
      final deviceId = _storageService.getDeviceId();
      final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
      
      if (deviceId == null) {
        _showError('Device ID not found');
        return;
      }

      // Send to API
      final response = await _apiService.sendVoiceChat(
        audioFilePath: audioPath,
        language: languageProvider.currentLanguage.englishName,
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
        _scrollToBottom();

        // Auto-play bot response
        await _audioService.playAudio(botAudioPath);
      } else {
        _showError('Failed to get response');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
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
    return Consumer<LanguageProvider>(
      builder: (context, languageProvider, child) {
        return Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
          child: Column(
              children: [
                // Chat Messages
                Expanded(
                  child: _messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 80,
                                color: AppTheme.mediumGreen.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Start a conversation',
                                style: AppTheme.headingSmall.copyWith(
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Type a message or hold mic to speak',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ).animate().fadeIn(duration: 600.ms),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          itemCount: _messages.length + (_isTyping ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (_isTyping && index == _messages.length) {
                              return const TypingIndicator();
                            }
                            return ModernChatBubble(message: _messages[index]);
                          },
                        ),
                ),
                // Input Area
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Row(
                      children: [
                        // Text Input
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.lightGreen,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: TextField(
                              controller: _textController,
                              onChanged: (text) {
                                setState(() {}); // Update send button icon
                              },
                              decoration: const InputDecoration(
                                hintText: 'Type a message...',
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                              ),
                              maxLines: null,
                              textCapitalization: TextCapitalization.sentences,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // Voice/Send Button
                        GestureDetector(
                          onLongPressStart: (_) => _startRecording(),
                          onLongPressEnd: (_) => _stopRecording(),
                          onTap: () {
                            if (_textController.text.trim().isNotEmpty) {
                              _sendTextMessage();
                            }
                          },
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _isRecording ? Colors.red : AppTheme.primaryGreen,
                                  _isRecording ? Colors.redAccent : AppTheme.accentGreen,
                                ],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [AppTheme.buttonShadow],
                            ),
                            child: Icon(
                              _textController.text.isEmpty
                                  ? (_isRecording ? Icons.stop : Icons.mic)
                                  : Icons.send,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ).animate(target: _isRecording ? 1 : 0).scale(
                              duration: 300.ms,
                              begin: const Offset(1, 1),
                              end: const Offset(1.1, 1.1),
                            ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}
