import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';

/// TTS 语音播报服务
class TTSService {
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  Future<void> init() async {
    if (_isInitialized) return;

    await _tts.setLanguage(Platform.isIOS ? 'zh-CN' : 'zh-CN');
    await _tts.setSpeechRate(0.9); // 语速（0.0 ~ 1.0+）
    await _tts.setVolume(0.8);
    await _tts.setPitch(1.0);

    _isInitialized = true;
  }

  /// 播报文字
  Future<void> speak(String text) async {
    await init();
    await _tts.stop(); // 先停止当前播报
    await _tts.speak(text);
  }

  /// 停止播报
  Future<void> stop() async {
    await _tts.stop();
  }

  /// 是否正在播报（简化实现，实际项目中可用 await _tts.getEngines() 触发后判断）
  Future<bool> get isSpeaking async {
    // flutter_tts 没有直接获取 speaking 状态的 API
    // 这里返回一个 Future 以匹配返回类型，实际播报状态由 UI 层维护
    return false;
  }

  void dispose() {
    _tts.stop();
  }
}
