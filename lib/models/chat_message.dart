/// 聊天消息模型
class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final bool isPlaying; // TTS 是否正在播放此消息

  ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.isPlaying = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isUser': isUser,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'isPlaying': isPlaying,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: json['id'],
        text: json['text'],
        isUser: json['isUser'],
        timestamp: DateTime.fromMillisecondsSinceEpoch(json['timestamp']),
        isPlaying: json['isPlaying'] ?? false,
      );

  ChatMessage copyWith({bool? isPlaying}) => ChatMessage(
        id: id,
        text: text,
        isUser: isUser,
        timestamp: timestamp,
        isPlaying: isPlaying ?? this.isPlaying,
      );
}
