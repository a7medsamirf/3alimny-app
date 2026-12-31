/// حرف عربي مع اسمه وكلمة مثال.
class ArabicLetter {
  const ArabicLetter({
    required this.letter,
    required this.name,
    required this.exampleWord,
    required this.emoji,
  });

  /// الحرف نفسه.
  final String letter;

  /// اسم الحرف كما يُنطق.
  final String name;

  /// كلمة تبدأ بالحرف.
  final String exampleWord;

  /// رمز تعبيري يمثل الكلمة (بديل مؤقت عن الصور في المرحلة الأولى).
  final String emoji;
}

/// الحروف العربية الثمانية والعشرون بالترتيب الهجائي.
///
/// المحتوى يُقصّ حسب مستوى الصعوبة: 10 حروف للمستوى السهل، 18 للمتوسط،
/// و28 للصعب (راجع `DifficultyConfig.letterCount`). هذا الفصل بين البيانات
/// ومنطق الصعوبة يسمح بإضافة دروس جديدة لاحقًا دون تعديل الشاشات.
const List<ArabicLetter> arabicLetters = <ArabicLetter>[
  ArabicLetter(letter: 'أ', name: 'ألف', exampleWord: 'أرنب', emoji: '🐰'),
  ArabicLetter(letter: 'ب', name: 'باء', exampleWord: 'بطة', emoji: '🦆'),
  ArabicLetter(letter: 'ت', name: 'تاء', exampleWord: 'تفاحة', emoji: '🍎'),
  ArabicLetter(letter: 'ث', name: 'ثاء', exampleWord: 'ثعلب', emoji: '🦊'),
  ArabicLetter(letter: 'ج', name: 'جيم', exampleWord: 'جمل', emoji: '🐪'),
  ArabicLetter(letter: 'ح', name: 'حاء', exampleWord: 'حصان', emoji: '🐴'),
  ArabicLetter(letter: 'خ', name: 'خاء', exampleWord: 'خروف', emoji: '🐑'),
  ArabicLetter(letter: 'د', name: 'دال', exampleWord: 'دجاجة', emoji: '🐔'),
  ArabicLetter(letter: 'ذ', name: 'ذال', exampleWord: 'ذئب', emoji: '🐺'),
  ArabicLetter(letter: 'ر', name: 'راء', exampleWord: 'ريشة', emoji: '🪶'),
  ArabicLetter(letter: 'ز', name: 'زاي', exampleWord: 'زرافة', emoji: '🦒'),
  ArabicLetter(letter: 'س', name: 'سين', exampleWord: 'سمكة', emoji: '🐟'),
  ArabicLetter(letter: 'ش', name: 'شين', exampleWord: 'شمس', emoji: '☀️'),
  ArabicLetter(letter: 'ص', name: 'صاد', exampleWord: 'صقر', emoji: '🦅'),
  ArabicLetter(letter: 'ض', name: 'ضاد', exampleWord: 'ضفدع', emoji: '🐸'),
  ArabicLetter(letter: 'ط', name: 'طاء', exampleWord: 'طائرة', emoji: '✈️'),
  ArabicLetter(letter: 'ظ', name: 'ظاء', exampleWord: 'ظرف', emoji: '✉️'),
  ArabicLetter(letter: 'ع', name: 'عين', exampleWord: 'عنب', emoji: '🍇'),
  ArabicLetter(letter: 'غ', name: 'غين', exampleWord: 'غزال', emoji: '🦌'),
  ArabicLetter(letter: 'ف', name: 'فاء', exampleWord: 'فيل', emoji: '🐘'),
  ArabicLetter(letter: 'ق', name: 'قاف', exampleWord: 'قمر', emoji: '🌙'),
  ArabicLetter(letter: 'ك', name: 'كاف', exampleWord: 'كتاب', emoji: '📚'),
  ArabicLetter(letter: 'ل', name: 'لام', exampleWord: 'ليمون', emoji: '🍋'),
  ArabicLetter(letter: 'م', name: 'ميم', exampleWord: 'موز', emoji: '🍌'),
  ArabicLetter(letter: 'ن', name: 'نون', exampleWord: 'نحلة', emoji: '🐝'),
  ArabicLetter(letter: 'ه', name: 'هاء', exampleWord: 'هدهد', emoji: '🐦'),
  ArabicLetter(letter: 'و', name: 'واو', exampleWord: 'وردة', emoji: '🌹'),
  ArabicLetter(letter: 'ي', name: 'ياء', exampleWord: 'يد', emoji: '✋'),
];
