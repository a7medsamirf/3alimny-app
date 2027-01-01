import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/arabic_numeral.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../home/presentation/widgets/home_illustrations.dart';
import '../../domain/arabic_content.dart';
import '../providers/arabic_progress_provider.dart';
import '../widgets/letter_art.dart';
import '../widgets/letter_trace_sheet.dart';
import '../widgets/letters_illustrations.dart';

/// ألوان كروت الحروف العربية المطابقة للتصميم الجديد المبهج.
const List<Color> _letterCardColors = <Color>[
  Color(0xFFFF5A65), // أ - أحمر مرجاني
  Color(0xFF25B5D5), // ب - أزرق سماوي
  Color(0xFFFF922B), // ت - برتقالي
  Color(0xFF10B981), // ث - أخضر زمردي
  Color(0xFFFFD233), // ج - أصفر شمس
  Color(0xFFB266D8), // ح - بنفسجي
  Color(0xFF2563EB), // خ - أزرق ملكي
  Color(0xFFFF6B35), // د - برتقالي مرجاني
  Color(0xFF1AB6C4), // ذ - فيروزي
  Color(0xFF16A36E), // ر - أخضر غامق
  Color(0xFFFFC928), // ز - أصفر ذهبي
  Color(0xFFFF6B9D), // س - وردي
  Color(0xFF2D6BE4), // ش - أزرق زاهي
  Color(0xFFFF9E3D), // ص - يوسفي
  Color(0xFFA855F7), // ض - أرجواني
  Color(0xFFFFC83D), // ط - ذهبي دافئ
];

Color _cardColorAt(int index) =>
    _letterCardColors[index % _letterCardColors.length];

/// هل اللون فاتح ويحتاج نص داكن للوضوح؟
bool _isLightCardColor(Color color) => color.computeLuminance() > 0.55;

