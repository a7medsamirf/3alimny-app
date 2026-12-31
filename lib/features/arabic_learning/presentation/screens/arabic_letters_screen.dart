import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/arabic_content.dart';
import '../providers/arabic_progress_provider.dart';

/// شبكة الحروف الثمانية والعشرين: كارت ملوّن لكل حرف.
class ArabicLettersScreen extends ConsumerWidget {
  const ArabicLettersScreen({super.key});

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
                              'الحروف',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              '٢٨ حرف بالترتيب الأبجدي',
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
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: arabicLetters.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.82,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final ArabicLetter letter = arabicLetters[index];
                      return _LetterTile(
                        letter: letter,
                        color: AppColors.letterTint(index),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => LetterDetailScreen(index: index),
                          ),
                        ),
                      );
                    },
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

class _LetterTile extends StatelessWidget {
  const _LetterTile({
    required this.letter,
    required this.color,
    required this.onTap,
  });

  final ArabicLetter letter;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: color,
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
                  letter.letter,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(letter.emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 2),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  letter.name,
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
  }
}

/// شاشة الحرف: الحرف كبير + اسمه + صوته + كلمته، وكلها بأصوات مسجّلة.
class LetterDetailScreen extends ConsumerStatefulWidget {
  const LetterDetailScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<LetterDetailScreen> createState() => _LetterDetailScreenState();
}

class _LetterDetailScreenState extends ConsumerState<LetterDetailScreen> {
  late int _index = widget.index;

  /// نحفظ الخدمة في حقل: استخدام `ref` داخل `dispose` غير آمن في Riverpod.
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

  /// تشغيل اسم الحرف بعد ما الشاشة تظهر، وتسجيل إن الطفل سمعه.
  void _announce() {
    final ArabicLetter letter = arabicLetters[_index];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(arabicHeardProvider.notifier).markHeard(letter.id);
      _audio?.play(letter.audio);
    });
  }

  void _step(int next) {
    if (next < 0 || next >= arabicLetters.length) return;
    setState(() => _index = next);
    _announce();
  }

  @override
  Widget build(BuildContext context) {
    final ArabicLetter letter = arabicLetters[_index];
    final bool hasPrev = _index > 0;
    final bool hasNext = _index < arabicLetters.length - 1;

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
                          'حرف ${letter.name}',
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
                    onPressed: () =>
                        _audio?.play(letter.audio),
                    color: AppColors.sun,
                    radius: 22,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Text(
                          letter.letter,
                          style: const TextStyle(
                            fontSize: 96,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                            height: 1.1,
                          ),
                        ),
                        Positioned(
                          left: 8,
                          bottom: 6,
                          child: Pill(
                            text: '🔊 دوس تسمع',
                            fontSize: 10,
                          ),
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
                              const SizedBox(height: 8),
                              SpeakerPill(clip: letter.audio),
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
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Pill(text: 'بالفتحة', background: AppColors.cream),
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
                        Text(
                          letter.word,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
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
                                ? '→ حرف ${arabicLetters[_index - 1].letter}'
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
                                ? 'حرف ${arabicLetters[_index + 1].letter} ←'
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
                    child: Text(
                      '${arabicNumber(_index + 1)} / ${arabicNumber(arabicLetters.length)}',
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
