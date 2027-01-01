import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../providers/games_progress_provider.dart';
import '../widgets/activity_shell.dart';
import '../widgets/game_icons.dart';

/// نغمة واحدة في الآلة الموسيقية.
class _Note {
  const _Note({required this.index, required this.name, required this.color});

  final int index;
  final String name;
  final int color;
}

/// نفس NOTES في علّمني (src/features/games/play.jsx) — الأصوات مسجّلة
/// في assets/audio/music/note-1..8.
const List<_Note> _notes = <_Note>[
  _Note(index: 1, name: 'دو', color: 0xFFFF6B6B),
  _Note(index: 2, name: 'ري', color: 0xFFFF9E3D),
  _Note(index: 3, name: 'مي', color: 0xFFFFD233),
  _Note(index: 4, name: 'فا', color: 0xFF17A97C),
  _Note(index: 5, name: 'صول', color: 0xFF3E6FC4),
  _Note(index: 6, name: 'لا', color: 0xFF8B5CF6),
  _Note(index: 7, name: 'سي', color: 0xFFF06BA8),
  _Note(index: 8, name: 'دو', color: 0xFF5BD3F5),
];

/// الآلة الموسيقية: ٨ أعمدة، كل عمود بيشغّل نغمته المسجّلة، ولما الطفل
/// يعزف الثمانية كلهم بياخد نجمة.
class MusicScreen extends ConsumerStatefulWidget {
  const MusicScreen({super.key});

  @override
  ConsumerState<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends ConsumerState<MusicScreen> {
  final Set<int> _played = <int>{};
  int? _active;
  bool _finished = false;

  void _flash(int index) {
    setState(() => _active = index);
    Future<void>.delayed(const Duration(milliseconds: 220), () {
      if (mounted) setState(() => _active = null);
    });
  }

  void _play(_Note note) {
    if (_finished) return;
    ref.read(clipAudioProvider).play('music/note-${note.index}');
    _flash(note.index);
    if (_played.contains(note.index)) return;

    setState(() => _played.add(note.index));
    ref.read(gamesProgressProvider.notifier).addStar();
    if (_played.length < _notes.length) return;

    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      ref.read(gamesProgressProvider.notifier).recordPlay('music');
      ref.read(clipAudioProvider).play('celebrate/celebrate-01');
      setState(() => _finished = true);
    });
  }

  /// بيعزف اللحن كله ورا بعض (كل نغمة بعد ٦٠٠ مللي).
  void _melody() {
    for (int i = 0; i < _notes.length; i++) {
      Future<void>.delayed(Duration(milliseconds: 600 * i), () {
        if (!mounted) return;
        ref.read(clipAudioProvider).play('music/note-${_notes[i].index}');
        _flash(_notes[i].index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActivityShell(
      title: 'الآلة الموسيقية',
      icon: gameIcon('music'),
      step: _finished ? _notes.length : _played.length,
      total: _notes.length,
      onBack: () => Navigator.of(context).pop(),
      children: <Widget>[
        if (_finished)
          GameFinishedPanel(
            message: 'عزفت اللحن كله! 🎉',
            onBack: () => Navigator.of(context).pop(),
          )
        else ...<Widget>[
          const Text(
            'دوس على أي عمود تسمع نغمته',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xB314224A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            _played.isEmpty
                ? 'لسه ما عزفتش ولا نغمة'
                : 'عزفت ${arabicNumber(_played.length)} من ${arabicNumber(_notes.length)} نغمات',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: Color(0x9914224A),
            ),
          ),
          const SizedBox(height: 10),
          BrutalCard(
            color: AppColors.cream,
            padding: const EdgeInsets.all(10),
            child: SizedBox(
              height: 180,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  for (final _Note note in _notes)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: GestureDetector(
                          onTap: () => _play(note),
                          behavior: HitTestBehavior.opaque,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            height: (170 - note.index * 12).toDouble(),
                            transform: Matrix4.translationValues(
                              0,
                              _active == note.index ? 4 : 0,
                              0,
                            ),
                            decoration: BoxDecoration(
                              color: Color(note.color),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.ink,
                                width: 3,
                              ),
                              boxShadow: _active == note.index
                                  ? const <BoxShadow>[]
                                  : AppShadows.hardSm,
                            ),
                            alignment: Alignment.topCenter,
                            padding: const EdgeInsets.only(top: 4),
                            // الاسم على شريحة بيضاء: الألوان الفاتحة كانت
                            // بتخلي النص الأبيض مش مقروء.
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 1,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  note.name,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: BrutalButton(
              onPressed: _melody,
              color: AppColors.sun,
              child: const Text(
                'اسمع اللحن كله',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
