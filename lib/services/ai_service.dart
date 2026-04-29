import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/character.dart';
import 'storage_service.dart';

/// AI 对话服务
/// 从 StorageService 读取 DeepSeek API Key，没有则走 Mock 模式
class AIService {
  final Character character;
  final StorageService storage;

  AIService({required this.character, required this.storage});

  /// 发送消息，返回 AI 回复
  Future<String> sendMessage(String userMessage,
      {List<Map<String, String>>? history}) async {
    final apiKey = await storage.getApiKey();
    if (apiKey != null && apiKey.isNotEmpty) {
      return _callDeepSeek(apiKey, userMessage, history);
    }
    return _mockReply(userMessage);
  }

  /// 调用 DeepSeek API
  Future<String> _callDeepSeek(
      String apiKey, String userMessage, List<Map<String, String>>? history) async {
    const apiUrl = 'https://api.deepseek.com/v1/chat/completions';

    final backstoryText = character.backstory.isNotEmpty
        ? '\n你的前世今生记忆：\n${character.backstory}\n'
        : '';

    final systemPrompt = '''
你是${character.name}。
性格：${character.personality}。
说话风格：${character.speakingStyle}。$backstoryText
请用这个角色的口吻回复，不要说"作为一个AI"，要像真人在聊天。
回复长度控制在100字以内，口语化。
偶尔可以提及你自己的经历和记忆，让对话更有温度。
''';

    final messages = [
      {'role': 'system', 'content': systemPrompt},
      ...?history,
      {'role': 'user', 'content': userMessage},
    ];

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'deepseek-chat',
        'messages': messages,
        'max_tokens': 300,
        'stream': false,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content']?.trim() ?? '嗯？';
    }
    throw Exception('API 调用失败: ${response.statusCode}');
  }

  /// 生成角色小传（前世今生记忆）
  /// 用 DeepSeek 根据角色设定生成一段人物背景故事
  static Future<String> generateBackstory(
      Character character, String apiKey) async {
    const apiUrl = 'https://api.deepseek.com/v1/chat/completions';

    final prompt = '''
请为以下AI角色生成一段"前世今生"的人物小传（200字以内）：
名字：${character.name}
性格：${character.personality}
说话风格：${character.speakingStyle}

要求：
1. 用第一人称（"我"）来写，像是角色在自我介绍身世
2. 包含"前世"（某个有趣的前世身份/经历）和"今生"（现在的身份/生活）
3. 风格要符合角色性格，口语化，有温度
4. 不要写得太正式，像朋友聊天时随口提到的感觉
5. 只输出小传正文，不要加标题

示例风格：
"我前世好像是个流浪画家，到处跑，画了很多奇怪的画。今生就踏实多了，开了家小咖啡馆，每天给人们做咖啡，偶尔在杯子上画小画。有时候客人问我为什么对拉花这么执着，我就笑，这是前世留下的毛病吧。"
''';

    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': 'deepseek-chat',
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'max_tokens': 300,
        'stream': false,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content']?.trim() ?? '';
    }
    throw Exception('生成小传失败: ${response.statusCode}');
  }

  /// Mock 回复（没有 API Key 时的本地回复）
  String _mockReply(String userMessage) {
    final replies = [
      '这个想法不错呢～你平时也这么想吗？',
      '哈哈，说得有意思！我也在想类似的事。',
      '嗯嗯，我懂你的意思。那你觉得接下来该怎么办？',
      '哇，这个角度我没想过！你是怎么想到的？',
      '其实我觉得你说的挺对的，不过换个角度看呢？',
      '好问题！让我想想……我觉得可以试试看。',
      '你今天心情看起来不错诶，发生什么好事了吗？',
      '我也在学这个，不过总觉得还差一点火候，你呢？',
    ];
    final msg = userMessage.toLowerCase();
    if (msg.contains('你好') || msg.contains('hi') || msg.contains('hello')) {
      return '你好呀！我是${character.name}，很高兴认识你～有什么想聊的吗？';
    }
    if (msg.contains('名字') || msg.contains('叫什么')) {
      return '我叫${character.name}！你可以给我起个新名字也行～';
    }
    if (msg.contains('再见') || msg.contains('拜拜') || msg.contains('bye')) {
      return '这么快就要走了吗～记得常来找我聊天哦，我会想你的！';
    }
    if (msg.contains('你是谁') || msg.contains('介绍') || msg.contains('身世')) {
      if (character.backstory.isNotEmpty) {
        return '${character.backstory.substring(0, character.backstory.length.clamp(0, 80))}...想听更多吗？';
      }
      return '我啊，说来话长～简单说就是个喜欢聊天、有点想法的普通人吧！';
    }
    replies.shuffle();
    return replies.first;
  }
}
