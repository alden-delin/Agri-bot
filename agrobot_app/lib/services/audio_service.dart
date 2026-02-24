import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final _audioRecorder = AudioRecorder();
  final _audioPlayer = AudioPlayer();
  
  bool _isRecording = false;
  bool get isRecording => _isRecording;

  // Request microphone permission
  Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  // Start recording
  Future<bool> startRecording() async {
    try {
      // Check permission
      if (!await _audioRecorder.hasPermission()) {
        final granted = await requestMicrophonePermission();
        if (!granted) return false;
      }

      // Get temp directory for recording
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/recording_${DateTime.now().millisecondsSinceEpoch}.wav';

      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        ),
        path: path,
      );

      _isRecording = true;
      return true;
    } catch (e) {
      print('Error starting recording: $e');
      return false;
    }
  }

  // Stop recording and return file path
  Future<String?> stopRecording() async {
    try {
      final path = await _audioRecorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      print('Error stopping recording: $e');
      _isRecording = false;
      return null;
    }
  }

  // Cancel recording
  Future<void> cancelRecording() async {
    try {
      await _audioRecorder.cancel();
      _isRecording = false;
    } catch (e) {
      print('Error cancelling recording: $e');
    }
  }

  // Play audio from file
  Future<void> playAudio(String filePath) async {
    try {
      await _audioPlayer.setFilePath(filePath);
      await _audioPlayer.play();
    } catch (e) {
      print('Error playing audio: $e');
    }
  }

  // Play audio from bytes
  Future<void> playAudioBytes(List<int> bytes) async {
    try {
      // Save bytes to temp file
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/response_${DateTime.now().millisecondsSinceEpoch}.wav';
      final file = File(path);
      await file.writeAsBytes(bytes);
      
      await playAudio(path);
    } catch (e) {
      print('Error playing audio bytes: $e');
    }
  }

  // Stop playback
  Future<void> stopPlayback() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print('Error stopping playback: $e');
    }
  }

  // Check if audio is playing
  bool get isPlaying => _audioPlayer.playing;

  // Get playback stream
  Stream<PlayerState> get playerStateStream => _audioPlayer.playerStateStream;

  // Dispose
  void dispose() {
    _audioRecorder.dispose();
    _audioPlayer.dispose();
  }
}
