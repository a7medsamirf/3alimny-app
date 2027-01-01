/// كتالوج الألعاب — مقسّم إلى نماذج نظيفة (Models) مع مسارات صور الألعاب المفرغة.
///
/// كل لعبة ليها تصنيف أساسي واحد، ومسار صورة شفافة اختياري داخل
/// `assets/images/games/`. الألعاب غير الجاهزة (`isReady = false`) تظهر
/// بكارت أبيض وشارة «قريباً».
library;

/// تصنيف لعبة.
class GameCategory {
  const GameCategory({
    required this.key,
    required this.label,
    required this.color,
  });

  final String key;
  final String label;
  final int color;
}

/// التصنيفات بترتيب علّمني (الكل يُضاف في الشاشة).
const List<GameCategory> gameCategories = <GameCategory>[
  GameCategory(key: 'thinking', label: 'تفكير', color: 0xFFB3E5FC),
  GameCategory(key: 'math', label: 'حساب', color: 0xFFFF8A80),
  GameCategory(key: 'colors', label: 'ألوان', color: 0xFF69DB7C),
  GameCategory(key: 'puzzles', label: 'بازل', color: 0xFFFFB74D),
  GameCategory(key: 'review', label: 'مراجعة', color: 0xFFD0BFFF),
];

/// لعبة واحدة في الكتالوج.
class GameInfo {
  const GameInfo({
    required this.key,
    required this.name,
    required this.emoji,
    required this.category,
    this.subtitle = 'لعبة ممتعة',
    this.imageAsset,
    this.cardColor,
    this.isReady = false,
  });

  final String key;
  final String name;
  final String emoji;
  final String category;

  /// وصف مختصر تحت اسم اللعبة.
  final String subtitle;

  /// مسار الصورة الشفافة داخل `assets/images/games/`.
  final String? imageAsset;

  /// لون مميّز للكارت عند توفر اللعبة.
  final int? cardColor;

  /// متعملة في التطبيق؟ (اللي لأ بتظهر بكارت أبيض وشارة «قريباً»).
  final bool isReady;
}

