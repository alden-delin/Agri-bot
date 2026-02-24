import 'package:flutter/material.dart';
import '../models/message.dart';
import '../services/audio_service.dart';

class ChatBubble extends StatefulWidget {
  final Message message;

  const ChatBubble({super.key, required this.message});

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool _isPlaying = false;
  final _audioService = AudioService();

  @override
  void initState() {
    super.initState();
    // Listen to audio player state if this is a bot message with audio
    if (!widget.message.isUser && widget.message.audioPath != null) {
      _audioService.playerStateStream.listen((state) {
        if (mounted) {
          setState(() {
            _isPlaying = state.playing;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isUser = widget.message.isUser;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isUser ? Colors.blue[100] : Colors.green[100],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Message Text
            Text(
              widget.message.text,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            // Timestamp
            Text(
              _formatTime(widget.message.timestamp),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            // Audio playback button for bot messages
            if (!isUser && widget.message.audioPath != null) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  if (_isPlaying) {
                    await _audioService.stopPlayback();
                  } else {
                    await _audioService.playAudio(widget.message.audioPath!);
                  }
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isPlaying ? Icons.stop_circle : Icons.play_circle,
                      color: Colors.green[700],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isPlaying ? 'Stop' : 'Play Audio',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}
