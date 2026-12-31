/// محتوى مسار الإنجليزي — منقول من علّمني (src/data/english.js).
///
/// كل حرف ليه: الشكل الكبير والصغير، اسمه، صوته (phonics)، كلمة تبدأ بيه
/// ومعناها وطريقة نطقها، وإيموجي الصورة. أسماء ملفات الصوت مربوطة بالحرف نفسه
/// (en/letter-a) مش بترتيبه.
library;

/// حرف إنجليزي بكل بياناته.
class EnglishLetter {
  const EnglishLetter({
    required this.id,
    required this.upper,
    required this.lower,
    required this.name,
    required this.nameAr,
    required this.sound,
    required this.soundAr,
    required this.word,
    required this.wordAr,
    required this.pron,
    required this.emoji,
    required this.audio,
    required this.nameAudio,
    required this.soundAudio,
    required this.wordAudio,
  });

  final int id;
  final String upper;
  final String lower;
  final String name;
  final String nameAr;
  final String sound;
  final String soundAr;
  final String word;
  final String wordAr;
  final String pron;
  final String emoji;
  final String audio;
  final String nameAudio;
  final String soundAudio;
  final String wordAudio;
}

/// الحروف الإنجليزية الستة والعشرون.
const List<EnglishLetter> englishLetters = <EnglishLetter>[
  EnglishLetter(id: 1, upper: 'A', lower: 'a', name: 'ay', nameAr: 'إيه', sound: 'ah', soundAr: 'آ', word: 'Apple', wordAr: 'تفاحة', pron: 'آبل', emoji: '🍎', audio: 'en/letter-a', nameAudio: 'en/name-a', soundAudio: 'en/sound-a', wordAudio: 'en/word-a'),
  EnglishLetter(id: 2, upper: 'B', lower: 'b', name: 'bee', nameAr: 'بي', sound: 'buh', soundAr: 'بَ', word: 'Ball', wordAr: 'كورة', pron: 'بول', emoji: '⚽', audio: 'en/letter-b', nameAudio: 'en/name-b', soundAudio: 'en/sound-b', wordAudio: 'en/word-b'),
  EnglishLetter(id: 3, upper: 'C', lower: 'c', name: 'see', nameAr: 'سي', sound: 'kuh', soundAr: 'كَ', word: 'Cat', wordAr: 'قطة', pron: 'كات', emoji: '🐱', audio: 'en/letter-c', nameAudio: 'en/name-c', soundAudio: 'en/sound-c', wordAudio: 'en/word-c'),
  EnglishLetter(id: 4, upper: 'D', lower: 'd', name: 'dee', nameAr: 'دي', sound: 'duh', soundAr: 'دَ', word: 'Dog', wordAr: 'كلب', pron: 'دوج', emoji: '🐶', audio: 'en/letter-d', nameAudio: 'en/name-d', soundAudio: 'en/sound-d', wordAudio: 'en/word-d'),
  EnglishLetter(id: 5, upper: 'E', lower: 'e', name: 'ee', nameAr: 'إي', sound: 'eh', soundAr: 'إِ', word: 'Egg', wordAr: 'بيضة', pron: 'إيج', emoji: '🥚', audio: 'en/letter-e', nameAudio: 'en/name-e', soundAudio: 'en/sound-e', wordAudio: 'en/word-e'),
  EnglishLetter(id: 6, upper: 'F', lower: 'f', name: 'ef', nameAr: 'إف', sound: 'fff', soundAr: 'فِ', word: 'Fish', wordAr: 'سمكة', pron: 'فيش', emoji: '🐟', audio: 'en/letter-f', nameAudio: 'en/name-f', soundAudio: 'en/sound-f', wordAudio: 'en/word-f'),
  EnglishLetter(id: 7, upper: 'G', lower: 'g', name: 'jee', nameAr: 'جي', sound: 'guh', soundAr: 'جَ', word: 'Grapes', wordAr: 'عنب', pron: 'جريبس', emoji: '🍇', audio: 'en/letter-g', nameAudio: 'en/name-g', soundAudio: 'en/sound-g', wordAudio: 'en/word-g'),
  EnglishLetter(id: 8, upper: 'H', lower: 'h', name: 'aitch', nameAr: 'إيتش', sound: 'huh', soundAr: 'هَ', word: 'Hat', wordAr: 'قبعة', pron: 'هات', emoji: '🎩', audio: 'en/letter-h', nameAudio: 'en/name-h', soundAudio: 'en/sound-h', wordAudio: 'en/word-h'),
  EnglishLetter(id: 9, upper: 'I', lower: 'i', name: 'eye', nameAr: 'آي', sound: 'ih', soundAr: 'إِ', word: 'Ice cream', wordAr: 'آيس كريم', pron: 'آيس كريم', emoji: '🍦', audio: 'en/letter-i', nameAudio: 'en/name-i', soundAudio: 'en/sound-i', wordAudio: 'en/word-i'),
  EnglishLetter(id: 10, upper: 'J', lower: 'j', name: 'jay', nameAr: 'جيه', sound: 'juh', soundAr: 'جِ', word: 'Juice', wordAr: 'عصير', pron: 'جوس', emoji: '🧃', audio: 'en/letter-j', nameAudio: 'en/name-j', soundAudio: 'en/sound-j', wordAudio: 'en/word-j'),
  EnglishLetter(id: 11, upper: 'K', lower: 'k', name: 'kay', nameAr: 'كيه', sound: 'kuh', soundAr: 'كَ', word: 'Key', wordAr: 'مفتاح', pron: 'كي', emoji: '🔑', audio: 'en/letter-k', nameAudio: 'en/name-k', soundAudio: 'en/sound-k', wordAudio: 'en/word-k'),
  EnglishLetter(id: 12, upper: 'L', lower: 'l', name: 'el', nameAr: 'إل', sound: 'lll', soundAr: 'لِ', word: 'Lion', wordAr: 'أسد', pron: 'لايون', emoji: '🦁', audio: 'en/letter-l', nameAudio: 'en/name-l', soundAudio: 'en/sound-l', wordAudio: 'en/word-l'),
  EnglishLetter(id: 13, upper: 'M', lower: 'm', name: 'em', nameAr: 'إم', sound: 'mmm', soundAr: 'مِ', word: 'Moon', wordAr: 'قمر', pron: 'مون', emoji: '🌙', audio: 'en/letter-m', nameAudio: 'en/name-m', soundAudio: 'en/sound-m', wordAudio: 'en/word-m'),
  EnglishLetter(id: 14, upper: 'N', lower: 'n', name: 'en', nameAr: 'إن', sound: 'nnn', soundAr: 'نِ', word: 'Nose', wordAr: 'مناخير', pron: 'نوز', emoji: '👃', audio: 'en/letter-n', nameAudio: 'en/name-n', soundAudio: 'en/sound-n', wordAudio: 'en/word-n'),
  EnglishLetter(id: 15, upper: 'O', lower: 'o', name: 'oh', nameAr: 'أو', sound: 'oh', soundAr: 'أو', word: 'Orange', wordAr: 'برتقانة', pron: 'أورنج', emoji: '🍊', audio: 'en/letter-o', nameAudio: 'en/name-o', soundAudio: 'en/sound-o', wordAudio: 'en/word-o'),
  EnglishLetter(id: 16, upper: 'P', lower: 'p', name: 'pee', nameAr: 'بي', sound: 'puh', soundAr: 'پَ', word: 'Pizza', wordAr: 'بيتزا', pron: 'بيتزا', emoji: '🍕', audio: 'en/letter-p', nameAudio: 'en/name-p', soundAudio: 'en/sound-p', wordAudio: 'en/word-p'),
  EnglishLetter(id: 17, upper: 'Q', lower: 'q', name: 'kyoo', nameAr: 'كيو', sound: 'kwuh', soundAr: 'كْوُه', word: 'Queen', wordAr: 'ملكة', pron: 'كوين', emoji: '👑', audio: 'en/letter-q', nameAudio: 'en/name-q', soundAudio: 'en/sound-q', wordAudio: 'en/word-q'),
  EnglishLetter(id: 18, upper: 'R', lower: 'r', name: 'ar', nameAr: 'آر', sound: 'rrr', soundAr: 'رِ', word: 'Rabbit', wordAr: 'أرنب', pron: 'رابِت', emoji: '🐰', audio: 'en/letter-r', nameAudio: 'en/name-r', soundAudio: 'en/sound-r', wordAudio: 'en/word-r'),
  EnglishLetter(id: 19, upper: 'S', lower: 's', name: 'ess', nameAr: 'إس', sound: 'sss', soundAr: 'سِ', word: 'Sun', wordAr: 'شمس', pron: 'صَن', emoji: '☀️', audio: 'en/letter-s', nameAudio: 'en/name-s', soundAudio: 'en/sound-s', wordAudio: 'en/word-s'),
  EnglishLetter(id: 20, upper: 'T', lower: 't', name: 'tee', nameAr: 'تي', sound: 'tuh', soundAr: 'تَ', word: 'Tree', wordAr: 'شجرة', pron: 'تري', emoji: '🌳', audio: 'en/letter-t', nameAudio: 'en/name-t', soundAudio: 'en/sound-t', wordAudio: 'en/word-t'),
  EnglishLetter(id: 21, upper: 'U', lower: 'u', name: 'you', nameAr: 'يو', sound: 'uh', soundAr: 'أَ', word: 'Umbrella', wordAr: 'شمسية', pron: 'أمبريلا', emoji: '☂️', audio: 'en/letter-u', nameAudio: 'en/name-u', soundAudio: 'en/sound-u', wordAudio: 'en/word-u'),
  EnglishLetter(id: 22, upper: 'V', lower: 'v', name: 'vee', nameAr: 'ڤي', sound: 'vvv', soundAr: 'ڤِ', word: 'Van', wordAr: 'عربية', pron: 'ڤان', emoji: '🚐', audio: 'en/letter-v', nameAudio: 'en/name-v', soundAudio: 'en/sound-v', wordAudio: 'en/word-v'),
  EnglishLetter(id: 23, upper: 'W', lower: 'w', name: 'double you', nameAr: 'دابل يو', sound: 'wuh', soundAr: 'وُه', word: 'Watermelon', wordAr: 'بطيخ', pron: 'ووتر ميلون', emoji: '🍉', audio: 'en/letter-w', nameAudio: 'en/name-w', soundAudio: 'en/sound-w', wordAudio: 'en/word-w'),
  EnglishLetter(id: 24, upper: 'X', lower: 'x', name: 'ex', nameAr: 'إكس', sound: 'ks', soundAr: 'كس', word: 'Box', wordAr: 'صندوق', pron: 'بوكس', emoji: '📦', audio: 'en/letter-x', nameAudio: 'en/name-x', soundAudio: 'en/sound-x', wordAudio: 'en/word-x'),
  EnglishLetter(id: 25, upper: 'Y', lower: 'y', name: 'why', nameAr: 'واي', sound: 'yuh', soundAr: 'يَ', word: 'Yo-yo', wordAr: 'يويو', pron: 'يو يو', emoji: '🪀', audio: 'en/letter-y', nameAudio: 'en/name-y', soundAudio: 'en/sound-y', wordAudio: 'en/word-y'),
  EnglishLetter(id: 26, upper: 'Z', lower: 'z', name: 'zee', nameAr: 'زي', sound: 'zzz', soundAr: 'زِ', word: 'Zebra', wordAr: 'حمار وحشي', pron: 'زيبرا', emoji: '🦓', audio: 'en/letter-z', nameAudio: 'en/name-z', soundAudio: 'en/sound-z', wordAudio: 'en/word-z'),
];