/// شبكة الحروف العربية الجديدة: ترويسة علّمني، كارت تقدّم بالقلم المبتسم
/// وشريط قوس قزح، وشبكة كروت ٤ أعمدة بحروف ستيكر مرسومة بحد كحلي.
class ArabicLettersScreen extends ConsumerWidget {
  const ArabicLettersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Set<int> heardIds = ref.watch(arabicHeardProvider);
    final int heardCount = heardIds.length;
    final int total = arabicLetters.length;
    final double progress = total == 0 ? 0 : heardCount / total;
    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 4,
      ScreenSize.medium => 6,
      ScreenSize.expanded => 8,
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  context.horizontalPadding,
                  10,
                  context.horizontalPadding,
                  14,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(maxWidth: context.contentMaxWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _LettersTopBar(
                          onBack: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(height: 10),
                        // عنوان الصفحة بين نجمتي بريق.
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            MiniSparkle(size: 22),
                            SizedBox(width: 8),
                            Text(
                              'الحروف العربية',
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                                height: 1.2,
                              ),
                            ),
                            SizedBox(width: 8),
                            MiniSparkle(size: 22),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // كارت التقدّم بالقلم المبتسم وشريط قوس قزح (RTL).
                        BrutalCard(
                          radius: 22,
                          borderWidth: 2.6,
                          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                          child: Row(
                            children: <Widget>[
                              const SmilingPencilArt(size: 62),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'تعلّم ${arabicNumber(total)} حرفًا',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.ink,
                                        height: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    RainbowProgressBar(progress: progress),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: <Widget>[
                                        const Text(
                                          'تم إنجاز',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0x9914224A),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        ArabicNumeral(
                                          heardCount,
                                          fontSize: 11,
                                          color: const Color(0x9914224A),
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          'من',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0x9914224A),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        ArabicNumeral(
                                          total,
                                          fontSize: 11,
                                          color: const Color(0x9914224A),
                                        ),
                                        const SizedBox(width: 4),
                                        const Text(
                                          'حرفًا',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0x9914224A),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          clipBehavior: Clip.none,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: arabicLetters.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 13,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.78,
                          ),
                          itemBuilder: (BuildContext context, int index) {
                            final ArabicLetter letter = arabicLetters[index];
                            return _LetterTile(
                              letter: letter,
                              color: _cardColorAt(index),
                              isHeard: heardIds.contains(letter.id),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      LetterDetailScreen(index: index),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // بانر تحفيزي دافئ فوق شريط التنقل السفلي.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: Color(0xFFFFF4D6),
                border: Border(
                  top: BorderSide(color: Color(0x3314224A), width: 1.5),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  MiniSparkle(size: 18),
                  SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      'اضغط على أي حرف لتبدأ المغامرة!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  SizedBox(width: 6),
                  MiniSparkle(size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ترويسة شاشة الحروف: شعار علّمني يمينًا + كتم الصوت وزر الرجوع يسارًا.
class _LettersTopBar extends ConsumerWidget {
  const _LettersTopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ClipAudioService audio = ref.watch(clipAudioProvider);
    return Row(
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.sun,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: AppColors.ink, width: 2.5),
            boxShadow: AppShadows.hardSm,
          ),
          child: const Text(
            'ع',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 9),
        const Text(
          'علّمني',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
        const Spacer(),
        ValueListenableBuilder<bool>(
          valueListenable: audio.muted,
          builder: (BuildContext context, bool muted, _) {
            return BrutalButton(
              onPressed: audio.toggleMuted,
              color: muted ? AppColors.bubble : AppColors.leaf,
              radius: 999,
              borderWidth: 2.4,
              shadows: AppShadows.hardSm,
              padding: const EdgeInsets.all(8),
              child: Icon(
                muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                size: 18,
                color: Colors.white,
              ),
            );
          },
        ),
        const SizedBox(width: 8),
        BrutalButton(
          onPressed: onBack,
          color: AppColors.paper,
          radius: 12,
          borderWidth: 2.4,
          shadows: AppShadows.hardSm,
          padding: const EdgeInsets.all(7),
          child: const Icon(
            Icons.arrow_back_rounded,
            size: 19,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _LetterTile extends StatefulWidget {
  const _LetterTile({
    required this.letter,
    required this.color,
    required this.isHeard,
    required this.onTap,
  });

  final ArabicLetter letter;
  final Color color;
  final bool isHeard;
  final VoidCallback onTap;

  @override
  State<_LetterTile> createState() => _LetterTileState();
}

class _LetterTileState extends State<_LetterTile> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final double shift = _down ? 2.5 : 0;
    final Color wordColor =
        _isLightCardColor(widget.color) ? AppColors.ink : Colors.white;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: Transform.translate(
        offset: Offset(shift, shift),
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned.fill(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 90),
                padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.ink, width: 2.6),
                  boxShadow: _down
                      ? AppShadows.none
                      : const <BoxShadow>[
                          BoxShadow(
                            color: AppColors.inkShadow,
                            offset: Offset(2.5, 2.5),
                          ),
                        ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: OutlinedStickerText(
                            text: widget.letter.letter,
                            fontSize: 38,
                            strokeWidth: 4.5,
                          ),
                        ),
                      ),
                    ),
                    // صف الصورة + الكلمة من اليمين إلى اليسار.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          widget.letter.emoji,
                          style: const TextStyle(fontSize: 15, height: 1),
                        ),
                        const SizedBox(width: 2),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              widget.letter.word,
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: wordColor,
                                height: 1.1,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (widget.isHeard)
              const Positioned(
                top: -6,
                left: -5,
                child: LetterCheckBadge(size: 22),
              ),
          ],
        ),
      ),
    );
  }
}

/// شاشة تفاصيل الحرف بالتصميم الجديد:
/// ترويسة «العربي - الحروف»، شريط تقدّم مع زر صوت، كارت الحرف الكبير المنقّط،
/// زرّي «الحرف التالي» و«تدريب الكتابة»، وشريط الحروف السفلي للتنقّل السريع.
class LetterDetailScreen extends ConsumerStatefulWidget {
  const LetterDetailScreen({super.key, required this.index});

  final int index;

  @override
  ConsumerState<LetterDetailScreen> createState() => _LetterDetailScreenState();
}

class _LetterDetailScreenState extends ConsumerState<LetterDetailScreen> {
  late int _index = widget.index;
  final ScrollController _stripController = ScrollController();

  /// نحفظ الخدمة في حقل: استخدام `ref` داخل `dispose` غير آمن في Riverpod.
  ClipAudioService? _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
    _announce();
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToSelected());
  }

  @override
  void dispose() {
    _audio?.stop();
    _stripController.dispose();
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
    _scrollToSelected();
  }

  void _scrollToSelected() {
    if (!_stripController.hasClients) return;
    const double tileExtent = 68; // 58 width + 10 gap
    final double target = (_index * tileExtent - 40).clamp(
      0.0,
      _stripController.position.maxScrollExtent,
    );
    _stripController.animateTo(
      target,
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
    );
  }

  void _openTrace(ArabicLetter letter, Color color) {
    LetterTraceSheet.show(
      context,
      letter: letter,
      accentColor: _isLightCardColor(color) ? AppColors.aqua : color,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ArabicLetter letter = arabicLetters[_index];
    final Color cardColor = _cardColorAt(_index);
    final bool lightCard = _isLightCardColor(cardColor);
    final bool hasNext = _index < arabicLetters.length - 1;
    final double progress = (_index + 1) / arabicLetters.length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.horizontalPadding,
            10,
            context.horizontalPadding,
            16,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // الترويسة: احتفال + «العربي - الحروف» يمينًا، وزر الرجوع يسارًا.
                  Row(
                    children: <Widget>[
                      const PartyPopperBadge(size: 24),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'العربي - الحروف',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      BrutalButton(
                        onPressed: () => Navigator.of(context).pop(),
                        color: AppColors.paper,
                        radius: 12,
                        borderWidth: 2.5,
                        shadows: AppShadows.hardSm,
                        padding: const EdgeInsets.all(7),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // صف الصوت + شريط التقدّم (RTL: الزر يمينًا والشريط يسارًا).
                  Row(
                    children: <Widget>[
                      BrutalButton(
                        onPressed: () => _audio?.play(letter.audio),
                        color: AppColors.paper,
                        radius: 999,
                        borderWidth: 2.4,
                        shadows: AppShadows.hardSm,
                        padding: const EdgeInsets.all(8),
                        child: const Icon(
                          Icons.volume_up_rounded,
                          size: 19,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _LetterDetailProgressBar(
                          progress: progress,
                          fillColor: lightCard ? AppColors.bubble : cardColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // كارت الحرف الكبير المنقّط مع المثال وزر سماع الكلمة.
                  _LetterHeroCard(
                    letter: letter,
                    color: cardColor,
                    lightCard: lightCard,
                    onPlayLetter: () => _audio?.play(letter.audio),
                    onPlayWord: () => _audio?.play(letter.wordAudio),
                  ),
                  const SizedBox(height: 16),
                  // زرّي «الحرف التالي» (يمينًا، أصفر) و«تدريب الكتابة» (يسارًا، أبيض).
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: BrutalButton(
                          onPressed: hasNext ? () => _step(_index + 1) : null,
                          color: AppColors.sun,
                          radius: 14,
                          borderWidth: 2.6,
                          shadows: AppShadows.hardSm,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Text(
                                hasNext ? 'الحرف التالي' : 'أنهيت الحروف',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                hasNext
                                    ? Icons.arrow_forward_rounded
                                    : Icons.check_circle_rounded,
                                size: 18,
                                color: AppColors.ink,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: BrutalButton(
                          onPressed: () => _openTrace(letter, cardColor),
                          color: AppColors.paper,
                          radius: 14,
                          borderWidth: 2.6,
                          shadows: AppShadows.hardSm,
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                Icons.edit_rounded,
                                size: 17,
                                color: AppColors.ink,
                              ),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'تدريب الكتابة',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // شريط الحروف السفلي للتنقّل السريع (RTL: يبدأ بـ «أ» يمينًا).
                  SizedBox(
                    height: 68,
                    child: ListView.separated(
                      controller: _stripController,
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: arabicLetters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (BuildContext context, int i) {
                        final ArabicLetter item = arabicLetters[i];
                        final bool selected = i == _index;
                        return GestureDetector(
                          onTap: () => _step(i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: 58,
                            alignment: Alignment.center,
                            transform: Matrix4.translationValues(
                              0,
                              selected ? -3 : 0,
                              0,
                            ),
                            decoration: BoxDecoration(
                              color: _cardColorAt(i),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.ink,
                                width: selected ? 3.2 : 2.4,
                              ),
                              boxShadow: selected
                                  ? AppShadows.hard
                                  : AppShadows.hardSm,
                            ),
                            child: OutlinedStickerText(
                              text: item.letter,
                              fontSize: 28,
                              strokeWidth: 3.6,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// شريط تقدّم نحيف بألوان دافئة يمتلئ من اليمين إلى اليسار (RTL).
class _LetterDetailProgressBar extends StatelessWidget {
  const _LetterDetailProgressBar({
    required this.progress,
    required this.fillColor,
  });

  final double progress;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    final double clamped = progress.clamp(0.05, 1.0);
    return Container(
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: clamped,
            child: Container(
              height: double.infinity,
              decoration: BoxDecoration(
                color: fillColor,
                borderRadius: BorderRadius.circular(999),
                border: Border(
                  left: BorderSide(color: AppColors.ink, width: 1.6),
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: 3.5,
                  margin: const EdgeInsets.only(top: 1.5, left: 3, right: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// كارت الحرف الكبير مع نقاط الزوايا، الحرف الستيكر، صورة المثال، والكلمة.
class _LetterHeroCard extends StatelessWidget {
  const _LetterHeroCard({
    required this.letter,
    required this.color,
    required this.lightCard,
    required this.onPlayLetter,
    required this.onPlayWord,
  });

  final ArabicLetter letter;
  final Color color;
  final bool lightCard;
  final VoidCallback onPlayLetter;
  final VoidCallback onPlayWord;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPlayLetter,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.ink, width: 3),
          boxShadow: AppShadows.hard,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: <Widget>[
            // نقاط ديكورية ناعمة في الزوايا.
            Positioned.fill(
              child: CustomPaint(
                painter: _CornerDotsPainter(
                  dotColor: Colors.black.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // الحرف الكبير مع الإيموجي بجانبه (RTL) بدون تداخل مع الحروف العريضة.
                  SizedBox(
                    height: 158,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: LetterArt(
                            letterId: letter.id,
                            emoji: letter.emoji,
                            imageHeight: 128,
                            emojiSize: 54,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: OutlinedStickerText(
                              text: letter.letter,
                              fontSize: 122,
                              strokeWidth: 9,
                              fontFamily: 'AppGlyph',
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // صف الكلمة: زر الصوت الأخضر يمينًا والكلمة الستيكر يسارًا (RTL).
                  GestureDetector(
                    onTap: onPlayWord,
                    behavior: HitTestBehavior.opaque,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Container(
                          width: 46,
                          height: 46,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.leaf,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.ink, width: 2.5),
                            boxShadow: AppShadows.hardSm,
                          ),
                          child: const Icon(
                            Icons.volume_up_rounded,
                            size: 24,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: OutlinedStickerText(
                              text: letter.word,
                              fontSize: 40,
                              strokeWidth: 5.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${letter.letter} - ${letter.word}"',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: lightCard
                          ? AppColors.ink.withValues(alpha: 0.85)
                          : Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// نقاط هادئة في زوايا كارت الحرف لإضفاء طابع كرتوني مبهج.
class _CornerDotsPainter extends CustomPainter {
  const _CornerDotsPainter({required this.dotColor});

  final Color dotColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = dotColor;
    const double spacing = 16;
    const double radius = 2.6;

    void drawCorner(double ox, double oy, double dx, double dy) {
      for (int r = 0; r < 5; r++) {
        for (int c = 0; c < 4; c++) {
          if (r + c > 4) continue;
          canvas.drawCircle(
            Offset(ox + c * spacing * dx, oy + r * spacing * dy),
            radius,
            paint,
          );
        }
      }
    }

    drawCorner(14, 14, 1, 1);
    drawCorner(size.width - 14, 14, -1, 1);
    drawCorner(14, size.height - 14, 1, -1);
    drawCorner(size.width - 14, size.height - 14, -1, -1);
  }

  @override
  bool shouldRepaint(covariant _CornerDotsPainter oldDelegate) =>
      oldDelegate.dotColor != dotColor;
}
