/// «رحلتي»: مسار المستويات — منقول من علّمني (LEVELS في src/data/curriculum.js).
///
/// عشرة مستويات بالترتيب: ستة للحروف، اتنين للمدود، واتنين للأرقام. كل مستوى
/// بيفتح نشاطه الخاص، والطفل بيخلّصه لما يسمع كل عناصره.
library;

/// نوع محتوى المستوى.
enum LevelKind { letters, madd, numbers }

/// مستوى واحد في المسار.
class Level {
  const Level({
    required this.id,
    required this.kind,
    required this.activity,
    required this.title,
    required this.sub,
    required this.color,
    required this.emoji,
    this.letters = const <int>[],
    this.madd = const <int>[],
    this.numbers = const <int>[],
  });

  final String id;
  final LevelKind kind;

  /// اسم النشاط اللي بيتفتح في المستوى.
  final String activity;
  final String title;
  final String sub;

  /// لون الكارت (ARGB).
  final int color;
  final String emoji;

  /// معرّفات الحروف (لمستويات الحروف).
  final List<int> letters;

  /// معرّفات المدود.
  final List<int> madd;

  /// قيم الأرقام.
  final List<int> numbers;
}

/// المسار كامل بالترتيب.
const List<Level> levels = <Level>[
  Level(
    id: 'letters-1',
    kind: LevelKind.letters,
    activity: 'تتبّع الحرف',
    title: 'المستوى الأول',
    sub: 'أ · ب · ت · ث · ج · ح',
    color: 0xFFFFD233,
    emoji: '✍️',
    letters: <int>[1, 2, 3, 4, 5, 6],
  ),
  Level(
    id: 'letters-2',
    kind: LevelKind.letters,
    activity: 'وصّل الحرف بالصورة',
    title: 'المستوى الثاني',
    sub: 'خ · د · ذ · ر · ز · س',
    color: 0xFF3E6FC4,
    emoji: '🧩',
    letters: <int>[7, 8, 9, 10, 11, 12],
  ),
  Level(
    id: 'letters-3',
    kind: LevelKind.letters,
    activity: 'الذاكرة',
    title: 'المستوى الثالث',
    sub: 'ش · ص · ض · ط · ظ · ع',
    color: 0xFF17A97C,
    emoji: '🃏',
    letters: <int>[13, 14, 15, 16, 17, 18],
  ),
  Level(
    id: 'letters-4',
    kind: LevelKind.letters,
    activity: 'المختلف',
    title: 'المستوى الرابع',
    sub: 'غ · ف · ق · ك · ل · م',
    color: 0xFFFF6B6B,
    emoji: '🔍',
    letters: <int>[19, 20, 21, 22, 23, 24],
  ),
  Level(
    id: 'letters-5',
    kind: LevelKind.letters,
    activity: 'رتّب الكلمة',
    title: 'المستوى الخامس',
    sub: 'ن · ه · و · ي',
    color: 0xFFFF9E3D,
    emoji: '🔤',
    letters: <int>[25, 26, 27, 28],
  ),
  Level(
    id: 'letters-6',
    kind: LevelKind.letters,
    activity: 'الحرف فين؟',
    title: 'المستوى السادس',
    sub: 'ب · ج · س · ع · ك · ن',
    color: 0xFFB4A4EE,
    emoji: '📍',
    letters: <int>[2, 5, 12, 18, 22, 25],
  ),
  Level(
    id: 'madd-1',
    kind: LevelKind.madd,
    activity: 'اسمع واختار',
    title: 'المد الأول',
    sub: 'با · بو · بي',
    color: 0xFFB4A4EE,
    emoji: '🎵',
    madd: <int>[1, 2, 3],
  ),
  Level(
    id: 'madd-2',
    kind: LevelKind.madd,
    activity: 'لوّن',
    title: 'المد التاني',
    sub: 'جا · جو · جي',
    color: 0xFF3E6FC4,
    emoji: '🎨',
    madd: <int>[4, 5, 6],
  ),
  Level(
    id: 'numbers-1',
    kind: LevelKind.numbers,
    activity: 'عدّ باللمس',
    title: 'الأرقام الأولى',
    sub: 'من صفر لعشرة',
    color: 0xFFFFD233,
    emoji: '🔢',
    numbers: <int>[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
  ),
  Level(
    id: 'numbers-2',
    kind: LevelKind.numbers,
    activity: 'وصّل النقط',
    title: 'الأرقام التانية',
    sub: 'من حداشر لعشرين',
    color: 0xFF17A97C,
    emoji: '✏️',
    numbers: <int>[11, 12, 13, 14, 15, 16, 17, 18, 19, 20],
  ),
];
