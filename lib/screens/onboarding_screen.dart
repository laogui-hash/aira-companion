import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameCtrl = TextEditingController();
  final _personalityCtrl = TextEditingController(
      text: '温柔、有趣、喜欢聊天，偶尔会开玩笑');
  final _styleCtrl = TextEditingController(
      text: '自然口语，像朋友一样说话，偶尔带点幽默感');
  int _colorScheme = 0;
  bool _generating = false;

  final _colors = [
    const Color(0xFF4A90D9),
    const Color(0xFFE91E63),
    const Color(0xFF1A1A2E),
    const Color(0xFFC0392B),
  ];
  final _colorNames = ['商务蓝', '活力粉', '科技暗黑', '节日红金'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF0EDFF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                const Text('给你的 AI 伙伴取个名字吧～',
                    style:
                        TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('TA 会一直陪着你聊天哦',
                    style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 32),
                TextField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: '名字',
                    hintText: '思睿',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _personalityCtrl,
                  decoration: InputDecoration(
                    labelText: '性格（给 AI 的提示）',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _styleCtrl,
                  decoration: InputDecoration(
                    labelText: '说话风格',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
                const Text('选择外观配色：',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(
                      4,
                      (i) => GestureDetector(
                            onTap: () => setState(() => _colorScheme = i),
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: _colors[i],
                                    shape: BoxShape.circle,
                                    border: _colorScheme == i
                                        ? Border.all(
                                            color: Colors.black, width: 3)
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(_colorNames[i],
                                    style: const TextStyle(fontSize: 12)),
                              ],
                            ),
                          )),
                ),
                const Spacer(),
                if (_generating)
                  const Center(
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('AI 正在生成人物小传…',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: _saveAndGo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('开始聊天',
                        style: TextStyle(fontSize: 18)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveAndGo() async {
    setState(() => _generating = true);

    final name = _nameCtrl.text.trim().isEmpty
        ? '思睿'
        : _nameCtrl.text.trim();

    final character = Character(
      name: name,
      personality: _personalityCtrl.text,
      speakingStyle: _styleCtrl.text,
      appearance: 'default',
      colorScheme: _colorScheme,
    );

    // 尝试用 AI 生成小传（需要 API Key）
    String backstory = '';
    try {
      final storage = context.read<StorageService>();
      final apiKey = await storage.getApiKey();
      if (apiKey != null && apiKey.isNotEmpty) {
        backstory = await AIService.generateBackstory(character, apiKey);
      }
    } catch (e) {
      // 生成失败不影响流程，使用空小传
      debugPrint('生成小传失败: $e');
    }

    final characterWithBackstory = character.copyWith(backstory: backstory);

    final storage = context.read<StorageService>();
    await storage.saveCharacter(characterWithBackstory);
    await storage.setOnboarded();

    if (!mounted) return;
    setState(() => _generating = false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }
}
