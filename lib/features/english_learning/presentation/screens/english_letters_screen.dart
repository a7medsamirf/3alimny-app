import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/english_content.dart';
import '../providers/english_progress_provider.dart';

/// شبكة الحروف الإنجليزية الستة والعشرين.
class EnglishLettersScreen extends ConsumerWidget {
  const EnglishLettersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 4,
      ScreenSize.medium => 6,
      ScreenSize.expanded => 8,
    };

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.horizontalPadding,
            vertical: 12,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'الحروف الإنجليزية',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '٢٦ حرف بالنطق والصوت',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0x9914224A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: englishLetters.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.82,
                      ),
                      itemBuilder: (BuildContext context, int index) {
                        final EnglishLetter letter = englishLetters[index];
                        return GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => EnglishLetterDetailScreen(index: index),
                            ),
                          ),
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                            decoration: BoxDecoration(
                              color: Color(englishLetterTint(letter.id)),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(
                                  color: Color(0x2914224A),
                                  offset: Offset(0, 6),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${letter.upper}${letter.lower}',
                                      style: const TextStyle(
                                        fontSize: 26,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.1,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(letter.emoji,
                                    style: const TextStyle(fontSize: 18)),
                                const SizedBox(height: 2),
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      letter.word,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// شاشة الحرف الإنجليزي: الحرف + اسمه + صوته + كلمته.
class EnglishLetterDetailScreen extends ConsumerStatefulWidget {
  const EnglishLetterDetailScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<EnglishLetterDetailScreen> createState() =>
      _EnglishLetterDetailScreenState();
}

class _EnglishLetterDetailScreenState
    extends ConsumerState<EnglishLetterDetailScreen> {
  late int _index = widget.index;
  ClipAudioService? _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
    _announce();
  }

  @override
  void dispose() {
    _audio?.stop();
    super.dispose();
  }

  void _announce() {
    final EnglishLetter letter = englishLetters[_index];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(englishHeardProvider.notifier).markHeard(letter.id);
      _audio?.play(letter.audio);
    });
  }

  void _step(int next) {
    if (next < 0 || next >= englishLetters.length) return;
    setState(() => _index = next);
    _announce();
  }

  @override
  Widget build(BuildContext context) {
    final EnglishLetter letter = englishLetters[_index];
    final bool hasPrev = _index > 0;
    final bool hasNext = _index < englishLetters.length - 1;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: context.horizontalPadding,
            vertical: 12,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          'حرف ${letter.upper}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      BrutalBackButton(
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BrutalButton(
                    onPressed: () => _audio?.play(letter.audio),
                    color: AppColors.aqua,
                    radius: 22,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${letter.upper} ${letter.lower}',
                            style: const TextStyle(
                              fontSize: 84,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.1,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 6,
                          child: Pill(text: '🔊 دوس تسمع', fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BrutalCard(
                          child: Column(
                            children: <Widget>[
                              const Text(
                                'اسمه',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0x8014224A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                letter.name,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                letter.nameAr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x9914224A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SpeakerPill(clip: letter.nameAudio),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: BrutalCard(
                          child: Column(
                            children: <Widget>[
                              const Text(
                                'صوته',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0x8014224A),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                letter.sound,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                letter.soundAr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x9914224A),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SpeakerPill(clip: letter.soundAudio),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    child: Column(
                      children: <Widget>[
                        Text(letter.emoji, style: const TextStyle(fontSize: 46)),
                        const SizedBox(height: 4),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            letter.word,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${letter.wordAr} · ${letter.pron}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: Color(0x9914224A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SpeakerPill(clip: letter.wordAudio, label: 'اسمع الكلمة'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BrutalButton(
                          onPressed: hasPrev ? () => _step(_index - 1) : null,
                          shadows: AppShadows.hardSm,
                          child: Text(
                            hasPrev
                                ? '→ ${englishLetters[_index - 1].upper}'
                                : '→ اللي قبله',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalButton(
                          onPressed: hasNext ? () => _step(_index + 1) : null,
                          shadows: AppShadows.hardSm,
                          child: Text(
                            hasNext
                                ? '${englishLetters[_index + 1].upper} ←'
                                : 'اللي بعده ←',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Center(
                    // العدّاد بالكلام العربي («١ من ١٢») عشان مفيش لبس في اتجاه الأرقام
                    child: Text(
                      '${arabicNumber(_index + 1)} من ${arabicNumber(englishLetters.length)}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: Color(0x8014224A),
                    ),
                  ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