/// رقم إنجليزي مع كلمته ومعناها.
class EnglishNumber {
  const EnglishNumber({
    required this.value,
    required this.word,
    required this.wordAr,
    required this.audio,
  });

  final int value;
  final String word;
  final String wordAr;
  final String audio;
}

/// الأرقام من واحد لعشرين.
const List<EnglishNumber> englishNumbers = <EnglishNumber>[
  EnglishNumber(value: 1, word: 'One', wordAr: 'واحد', audio: 'en/num-01'),
  EnglishNumber(value: 2, word: 'Two', wordAr: 'اتنين', audio: 'en/num-02'),
  EnglishNumber(value: 3, word: 'Three', wordAr: 'تلاتة', audio: 'en/num-03'),
  EnglishNumber(value: 4, word: 'Four', wordAr: 'أربعة', audio: 'en/num-04'),
  EnglishNumber(value: 5, word: 'Five', wordAr: 'خمسة', audio: 'en/num-05'),
  EnglishNumber(value: 6, word: 'Six', wordAr: 'ستة', audio: 'en/num-06'),
  EnglishNumber(value: 7, word: 'Seven', wordAr: 'سبعة', audio: 'en/num-07'),
  EnglishNumber(value: 8, word: 'Eight', wordAr: 'تمانية', audio: 'en/num-08'),
  EnglishNumber(value: 9, word: 'Nine', wordAr: 'تسعة', audio: 'en/num-09'),
  EnglishNumber(value: 10, word: 'Ten', wordAr: 'عشرة', audio: 'en/num-10'),
  EnglishNumber(value: 11, word: 'Eleven', wordAr: 'حداشر', audio: 'en/num-11'),
  EnglishNumber(value: 12, word: 'Twelve', wordAr: 'اتناشر', audio: 'en/num-12'),
  EnglishNumber(value: 13, word: 'Thirteen', wordAr: 'تلتاشر', audio: 'en/num-13'),
  EnglishNumber(value: 14, word: 'Fourteen', wordAr: 'أربعتاشر', audio: 'en/num-14'),
  EnglishNumber(value: 15, word: 'Fifteen', wordAr: 'خمستاشر', audio: 'en/num-15'),
  EnglishNumber(value: 16, word: 'Sixteen', wordAr: 'ستاشر', audio: 'en/num-16'),
  EnglishNumber(value: 17, word: 'Seventeen', wordAr: 'سبعتاشر', audio: 'en/num-17'),
  EnglishNumber(value: 18, word: 'Eighteen', wordAr: 'تمنتاشر', audio: 'en/num-18'),
  EnglishNumber(value: 19, word: 'Nineteen', wordAr: 'تسعتاشر', audio: 'en/num-19'),
  EnglishNumber(value: 20, word: 'Twenty', wordAr: 'عشرين', audio: 'en/num-20'),
];

