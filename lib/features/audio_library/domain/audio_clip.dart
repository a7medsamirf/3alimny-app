/// مكتبة الصوت: كل مقطع مسجّل في التطبيق، متجمّع ومصنّف.
///
/// المصدر هو نفس بيانات المنهج (حروف، كلمات، أرقام، مدود، ألوان، حيوانات،
/// إنجليزي) + ملفات التشجيع والاحتفال والواجهة والموسيقى. كل مسار هنا موجود
/// فعلًا في `assets/audio`، والمكتبة بتتبني من البيانات مش من قائمة مكتوبة بإيد.
library;

import '../../animals/domain/animal.dart';
import '../../arabic_learning/domain/arabic_content.dart';
import '../../colors/domain/color_item.dart';
import '../../english_learning/domain/english_content.dart';

/// مقطع صوتي واحد.
class AudioClip {
  const AudioClip({
    required this.label,
    required this.clip,
    this.hint,
  });

  /// الاسم اللي بيتعرض لولي الأمر.
  final String label;

  /// المسار النسبي داخل assets/audio بدون امتداد، مثال: `letter-alif`.
  final String clip;

  /// سطر صغير تحت الاسم (النص الإنجليزي مثلًا).
  final String? hint;
}

/// مجموعة أصوات.
class AudioGroup {
  const AudioGroup({
    required this.key,
    required this.title,
    required this.emoji,
    required this.color,
    required this.clips,
  });

  final String key;
  final String title;
  final String emoji;

  /// لون المجموعة (ARGB) في الشرائح والعناوين.
  final int color;

  final List<AudioClip> clips;
}

/// أسماء أصوات الحيوانات اللي ليها ملف مسجّل فعلًا.
List<AudioClip> _animalSoundClips() => <AudioClip>[
      for (final Animal animal in animals)
        if (animal.sound != null)
          AudioClip(
            label: 'صوت ${animal.name}',
            clip: animal.sound!,
            hint: animal.emoji,
          ),
    ];

/// توجيهات مسار الإنجليزي (أصوات مسجّلة بالكامل).
const List<AudioClip> _englishUiClips = <AudioClip>[
  AudioClip(label: 'اسمع واختار', clip: 'en/ui/listen-choose'),
  AudioClip(label: 'اضغط على الحرف', clip: 'en/ui/tap-letter'),
  AudioClip(label: 'وصّل', clip: 'en/ui/connect'),
  AudioClip(label: 'ارسم الحرف', clip: 'en/ui/trace'),
  AudioClip(label: 'حاول تاني', clip: 'en/ui/try-again'),
  AudioClip(label: 'شاطر', clip: 'en/ui/good'),
  AudioClip(label: 'خلصت', clip: 'en/ui/finished'),
];