/// كل الألعاب في علّمني (الألعاب ذات الصور المفرغة في المقدمة).
const List<GameInfo> gameCatalog = <GameInfo>[
  // ── ألعاب بصور PNG مفرغة داخل assets/images/games/ ──
  GameInfo(
    key: 'odd',
    name: 'اكتشف المختلف',
    subtitle: 'قوة الملاحظة',
    emoji: '🔍',
    category: 'thinking',
    imageAsset: 'assets/images/games/detective_monkey.png',
    cardColor: 0xFF38BDF8,
    isReady: true,
  ),
  GameInfo(
    key: 'memory',
    name: 'الذاكرة',
    subtitle: 'طابق الصور',
    emoji: '🃏',
    category: 'thinking',
    imageAsset: 'assets/images/games/memory_cards.png',
    cardColor: 0xFFA78BFA,
    isReady: true,
  ),
  GameInfo(
    key: 'patterns',
    name: 'إكمال الأنماط',
    subtitle: 'تفكير منطقي',
    emoji: '🔁',
    category: 'thinking',
    imageAsset: 'assets/images/games/patterns.png',
    cardColor: 0xFFFFB020,
    isReady: true,
  ),
  GameInfo(
    key: 'trace',
    name: 'تتبع الحرف',
    subtitle: 'تدرب على الكتابة',
    emoji: '✍️',
    category: 'thinking',
    imageAsset: 'assets/images/games/tracing_pencil.png',
    cardColor: 0xFFFFD233,
      isReady: true,
  ),
  GameInfo(
    key: 'match',
    name: 'وصّل الحرف',
    subtitle: 'تطابق الحروف',
    emoji: '🧩',
    category: 'puzzles',
    imageAsset: 'assets/images/games/letter_match_puzzle.png',
    cardColor: 0xFF2DD4BF,
      isReady: true,
  ),
  GameInfo(
    key: 'sizecmp',
    name: 'الكبير والصغير',
    subtitle: 'قارن الأحجام',
    emoji: '📏',
    category: 'thinking',
    imageAsset: 'assets/images/games/size_compare.png',
    cardColor: 0xFF34D399,
      isReady: true,
  ),

  // ── باقي ألعاب التفكير ──
  GameInfo(
    key: 'missing',
    name: 'إيه الناقص؟',
    subtitle: 'تحدي الذكاء',
    emoji: '❓',
    category: 'thinking',
    cardColor: 0xFFFF6B6B,
    isReady: true,
  ),
  GameInfo(
    key: 'shapes',
    name: 'الأشكال',
    subtitle: 'توصيل وتصنيف',
    emoji: '🔺',
    category: 'thinking',
      isReady: true,
  ),

  // ── حساب ──
  GameInfo(
    key: 'seq',
    name: 'الأرقام الناقصة',
    subtitle: 'كمّل التسلسل',
    emoji: '🪜',
    category: 'math',
    cardColor: 0xFF60A5FA,
    isReady: true,
  ),
  GameInfo(
    key: 'add',
    name: 'اجمع',
    subtitle: 'حساب ممتع',
    emoji: '➕',
    category: 'math',
    cardColor: 0xFF34D399,
    isReady: true,
  ),
  GameInfo(
    key: 'moreless',
    name: 'مين أكتر؟',
    subtitle: 'قارن الأعداد',
    emoji: '⚖️',
    category: 'math',
    cardColor: 0xFFFB923C,
    isReady: true,
  ),
  GameInfo(key: 'tapcount', name: 'عدّ باللمس', emoji: '👆', category: 'math', isReady: true,),
  GameInfo(key: 'countmatch', name: 'وصّل الرقم', emoji: '🧮', category: 'math', isReady: true,),
  GameInfo(key: 'dots', name: 'وصّل النقط', emoji: '✏️', category: 'math', isReady: true,),
  GameInfo(key: 'numpad', name: 'لوحة الأرقام', emoji: '⌨️', category: 'math', isReady: true,),
  GameInfo(key: 'balloons', name: 'بالونات الأرقام', emoji: '🎈', category: 'math', isReady: true,),
  GameInfo(key: 'ntrace', name: 'اكتب الرقم', emoji: '✏️', category: 'math', isReady: true,),

  // ── ألوان ──
  GameInfo(
    key: 'findcolor',
    name: 'لاقي اللون',
    subtitle: 'تعرّف على الألوان',
    emoji: '🎨',
    category: 'colors',
    cardColor: 0xFFF472B6,
    isReady: true,
  ),
  GameInfo(key: 'colortrain', name: 'قطار الألوان', emoji: '🚂', category: 'colors', isReady: true,),
  GameInfo(key: 'colorcards', name: 'بطاقات الألوان', emoji: '🃏', category: 'colors', isReady: true,),
  GameInfo(key: 'color', name: 'لوّن', emoji: '🎨', category: 'colors', isReady: true,),

  // ── بازل ──
  GameInfo(key: 'puzzle', name: 'البازل', emoji: '🧩', category: 'puzzles', isReady: true,),
  GameInfo(key: 'music', name: 'الآلة الموسيقية', emoji: '🎹', category: 'puzzles', isReady: true,),

  // ── مراجعة ──
  GameInfo(
    key: 'first',
    name: 'الحرف الأول',
    subtitle: 'اختار الحرف',
    emoji: '🖼️',
    category: 'review',
    cardColor: 0xFF2DD4BF,
    isReady: true,
  ),
  GameInfo(key: 'find', name: 'دور على الحرف', emoji: '🔎', category: 'review', isReady: true,),
  GameInfo(key: 'order', name: 'رتّب الحروف', emoji: '🪜', category: 'review', isReady: true,),
  GameInfo(key: 'word', name: 'رتّب الكلمة', emoji: '🔤', category: 'review', isReady: true,),
  GameInfo(key: 'spell', name: 'هجّي الكلمة', emoji: '🔤', category: 'review', isReady: true,),
  GameInfo(key: 'wordpic', name: 'حرف وكلمة', emoji: '🖼️', category: 'review', isReady: true,),
  GameInfo(key: 'listen', name: 'اسمع واختار', emoji: '👂', category: 'review', isReady: true,),
  GameInfo(key: 'position', name: 'الحرف فين؟', emoji: '📍', category: 'review', isReady: true,),
  GameInfo(key: 'wildfarm', name: 'البرية والمزرعة', emoji: '🌍', category: 'review', isReady: true,),
  GameInfo(key: 'babymatch', name: 'الأم وصغيرها', emoji: '🐣', category: 'review', isReady: true,),
  GameInfo(key: 'animalsound', name: 'اسمع الصوت', emoji: '👂', category: 'review', isReady: true,),
  GameInfo(key: 'quiz', name: 'امتحان صغير', emoji: '🎯', category: 'review', isReady: true,),
  GameInfo(key: 'firstsound', name: 'أول صوت', emoji: '🗣️', category: 'review', isReady: true,),
  GameInfo(key: 'soundhunt', name: 'صوت الحرف', emoji: '👂', category: 'review', isReady: true,),
];

/// الألعاب المتعملة فعلًا.
List<GameInfo> get readyGames =>
    gameCatalog.where((GameInfo g) => g.isReady).toList(growable: false);

/// بحث بالمفتاح.
GameInfo? gameByKey(String key) {
  for (final GameInfo game in gameCatalog) {
    if (game.key == key) return game;
  }
  return null;
}
