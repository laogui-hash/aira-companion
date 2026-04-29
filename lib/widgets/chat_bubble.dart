import 'package:flutter/material.dart';
import '../models/chat_message.dart';

/// 聊天气泡组件
class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback onSpeak;
  final String characterName;

  const ChatBubble({
    super.key,
    required this.message,
    required this.onSpeak,
    required this.characterName,
  });

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI 头像
          if (!isUser) _buildAvatar(),
          const SizedBox(width: 8),
          // 气泡
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isUser ? const Color(0xFF6C63FF) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : Colors.black87,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 语音播报按钮（仅 AI 消息）
          if (!isUser)
            GestureDetector(
              onTap: onSpeak,
              child: const Icon(Icons.volume_up, size: 18, color: Colors.grey),
            ),
        ],
      ),
    );
  }

  Widget _buildAvatar() => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: const Color(0xFF6C63FF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Center(
          child: Text(
            characterName.isNotEmpty ? characterName[0] : '?',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      );
}
