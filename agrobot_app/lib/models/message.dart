class Message {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? audioPath; // Path to audio file for bot responses

  Message({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.audioPath,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      'audioPath': audioPath,
    };
  }

  // Create from JSON
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      text: json['text'],
      isUser: json['isUser'],
      timestamp: DateTime.parse(json['timestamp']),
      audioPath: json['audioPath'],
    );
  }
}
