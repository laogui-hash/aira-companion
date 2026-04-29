import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/character.dart';
import '../models/chat_message.dart';

/// 本地存储服务（聊天记录 + 角色设定）
class StorageService extends ChangeNotifier {
  static const _characterKey = 'character';
  static const _chatHistoryKey = 'chat_history';
  static const _onboardedKey = 'onboarded';
  static const _apiKeyKey = 'deepseek_api_key';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// 角色设定
  Future<Character> getCharacter() async {
    final jsonStr = _prefs.getString(_characterKey);
    if (jsonStr == null) return Character.defaultCharacter();
    return Character.fromJson(jsonDecode(jsonStr) as Map<String, dynamic>);
  }

  Future<void> saveCharacter(Character character) async {
    await _prefs.setString(_characterKey, jsonEncode(character.toJson()));
    notifyListeners();
  }

  /// 是否已 onboarding
  Future<bool> get isOnboarded async =>
      _prefs.getBool(_onboardedKey) ?? false;
  Future<void> setOnboarded() async {
    await _prefs.setBool(_onboardedKey, true);
    notifyListeners();
  }

  /// 聊天记录
  Future<List<ChatMessage>> getChatHistory() async {
    final list = _prefs.getStringList(_chatHistoryKey) ?? [];
    return list.map((e) {
      final map = jsonDecode(e) as Map<String, dynamic>;
      return ChatMessage.fromJson(map);
    }).toList();
  }

  Future<void> saveChatHistory(List<ChatMessage> messages) async {
    final list = messages.map((m) => jsonEncode(m.toJson())).toList();
    await _prefs.setStringList(_chatHistoryKey, list);
  }

  Future<void> clearChatHistory() async {
    await _prefs.remove(_chatHistoryKey);
    notifyListeners();
  }

  /// DeepSeek API Key
  Future<String?> getApiKey() async {
    return _prefs.getString(_apiKeyKey);
  }

  Future<void> saveApiKey(String key) async {
    await _prefs.setString(_apiKeyKey, key.trim());
    notifyListeners();
  }
}
