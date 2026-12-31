/// محتوى مسار العربي الكامل — منقول حرفيًا من علّمني (src/data/curriculum.js).
///
/// أسماء ملفات الصوت مربوطة بالحرف نفسه (letter-alif، letter-sin …) مش برقم
/// مكانه في القائمة، فأي إعادة ترتيب للقائمة ما تبدّلش الصوت اللي الطفل بيسمعه.
library;

/// حرف عربي مع اسمه وصوته وكلمة مثال.
class ArabicLetter {
  const ArabicLetter({
    required this.id,
    required this.letter,
    required this.name,
    required this.sound,
    required this.word,
    required this.emoji,
    required this.audio,
    required this.wordAudio,
  });

  /// رقم الحرف في الترتيب الأبجدي (١–٢٨).
  final int id;

  /// الحرف نفسه.
  final String letter;

  /// اسم الحرف كما يُنطق.
  final String name;

  /// صوت الحرف بالفتحة.
  final String sound;

  /// كلمة تبدأ بالحرف.
  final String word;

  /// رمز تعبيري يمثل الكلمة.
  final String emoji;

  /// اسم ملف صوت اسم الحرف داخل assets/audio.
  final String audio;

  /// اسم ملف صوت الكلمة داخل assets/audio.
  final String wordAudio;
}

/// الحروف الثمانية والعشرون بالترتيب الأبجدي.
const List<ArabicLetter> arabicLetters = <ArabicLetter>[
  ArabicLetter(id: 1, letter: 'أ', name: 'أَلِف', sound: 'أَ', word: 'أَسَد', emoji: '🦁', audio: 'letter-alif', wordAudio: 'word-alif'),
  ArabicLetter(id: 2, letter: 'ب', name: 'بَاء', sound: 'بَ', word: 'بَطَّة', emoji: '🦆', audio: 'letter-ba', wordAudio: 'word-ba'),
  ArabicLetter(id: 3, letter: 'ت', name: 'تَاء', sound: 'تَ', word: 'تُفَّاحَة', emoji: '🍎', audio: 'letter-ta', wordAudio: 'word-ta'),
  ArabicLetter(id: 4, letter: 'ث', name: 'ثَاء', sound: 'ثَ', word: 'ثَعْلَب', emoji: '🦊', audio: 'letter-tha', wordAudio: 'word-tha'),
  ArabicLetter(id: 5, letter: 'ج', name: 'جِيم', sound: 'جَ', word: 'جَمَل', emoji: '🐪', audio: 'letter-jim', wordAudio: 'word-jim'),
  ArabicLetter(id: 6, letter: 'ح', name: 'حَاء', sound: 'حَ', word: 'حُصَان', emoji: '🐴', audio: 'letter-ha', wordAudio: 'word-ha'),
  ArabicLetter(id: 7, letter: 'خ', name: 'خَاء', sound: 'خَ', word: 'خَرُوف', emoji: '🐑', audio: 'letter-kha', wordAudio: 'word-kha'),
  ArabicLetter(id: 8, letter: 'د', name: 'دَال', sound: 'دَ', word: 'دَجَاجَة', emoji: '🐔', audio: 'letter-dal', wordAudio: 'word-dal'),
  ArabicLetter(id: 9, letter: 'ذ', name: 'ذَال', sound: 'ذَ', word: 'ذُرَة', emoji: '🌽', audio: 'letter-dhal', wordAudio: 'word-dhal'),
  ArabicLetter(id: 10, letter: 'ر', name: 'رَاء', sound: 'رَ', word: 'رِيشَة', emoji: '🪶', audio: 'letter-ra', wordAudio: 'word-ra'),
  ArabicLetter(id: 11, letter: 'ز', name: 'زَاي', sound: 'زَ', word: 'زَرَافَة', emoji: '🦒', audio: 'letter-zay', wordAudio: 'word-zay'),
  ArabicLetter(id: 12, letter: 'س', name: 'سِين', sound: 'سَ', word: 'سَمَكَة', emoji: '🐟', audio: 'letter-sin', wordAudio: 'word-sin'),
  ArabicLetter(id: 13, letter: 'ش', name: 'شِين', sound: 'شَ', word: 'شَمْس', emoji: '☀️', audio: 'letter-shin', wordAudio: 'word-shin'),
  ArabicLetter(id: 14, letter: 'ص', name: 'صَاد', sound: 'صَ', word: 'صَقْر', emoji: '🦅', audio: 'letter-sad', wordAudio: 'word-sad'),
  ArabicLetter(id: 15, letter: 'ض', name: 'ضَاد', sound: 'ضَ', word: 'ضِفْدَع', emoji: '🐸', audio: 'letter-dad', wordAudio: 'word-dad'),
  ArabicLetter(id: 16, letter: 'ط', name: 'طَاء', sound: 'طَ', word: 'طَيَّارَة', emoji: '✈️', audio: 'letter-tah', wordAudio: 'word-tah'),
  ArabicLetter(id: 17, letter: 'ظ', name: 'ظَاء', sound: 'ظَ', word: 'ظَرْف', emoji: '✉️', audio: 'letter-zah', wordAudio: 'word-zah'),
  ArabicLetter(id: 18, letter: 'ع', name: 'عَيْن', sound: 'عَ', word: 'عِنَب', emoji: '🍇', audio: 'letter-ayn', wordAudio: 'word-ayn'),
  ArabicLetter(id: 19, letter: 'غ', name: 'غَيْن', sound: 'غَ', word: 'غَزَالَة', emoji: '🦌', audio: 'letter-ghayn', wordAudio: 'word-ghayn'),
  ArabicLetter(id: 20, letter: 'ف', name: 'فَاء', sound: 'فَ', word: 'فِيل', emoji: '🐘', audio: 'letter-fa', wordAudio: 'word-fa'),
  ArabicLetter(id: 21, letter: 'ق', name: 'قَاف', sound: 'قَ', word: 'قَمَر', emoji: '🌙', audio: 'letter-qaf', wordAudio: 'word-qaf'),
  ArabicLetter(id: 22, letter: 'ك', name: 'كَاف', sound: 'كَ', word: 'كِتَاب', emoji: '📖', audio: 'letter-kaf', wordAudio: 'word-kaf'),
  ArabicLetter(id: 23, letter: 'ل', name: 'لَام', sound: 'لَ', word: 'لَيْمُون', emoji: '🍋', audio: 'letter-lam', wordAudio: 'word-lam'),
  ArabicLetter(id: 24, letter: 'م', name: 'مِيم', sound: 'مَ', word: 'مَوْز', emoji: '🍌', audio: 'letter-mim', wordAudio: 'word-mim'),
  ArabicLetter(id: 25, letter: 'ن', name: 'نُون', sound: 'نَ', word: 'نَحْلَة', emoji: '🐝', audio: 'letter-nun', wordAudio: 'word-nun'),
  ArabicLetter(id: 26, letter: 'ه', name: 'هَاء', sound: 'هَ', word: 'هُدْهُد', emoji: '🐦', audio: 'letter-haa', wordAudio: 'word-haa'),
  ArabicLetter(id: 27, letter: 'و', name: 'وَاو', sound: 'وَ', word: 'وَرْدَة', emoji: '🌹', audio: 'letter-waw', wordAudio: 'word-waw'),
  ArabicLetter(id: 28, letter: 'ي', name: 'يَاء', sound: 'يَ', word: 'يَد', emoji: '✋', audio: 'letter-ya', wordAudio: 'word-ya'),
];

