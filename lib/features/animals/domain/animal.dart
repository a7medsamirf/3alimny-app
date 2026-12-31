/// الحيوانات — منقولة من علّمني (src/data/curriculum.js).
///
/// صوت اسم الحيوان دايمًا موجود. صوت الحيوان نفسه بيظهر بس لو فيه ملف مسجّل
/// (المصدر: `animals/sounds/sound-<slug>`).
library;

/// حيوان واحد: اسمه وإيموجي وبيته (مزرعة أو برية) وأصواته.
class Animal {
  const Animal({
    required this.slug,
    required this.name,
    required this.emoji,
    required this.home,
    required this.audio,
    this.sound,
  });

  final String slug;
  final String name;
  final String emoji;

  /// `farm` أو `wild`.
  final String home;

  /// صوت اسم الحيوان داخل assets/audio.
  final String audio;

  /// صوت الحيوان نفسه (اختياري).
  final String? sound;

  /// هل الحيوان من حيوانات المزرعة؟
  bool get isFarm => home == 'farm';
}

/// اثنان وعشرون حيوانًا: ١١ مزرعة و١١ برية.
const List<Animal> animals = <Animal>[
  Animal(slug: 'cow', name: 'بقرة', emoji: '🐄', home: 'farm', audio: 'animals/animal-01', sound: 'animals/sounds/sound-cow'),
  Animal(slug: 'horse', name: 'حصان', emoji: '🐴', home: 'farm', audio: 'animals/animal-02', sound: 'animals/sounds/sound-horse'),
  Animal(slug: 'sheep', name: 'خروف', emoji: '🐑', home: 'farm', audio: 'animals/animal-03', sound: 'animals/sounds/sound-sheep'),
  Animal(slug: 'goat', name: 'ماعز', emoji: '🐐', home: 'farm', audio: 'animals/animal-04', sound: 'animals/sounds/sound-goat'),
  Animal(slug: 'chicken', name: 'دجاجة', emoji: '🐔', home: 'farm', audio: 'animals/animal-05', sound: 'animals/sounds/sound-chicken'),
  Animal(slug: 'rooster', name: 'ديك', emoji: '🐓', home: 'farm', audio: 'animals/animal-06', sound: 'animals/sounds/sound-rooster'),
  Animal(slug: 'duck', name: 'بطة', emoji: '🦆', home: 'farm', audio: 'animals/animal-07', sound: 'animals/sounds/sound-duck'),
  Animal(slug: 'dog', name: 'كلب', emoji: '🐕', home: 'farm', audio: 'animals/animal-08', sound: 'animals/sounds/sound-dog'),
  Animal(slug: 'cat', name: 'قطة', emoji: '🐈', home: 'farm', audio: 'animals/animal-09', sound: 'animals/sounds/sound-cat'),
  Animal(slug: 'rabbit', name: 'أرنب', emoji: '🐇', home: 'farm', audio: 'animals/animal-10', sound: 'animals/sounds/sound-rabbit'),
  Animal(slug: 'donkey', name: 'حمار', emoji: '🐎', home: 'farm', audio: 'animals/animal-11', sound: 'animals/sounds/sound-donkey'),
  Animal(slug: 'lion', name: 'أسد', emoji: '🦁', home: 'wild', audio: 'animals/animal-12'),
  Animal(slug: 'elephant', name: 'فيل', emoji: '🐘', home: 'wild', audio: 'animals/animal-13', sound: 'animals/sounds/sound-elephant'),
  Animal(slug: 'giraffe', name: 'زرافة', emoji: '🦒', home: 'wild', audio: 'animals/animal-14'),
  Animal(slug: 'monkey', name: 'قرد', emoji: '🐒', home: 'wild', audio: 'animals/animal-15'),
  Animal(slug: 'bear', name: 'دب', emoji: '🐻', home: 'wild', audio: 'animals/animal-16', sound: 'animals/sounds/sound-bear'),
  Animal(slug: 'crocodile', name: 'تمساح', emoji: '🐊', home: 'wild', audio: 'animals/animal-17', sound: 'animals/sounds/sound-crocodile'),
  Animal(slug: 'snake', name: 'ثعبان', emoji: '🐍', home: 'wild', audio: 'animals/animal-18', sound: 'animals/sounds/sound-snake'),
  Animal(slug: 'turtle', name: 'سلحفاة', emoji: '🐢', home: 'wild', audio: 'animals/animal-19'),
  Animal(slug: 'frog', name: 'ضفدع', emoji: '🐸', home: 'wild', audio: 'animals/animal-20', sound: 'animals/sounds/sound-frog'),
  Animal(slug: 'owl', name: 'بومة', emoji: '🦉', home: 'wild', audio: 'animals/animal-21', sound: 'animals/sounds/sound-owl'),
  Animal(slug: 'fox', name: 'ثعلب', emoji: '🦊', home: 'wild', audio: 'animals/animal-22', sound: 'animals/sounds/sound-fox'),
];
