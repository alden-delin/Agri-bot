import 'package:flutter/material.dart';
import '../utils/app_localizations.dart';
import '../utils/constants.dart';

class VoiceButton extends StatelessWidget {
  final bool isRecording;
  final VoidCallback onLongPressStart;
  final VoidCallback onLongPressEnd;
  final SupportedLanguage language;

  const VoiceButton({
    super.key,
    required this.isRecording,
    required this.onLongPressStart,
    required this.onLongPressEnd,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(language);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Recording indicator
        if (isRecording)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  localizations.recording,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
        // Microphone Button
        GestureDetector(
          onLongPressStart: (_) => onLongPressStart(),
          onLongPressEnd: (_) => onLongPressEnd(),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: isRecording ? Colors.red : Colors.green,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (isRecording ? Colors.red : Colors.green).withOpacity(0.3),
                  blurRadius: 12,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Icon(
              isRecording ? Icons.mic : Icons.mic_none,
              size: 40,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Instruction Text
        Text(
          localizations.holdToSpeak,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
