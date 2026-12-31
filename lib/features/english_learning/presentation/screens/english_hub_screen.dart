import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/english_content.dart';
import '../providers/english_progress_provider.dart';
import 'english_letters_screen.dart';
import 'english_numbers_screen.dart';
import 'english_words_screen.dart';

/// شاشة قسم الإنجليزي: بانر تقدّم + الحروف والأرقام والكلمات.
class EnglishHubScreen extends ConsumerStatefulWidget {
  const EnglishHubScreen({super.key, this.initialSection});

  /// فتح قسم فرعي مباشرة: `letters` أو `numbers` أو `words`.
  final String? initialSection;

  @override
  ConsumerState<EnglishHubScreen> createState() => _EnglishHubScreenState();
}

class _EnglishHubScreenState extends ConsumerState<EnglishHubScreen> {
  @override
  void initState() {
    super.initState();
    final String? section = widget.initialSection;
    if (section == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (section == 'letters') {
        _open(const EnglishLettersScreen());
      } else if (section == 'numbers') {
        _open(const EnglishNumbersScreen());
      } else if (section == 'words') {
        _open(const EnglishWordsScreen());
      }
    });
  }

  void _open(Widget screen) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen),
      );

  @override
  Widget build(BuildContext context) {
    final Set<int> heard = ref.watch(englishHeardProvider);
    final double progress =
        heard.length / englishLetters.length;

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
                              'English',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'حروف وأرقام وكلمات — بالنطق والصوت',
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
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[Color(0xFF4F86E0), Color(0xFF2F5FB0)],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.ink, width: 3),
                      boxShadow: AppShadows.hard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Container(
                              width: 46,
                              height: 46,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: AppColors.paper,
                                borderRadius: BorderRadius.circular(14),
                                border:
                                    Border.all(color: AppColors.ink, width: 3),
                                boxShadow: AppShadows.hardSm,
                              ),
                              child: const Text(
                                'A',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              // النص إنجليزي: لازم LTR عشان علامة التعجب
                              // تقف في آخر الجملة مش أولها (مشكلة bidi).
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: Text(
                                  "Let's learn English!",
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.ink, width: 2.5),
                            boxShadow: AppShadows.hardSm,
                          ),
                          child: Column(
                            children: <Widget>[
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'سمعت ${arabicNumber(heard.length)} من ${arabicNumber(englishLetters.length)} حرف',
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  width: double.infinity,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppColors.cream,
                                    border: Border.all(
                                      color: AppColors.ink,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: FractionallySizedBox(
                                    alignment:
                                        AlignmentDirectional.centerStart,
                                    widthFactor: progress.clamp(0.0, 1.0),
                                    child: Container(color: AppColors.sun),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HubTile(
                          color: AppColors.aqua,
                          art: 'Aa',
                          title: 'الحروف',
                          sub: '${arabicNumber(englishLetters.length)} حرف بالنطق',
                          tag: 'A-Z',
                          onTap: () => _open(const EnglishLettersScreen()),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HubTile(
                          color: AppColors.leaf,
                          art: '1',
                          title: 'الأرقام',
                          sub: 'من ١ إلى ${arabicNumber(englishNumbers.length)}',
                          tag: '1-20',
                          onTap: () => _open(const EnglishNumbersScreen()),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _HubTile(
                    color: AppColors.tangerine,
                    art: 'ABC',
                    title: 'كلمات أولى',
                    sub:
                        '${arabicNumber(englishWordsTotal)} كلمة في ${arabicNumber(englishWordGroups.length)} مجموعات',
                    tag: 'كلمات',
                    wide: true,
                    onTap: () => _open(const EnglishWordsScreen()),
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

class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.color,
    required this.art,
    required this.title,
    required this.sub,
    required this.tag,
    required this.onTap,
    this.wide = false,
  });

  final Color color;
  final String art;
  final String title;
  final String sub;
  final String tag;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Widget artBox = Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.ink, width: 2.5),
        boxShadow: AppShadows.hardSm,
      ),
      child: Text(
        art,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
      ),
    );

    final Widget texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          sub,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: Color(0xE6FFFFFF),
          ),
          maxLines: 2,
        ),
      ],
    );

    return BrutalButton(
      onPressed: onTap,
      color: color,
      radius: 22,
      padding: const EdgeInsets.all(12),
      child: wide
          ? Row(
              children: <Widget>[
                artBox,
                const SizedBox(width: 10),
                Expanded(child: texts),
                const SizedBox(width: 8),
                Pill(text: tag, fontSize: 10),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    artBox,
                    const SizedBox(width: 8),
                    Expanded(child: texts),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.paper,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