/// كلمة إنجليزية بسيطة: الكلمة ومعناها وإيموجي وصوتها.
class EnglishWord {
  const EnglishWord({
    required this.en,
    required this.ar,
    required this.emoji,
    required this.audio,
    this.color,
  });

  final String en;
  final String ar;
  final String emoji;
  final String audio;

  /// لون الكلمة نفسها (لكلمات الألوان فقط)، عشان الكارت يعرض اللون فعلًا.
  final int? color;
}

/// مجموعة كلمات (ألوان، حيوانات، جسم، فاكهة وخضار).
class EnglishWordGroup {
  const EnglishWordGroup({
    required this.key,
    required this.title,
    required this.emoji,
    required this.color,
    required this.items,
  });

  final String key;
  final String title;
  final String emoji;
  final int color;
  final List<EnglishWord> items;
}

/// مجموعات الكلمات الأولى.
const List<EnglishWordGroup> englishWordGroups = <EnglishWordGroup>[
  EnglishWordGroup(key: 'colors', title: 'الألوان', emoji: '🎨', color: 0xFFFF6B6B, items: <EnglishWord>[
    EnglishWord(en: 'Red', ar: 'أحمر', emoji: '🔴', audio: 'en/words/color-red', color: 0xFFE23B3B),
    EnglishWord(en: 'Blue', ar: 'أزرق', emoji: '🔵', audio: 'en/words/color-blue', color: 0xFF2F6FE0),
    EnglishWord(en: 'Yellow', ar: 'أصفر', emoji: '🟡', audio: 'en/words/color-yellow', color: 0xFFF5C518),
    EnglishWord(en: 'Green', ar: 'أخضر', emoji: '🟢', audio: 'en/words/color-green', color: 0xFF21A55B),
    EnglishWord(en: 'Orange', ar: 'برتقالي', emoji: '🟠', audio: 'en/words/color-orange', color: 0xFFF08A24),
    EnglishWord(en: 'Purple', ar: 'بنفسجي', emoji: '🟣', audio: 'en/words/color-purple', color: 0xFF8B5CF6),
    EnglishWord(en: 'Pink', ar: 'وردي', emoji: '🌸', audio: 'en/words/color-pink', color: 0xFFF06BA8),
    EnglishWord(en: 'Brown', ar: 'بني', emoji: '🟤', audio: 'en/words/color-brown', color: 0xFF8B5A2B),
    EnglishWord(en: 'Black', ar: 'أسود', emoji: '⚫', audio: 'en/words/color-black', color: 0xFF14224A),
    EnglishWord(en: 'White', ar: 'أبيض', emoji: '⚪', audio: 'en/words/color-white', color: 0xFFFFFFFF),
  ]),
  EnglishWordGroup(key: 'animals', title: 'الحيوانات', emoji: '🦁', color: 0xFF17A97C, items: <EnglishWord>[
    EnglishWord(en: 'Cat', ar: 'قطة', emoji: '🐱', audio: 'en/words/animal-cat'),
    EnglishWord(en: 'Dog', ar: 'كلب', emoji: '🐶', audio: 'en/words/animal-dog'),
    EnglishWord(en: 'Cow', ar: 'بقرة', emoji: '🐄', audio: 'en/words/animal-cow'),
    EnglishWord(en: 'Horse', ar: 'حصان', emoji: '🐴', audio: 'en/words/animal-horse'),
    EnglishWord(en: 'Sheep', ar: 'خروف', emoji: '🐑', audio: 'en/words/animal-sheep'),
    EnglishWord(en: 'Duck', ar: 'بطة', emoji: '🦆', audio: 'en/words/animal-duck'),
    EnglishWord(en: 'Lion', ar: 'أسد', emoji: '🦁', audio: 'en/words/animal-lion'),
    EnglishWord(en: 'Elephant', ar: 'فيل', emoji: '🐘', audio: 'en/words/animal-elephant'),
    EnglishWord(en: 'Monkey', ar: 'قرد', emoji: '🐒', audio: 'en/words/animal-monkey'),
    EnglishWord(en: 'Rabbit', ar: 'أرنب', emoji: '🐰', audio: 'en/words/animal-rabbit'),
    EnglishWord(en: 'Fish', ar: 'سمكة', emoji: '🐟', audio: 'en/words/animal-fish'),
    EnglishWord(en: 'Bird', ar: 'عصفورة', emoji: '🐦', audio: 'en/words/animal-bird'),
  ]),
  EnglishWordGroup(key: 'body', title: 'جسم الإنسان', emoji: '🧒', color: 0xFFFF9E3D, items: <EnglishWord>[
    EnglishWord(en: 'Head', ar: 'راس', emoji: '🙂', audio: 'en/words/body-head'),
    EnglishWord(en: 'Eye', ar: 'عين', emoji: '👁️', audio: 'en/words/body-eye'),
    EnglishWord(en: 'Ear', ar: 'ودن', emoji: '👂', audio: 'en/words/body-ear'),
    EnglishWord(en: 'Nose', ar: 'مناخير', emoji: '👃', audio: 'en/words/body-nose'),
    EnglishWord(en: 'Mouth', ar: 'بق', emoji: '👄', audio: 'en/words/body-mouth'),
    EnglishWord(en: 'Hand', ar: 'إيد', emoji: '✋', audio: 'en/words/body-hand'),
    EnglishWord(en: 'Foot', ar: 'رِجل', emoji: '🦶', audio: 'en/words/body-foot'),
    EnglishWord(en: 'Hair', ar: 'شعر', emoji: '💇', audio: 'en/words/body-hair'),
    EnglishWord(en: 'Teeth', ar: 'سنان', emoji: '🦷', audio: 'en/words/body-teeth'),
    EnglishWord(en: 'Arm', ar: 'دراع', emoji: '💪', audio: 'en/words/body-arm'),
    EnglishWord(en: 'Leg', ar: 'ساق', emoji: '🦵', audio: 'en/words/body-leg'),
    EnglishWord(en: 'Face', ar: 'وش', emoji: '😊', audio: 'en/words/body-face'),
  ]),
  EnglishWordGroup(key: 'fruits', title: 'فاكهة وخضار', emoji: '🍎', color: 0xFFB4A4EE, items: <EnglishWord>[
    EnglishWord(en: 'Apple', ar: 'تفاحة', emoji: '🍎', audio: 'en/words/fruit-apple'),
    EnglishWord(en: 'Banana', ar: 'موزة', emoji: '🍌', audio: 'en/words/fruit-banana'),
    EnglishWord(en: 'Orange', ar: 'برتقانة', emoji: '🍊', audio: 'en/words/fruit-orange'),
    EnglishWord(en: 'Grapes', ar: 'عنب', emoji: '🍇', audio: 'en/words/fruit-grapes'),
    EnglishWord(en: 'Watermelon', ar: 'بطيخ', emoji: '🍉', audio: 'en/words/fruit-watermelon'),
    EnglishWord(en: 'Strawberry', ar: 'فراولة', emoji: '🍓', audio: 'en/words/fruit-strawberry'),
    EnglishWord(en: 'Mango', ar: 'مانجا', emoji: '🥭', audio: 'en/words/fruit-mango'),
    EnglishWord(en: 'Lemon', ar: 'ليمون', emoji: '🍋', audio: 'en/words/fruit-lemon'),
    EnglishWord(en: 'Carrot', ar: 'جزر', emoji: '🥕', audio: 'en/words/veg-carrot'),
    EnglishWord(en: 'Tomato', ar: 'طماطم', emoji: '🍅', audio: 'en/words/veg-tomato'),
    EnglishWord(en: 'Potato', ar: 'بطاطس', emoji: '🥔', audio: 'en/words/veg-potato'),
    EnglishWord(en: 'Onion', ar: 'بصل', emoji: '🧅', audio: 'en/words/veg-onion'),
    EnglishWord(en: 'Cucumber', ar: 'خيار', emoji: '🥒', audio: 'en/words/veg-cucumber'),
    EnglishWord(en: 'Pepper', ar: 'فلفل', emoji: '🫑', audio: 'en/words/veg-pepper'),
    EnglishWord(en: 'Corn', ar: 'درة', emoji: '🌽', audio: 'en/words/veg-corn'),
    EnglishWord(en: 'Eggplant', ar: 'بتنجان', emoji: '🍆', audio: 'en/words/veg-eggplant'),
  ]),
];

/// عدد الكلمات الكلي في المسار.
int get englishWordsTotal =>
    englishWordGroups.fold(0, (int sum, EnglishWordGroup g) => sum + g.items.length);

/// لون كارت الحرف: خمس مجموعات، كل مجموعة ستة حروف.
int englishLetterTint(int id) {
  const List<int> tints = <int>[0xFFFF6B6B, 0xFF3E6FC4, 0xFF17A97C, 0xFFB4A4EE, 0xFFFF9E3D];
  final int index = ((id - 1) ~/ 6).clamp(0, tints.length - 1);
  return tints[index];
}
