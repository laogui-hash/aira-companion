import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../models/character.dart';

/// 3D 人物视图 — 通过 WebView 加载 Three.js
class CharacterView extends StatefulWidget {
  final Character character;
  const CharacterView({super.key, required this.character});

  @override
  State<CharacterView> createState() => _CharacterViewState();
}

class _CharacterViewState extends State<CharacterView> {
  WebViewController? _ctrl;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _initWebView();
    }
  }

  void _initWebView() {
    final ctrl = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset('assets/3d/character.html');

    ctrl.addJavaScriptChannel(
      'FlutterChannel',
      onMessageReceived: (msg) => print('JS: ${msg.message}'),
    );

    setState(() => _ctrl = ctrl);

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _sendColorScheme();
    });
  }

  void _sendColorScheme() {
    _ctrl?.runJavaScript('setColorScheme(${widget.character.colorScheme})');
  }

  @override
  Widget build(BuildContext context) {
    if (kIsWeb || _ctrl == null) return _buildPlaceholder();
    return WebViewWidget(controller: _ctrl!);
  }

  Widget _buildPlaceholder() => Container(
        color: Colors.transparent,
        child: const Center(
          child: CircleAvatar(
            radius: 60,
            backgroundColor: Color(0xFF6C63FF),
            child: Icon(Icons.person, size: 60, color: Colors.white),
          ),
        ),
      );
}
