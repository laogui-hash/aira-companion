# Aira 陪伴 — AI 虚拟人聊天 App

Flutter + 3D 虚拟人 + DeepSeek API 的聊天陪伴应用。

## 功能

- 🎭 用户自定义角色名字、性格、说话风格、外观配色
- 🤖 3D 卡通虚拟人（WebView + Three.js 程序化生成）
- 💬 AI 对话（支持 DeepSeek API，无 Key 时走本地 Mock）
- 🔊 TTS 语音播报（AI 回复自动朗读）
- 💾 聊天记录本地持久化
- ⚙️ 设置页：重新设定角色 / 清除记录 / 填入 DeepSeek API Key

## 快速开始

### 1. 安装依赖

```bash
cd aira_companion
flutter pub get
```

### 2. 运行

```bash
# Android / iOS 真机或模拟器
flutter run

# Web（3D 人物显示为占位图标，聊天功能正常）
flutter run -d chrome
```

### 3. 配置 DeepSeek API Key（可选）

1. 打开 App → 点右上角 ⚙️
2. 点「设置 DeepSeek API Key」
3. 填入你的 Key（`sk-...` 开头）
4. 保存后自动生效，后续对话走 DeepSeek API

没有 Key 也能用，会走本地 Mock 回复。

## 项目结构

```
lib/
├── main.dart              # 入口，路由
├── models/
│   ├── character.dart     # 角色设定模型
│   └── chat_message.dart # 聊天消息模型
├── services/
│   ├── storage_service.dart  # 本地存储（shared_preferences）
│   ├── ai_service.dart      # AI 对话（DeepSeek / Mock）
│   └── tts_service.dart    # TTS 语音播报
├── screens/
│   ├── onboarding_screen.dart  # 首次启动，设定角色
│   └── home_screen.dart       # 主聊天页面
└── widgets/
    ├── character_view.dart  # 3D 人物 WebView
    └── chat_bubble.dart    # 聊天气泡组件
```

## 注意事项

- Android 需要网络权限（已配置），因为 WebView 加载 CDN 的 Three.js
- iOS 需要在 `Info.plist` 添加 `io.flutter.embedded_views_preview` 和允许 HTTP（Three.js CDN 是 HTTPS，无需特殊配置）
- DeepSeek API 文档：https://platform.deepseek.com/docs

## 已知问题

- 3D 人物在 Web 平台显示为占位图标（WebView 不支持）
- TTS 在模拟器上可能无声音（用真机测试）
- `flutter pub get` 如遇锁冲突，删除 `pubspec.lock` 重试
