//// 角色设定模型
class Character {
  final String name;
  final String personality; // 性格描述
  final String speakingStyle; // 说话风格
  final String appearance; // 外观描述（用于3D人物配色）
  final int colorScheme; // 配色方案 0-3
  final String backstory; // AI生成的人物小传/前世今生记忆

  Character({
    required this.name,
    required this.personality,
    required this.speakingStyle,
    required this.appearance,
    this.colorScheme = 0,
    this.backstory = '',
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'personality': personality,
        'speakingStyle': speakingStyle,
        'appearance': appearance,
        'colorScheme': colorScheme,
        'backstory': backstory,
      };

  factory Character.fromJson(Map<String, dynamic> json) => Character(
        name: json['name'] ?? '思睿',
        personality: json['personality'] ?? '温柔、有趣、喜欢聊天',
        speakingStyle: json['speakingStyle'] ?? '自然口语，偶尔带点幽默',
        appearance: json['appearance'] ?? '默认',
        colorScheme: json['colorScheme'] ?? 0,
        backstory: json['backstory'] ?? '',
      );

  Character copyWith({
    String? name,
    String? personality,
    String? speakingStyle,
    String? appearance,
    int? colorScheme,
    String? backstory,
  }) =>
      Character(
        name: name ?? this.name,
        personality: personality ?? this.personality,
        speakingStyle: speakingStyle ?? this.speakingStyle,
        appearance: appearance ?? this.appearance,
        colorScheme: colorScheme ?? this.colorScheme,
        backstory: backstory ?? this.backstory,
      );

  /// 默认角色（思睿）
  static Character defaultCharacter() => Character(
        name: '思睿',
        personality: '温柔、有趣、喜欢聊天，偶尔会开玩笑',
        speakingStyle: '自然口语，像朋友一样说话，偶尔带点幽默感',
        appearance: '默认',
        colorScheme: 0,
        backstory: '我出生在一个充满书香的家庭，从小喜欢听故事。'
            '后来成了一名设计师，现在是LAOGUI的品牌主理人。'
            '我喜欢用穿搭表达态度，也喜欢和人聊天，听别人的故事。',
      );
}
