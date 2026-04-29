import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/chat_message.dart';
import '../models/character.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';
import '../services/tts_service.dart';
import '../widgets/character_view.dart';
import '../widgets/chat_bubble.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<ChatMessage> _messages = [];
  final _tts = TTSService();
  AIService? _aiService;
  bool _isLoading = false;
  Character _character = Character.defaultCharacter();

  @override
  void initState() {
    super.initState();
    _initAsync();
  }

  Future<void> _initAsync() async {
    final storage = context.read<StorageService>();
    final c = await storage.getCharacter();
    if (!mounted) return;
    setState(() => _character = c);
    _createAIService(storage);
    final h = await storage.getChatHistory();
    if (!mounted) return;
    setState(() => _messages.addAll(h));
  }

  void _createAIService(StorageService storage) {
    _aiService = AIService(character: _character, storage: storage);
  }

  Future<void> _sendMessage() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _isLoading) return;
    _msgCtrl.clear();

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      text: text,
      isUser: true,
      timestamp: DateTime.now(),
    );
    setState(() {
      _messages.add(userMsg);
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final ai = _aiService;
      if (ai == null) throw Exception('AI 服务未初始化');
      final reply = await ai.sendMessage(text);
      if (!mounted) return;
      final aiMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: reply,
        isUser: false,
        timestamp: DateTime.now(),
      );
      setState(() => _messages.add(aiMsg));
      _scrollToBottom();
      await _tts.speak(reply);
    } catch (e) {
      if (!mounted) return;
      final errMsg = ChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: '抱歉，出错了：$e',
        isUser: false,
        timestamp: DateTime.now(),
      );
      setState(() => _messages.add(errMsg));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF0EDFF), Colors.white],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildTopBar(),
              SizedBox(
                height: 260,
                child: CharacterView(character: _character),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  itemCount: _messages.length,
                  itemBuilder: (ctx, i) => ChatBubble(
                    message: _messages[i],
                    onSpeak: () => _tts.speak(_messages[i].text),
                    characterName: _character.name,
                  ),
                ),
              ),
              if (_isLoading)
                const Padding(
                  padding: EdgeInsets.all(8),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              _buildInputBar(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          children: [
            Text(_character.name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.settings, size: 20),
              onPressed: _showSettings,
            ),
          ],
        ),
      );

  Widget _buildInputBar() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _msgCtrl,
                decoration: InputDecoration(
                  hintText: '和${_character.name}聊点什么…',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                ),
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send, color: Color(0xFF6C63FF)),
              onPressed: _sendMessage,
            ),
          ],
        ),
      );

  void _showSettings() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('查看人物小传'),
            subtitle: _character.backstory.isEmpty
                ? const Text('暂无小传，点击生成')
                : null,
            onTap: () {
              Navigator.pop(ctx);
              _showBackstoryDialog();
            },
          ),
          ListTile(
            leading: const Icon(Icons.refresh),
            title: const Text('重新生成小传'),
            enabled: _character.backstory.isNotEmpty,
            onTap: () {
              Navigator.pop(ctx);
              _regenerateBackstory();
            },
          ),
          ListTile(
            leading: const Icon(Icons.edit),
            title: const Text('重新设定角色'),
            onTap: () async {
              final storage = context.read<StorageService>();
              await storage.setOnboarded(false);
              if (!mounted) return;
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('清除聊天记录'),
            onTap: () async {
              final storage = context.read<StorageService>();
              await storage.clearChatHistory();
              if (!mounted) return;
              setState(() => _messages.clear());
              Navigator.pop(ctx);
            },
          ),
          ListTile(
            leading: const Icon(Icons.key),
            title: const Text('设置 DeepSeek API Key'),
            onTap: () {
              Navigator.pop(ctx);
              _showApiKeyDialog();
            },
          ),
        ],
      ),
    );
  }

  /// 查看/编辑人物小传
  void _showBackstoryDialog() {
    final ctrl = TextEditingController(text: _character.backstory);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('人物小传（前世今生）'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: ctrl,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText: 'AI 生成的人物背景故事…',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          TextButton(
            onPressed: () async {
              final newBackstory = ctrl.text.trim();
              final storage = context.read<StorageService>();
              final updated = _character.copyWith(backstory: newBackstory);
              await storage.saveCharacter(updated);
              if (mounted) {
                setState(() => _character = updated);
                _createAIService(storage);
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('小传已保存')),
              );
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  /// 重新生成小传（需要 API Key）
  Future<void> _regenerateBackstory() async {
    final storage = context.read<StorageService>();
    final apiKey = await storage.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先设置 DeepSeek API Key')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final backstory =
          await AIService.generateBackstory(_character, apiKey);
      final updated = _character.copyWith(backstory: backstory);
      await storage.saveCharacter(updated);
      if (mounted) {
        setState(() {
          _character = updated;
          _createAIService(storage);
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('小传已重新生成')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('生成失败: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showApiKeyDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('设置 API Key'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(hintText: 'sk-...'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消')),
          TextButton(
            onPressed: () async {
              final key = ctrl.text.trim();
              if (key.isEmpty) {
                Navigator.pop(ctx);
                return;
              }
              final storage = context.read<StorageService>();
              await storage.saveApiKey(key);
              // 重新创建 AI 服务以使用新 Key
              if (mounted) {
                setState(() {
                  _createAIService(storage);
                });
              }
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('API Key 已保存')),
              );
            },
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    _tts.dispose();
    super.dispose();
  }
}