/// رقم عربي مع كلمته (بالعامية المصرية زي المنهج).
class ArabicNumber {
  const ArabicNumber({
    required this.value,
    required this.word,
    required this.audio,
  });

  final int value;
  final String word;
  final String audio;
}

/// الأرقام من صفر لعشرين.
const List<ArabicNumber> arabicNumbers = <ArabicNumber>[
  ArabicNumber(value: 0, word: 'صِفْر', audio: 'num-00'),
  ArabicNumber(value: 1, word: 'وَاحِد', audio: 'num-01'),
  ArabicNumber(value: 2, word: 'اتنين', audio: 'num-02'),
  ArabicNumber(value: 3, word: 'تلاتة', audio: 'num-03'),
  ArabicNumber(value: 4, word: 'أربعة', audio: 'num-04'),
  ArabicNumber(value: 5, word: 'خمسة', audio: 'num-05'),
  ArabicNumber(value: 6, word: 'ستة', audio: 'num-06'),
  ArabicNumber(value: 7, word: 'سبعة', audio: 'num-07'),
  ArabicNumber(value: 8, word: 'تمانية', audio: 'num-08'),
  ArabicNumber(value: 9, word: 'تسعة', audio: 'num-09'),
  ArabicNumber(value: 10, word: 'عشرة', audio: 'num-10'),
  ArabicNumber(value: 11, word: 'حداشر', audio: 'num-11'),
  ArabicNumber(value: 12, word: 'اتناشر', audio: 'num-12'),
  ArabicNumber(value: 13, word: 'تلتاشر', audio: 'num-13'),
  ArabicNumber(value: 14, word: 'أربعتاشر', audio: 'num-14'),
  ArabicNumber(value: 15, word: 'خمستاشر', audio: 'num-15'),
  ArabicNumber(value: 16, word: 'ستاشر', audio: 'num-16'),
  ArabicNumber(value: 17, word: 'سبعتاشر', audio: 'num-17'),
  ArabicNumber(value: 18, word: 'تمنتاشر', audio: 'num-18'),
  ArabicNumber(value: 19, word: 'تسعتاشر', audio: 'num-19'),
  ArabicNumber(value: 20, word: 'عشرين', audio: 'num-20'),
];

/// حرف مد: الحرف مع شكله بالألف والواو والياء.
class MaddItem {
  const MaddItem({
    required this.id,
    required this.letter,
    required this.forms,
    required this.audio,
  });

  final int id;
  final String letter;
  final List<String> forms;
  final String audio;
}

/// المدود الستة.
const List<MaddItem> maddItems = <MaddItem>[
  MaddItem(id: 1, letter: 'ب', forms: <String>['بَا', 'بُو', 'بِي'], audio: 'madd-01'),
  MaddItem(id: 2, letter: 'م', forms: <String>['مَا', 'مُو', 'مِي'], audio: 'madd-02'),
  MaddItem(id: 3, letter: 'ح', forms: <String>['حَا', 'حُو', 'حِي'], audio: 'madd-03'),
  MaddItem(id: 4, letter: 'ج', forms: <String>['جَا', 'جُو', 'جِي'], audio: 'madd-04'),
  MaddItem(id: 5, letter: 'د', forms: <String>['دَا', 'دُو', 'دِي'], audio: 'madd-05'),
  MaddItem(id: 6, letter: 'ل', forms: <String>['لَا', 'لُو', 'لِي'], audio: 'madd-06'),
];

/// رموز العدّ اللي بتظهر في شاشة الرقم.
const List<String> countEmojis = <String>[
  '🍎', '⭐', '🐟', '🌹', '🍌', '🚗', '🐝', '🎈',
];