/// كل مجموعات المكتبة بالترتيب اللي بتظهر بيه.
List<AudioGroup> audioGroups() => <AudioGroup>[
      AudioGroup(
        key: 'ar-letters',
        title: 'حروف العربي',
        emoji: 'أ',
        color: 0xFFFFD233,
        clips: <AudioClip>[
          for (final ArabicLetter letter in arabicLetters)
            AudioClip(label: '${letter.letter} · ${letter.name}', clip: letter.audio),
        ],
      ),
      AudioGroup(
        key: 'ar-words',
        title: 'كلمات الحروف',
        emoji: '📖',
        color: 0xFFFF9E3D,
        clips: <AudioClip>[
          for (final ArabicLetter letter in arabicLetters)
            AudioClip(
              label: letter.word,
              clip: letter.wordAudio,
              hint: letter.emoji,
            ),
        ],
      ),
      AudioGroup(
        key: 'ar-numbers',
        title: 'أرقام العربي',
        emoji: '٣',
        color: 0xFF3E6FC4,
        clips: <AudioClip>[
          for (final ArabicNumber number in arabicNumbers)
            AudioClip(label: number.word, clip: number.audio),
        ],
      ),
      AudioGroup(
        key: 'ar-madd',
        title: 'المدود',
        emoji: '🎵',
        color: 0xFFB4A4EE,
        clips: <AudioClip>[
          for (final MaddItem madd in maddItems)
            AudioClip(label: madd.forms.join(' · '), clip: madd.audio),
        ],
      ),
      AudioGroup(
        key: 'colors',
        title: 'الألوان',
        emoji: '🎨',
        color: 0xFF17A97C,
        clips: <AudioClip>[
          for (final ColorItem color in appColors)
            AudioClip(label: color.name, clip: color.audio),
        ],
      ),
      AudioGroup(
        key: 'animals',
        title: 'أسماء الحيوانات',
        emoji: '🦁',
        color: 0xFFFF6B6B,
        clips: <AudioClip>[
          for (final Animal animal in animals)
            AudioClip(label: animal.name, clip: animal.audio, hint: animal.emoji),
        ],
      ),
      AudioGroup(
        key: 'animal-sounds',
        title: 'أصوات الحيوانات',
        emoji: '🔉',
        color: 0xFF8B5CF6,
        clips: _animalSoundClips(),
      ),
      AudioGroup(
        key: 'en-letters',
        title: 'حروف الإنجليزي',
        emoji: 'A',
        color: 0xFF3E6FC4,
        clips: <AudioClip>[
          for (final EnglishLetter letter in englishLetters) ...<AudioClip>[
            AudioClip(label: 'الحرف ${letter.upper}', clip: letter.audio),
            AudioClip(
              label: 'اسم الحرف ${letter.upper}',
              clip: letter.nameAudio,
              hint: letter.name,
            ),
            AudioClip(
              label: 'صوت الحرف ${letter.upper}',
              clip: letter.soundAudio,
              hint: letter.sound,
            ),
          ],
        ],
      ),
      AudioGroup(
        key: 'en-words',
        title: 'كلمات الإنجليزي',
        emoji: '🔤',
        color: 0xFFFF9E3D,
        clips: <AudioClip>[
          for (final EnglishLetter letter in englishLetters)
            AudioClip(
              label: letter.word,
              clip: letter.wordAudio,
              hint: '${letter.wordAr} ${letter.emoji}',
            ),
          for (final EnglishWordGroup group in englishWordGroups)
            for (final EnglishWord word in group.items)
              AudioClip(
                label: word.en,
                clip: word.audio,
                hint: '${word.ar} ${word.emoji}',
              ),
        ],
      ),
      AudioGroup(
        key: 'en-numbers',
        title: 'أرقام الإنجليزي',
        emoji: '1',
        color: 0xFF17A97C,
        clips: <AudioClip>[
          for (final EnglishNumber number in englishNumbers)
            AudioClip(
              label: number.word,
              clip: number.audio,
              hint: number.wordAr,
            ),
        ],
      ),
      AudioGroup(
        key: 'en-ui',
        title: 'توجيهات الإنجليزي',
        emoji: '🧭',
        color: 0xFFB4A4EE,
        clips: _englishUiClips,
      ),
      AudioGroup(
        key: 'feedback',
        title: 'تشجيع وتصحيح',
        emoji: '👏',
        color: 0xFFFFD233,
        clips: const <AudioClip>[
          AudioClip(label: 'مدح 1', clip: 'feedback/praise-1'),
          AudioClip(label: 'مدح 2', clip: 'feedback/praise-2'),
          AudioClip(label: 'مدح 3', clip: 'feedback/praise-3'),
          AudioClip(label: 'مدح 4', clip: 'feedback/praise-4'),
          AudioClip(label: 'مدح 5', clip: 'feedback/praise-5'),
          AudioClip(label: 'تصحيح 1', clip: 'feedback/wrong-1'),
          AudioClip(label: 'تصحيح 2', clip: 'feedback/wrong-2'),
          AudioClip(label: 'تصحيح 3', clip: 'feedback/wrong-3'),
          AudioClip(label: 'تصحيح 4', clip: 'feedback/wrong-4'),
          AudioClip(label: 'تفكير (هممم)', clip: 'feedback/hmm-soft'),
        ],
      ),
      AudioGroup(
        key: 'celebrate',
        title: 'احتفال',
        emoji: '🎉',
        color: 0xFFFF6B6B,
        clips: const <AudioClip>[
          AudioClip(label: 'احتفال 1', clip: 'celebrate/celebrate-01'),
          AudioClip(label: 'احتفال 2', clip: 'celebrate/celebrate-02'),
        ],
      ),
      AudioGroup(
        key: 'ui',
        title: 'أصوات الواجهة',
        emoji: '🔔',
        color: 0xFF3E6FC4,
        clips: const <AudioClip>[
          AudioClip(label: 'لمسة', clip: 'ui/tap'),
          AudioClip(label: 'موافق', clip: 'ui/ok'),
        ],
      ),
      AudioGroup(
        key: 'music',
        title: 'الموسيقى',
        emoji: '🎹',
        color: 0xFF8B5CF6,
        clips: const <AudioClip>[
          AudioClip(label: 'نغمة 1', clip: 'music/note-1'),
          AudioClip(label: 'نغمة 2', clip: 'music/note-2'),
          AudioClip(label: 'نغمة 3', clip: 'music/note-3'),
          AudioClip(label: 'نغمة 4', clip: 'music/note-4'),
          AudioClip(label: 'نغمة 5', clip: 'music/note-5'),
          AudioClip(label: 'نغمة 6', clip: 'music/note-6'),
          AudioClip(label: 'نغمة 7', clip: 'music/note-7'),
          AudioClip(label: 'نغمة 8', clip: 'music/note-8'),
        ],
      ),
    ];
