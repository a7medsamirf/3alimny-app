import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../domain/arabic_content.dart';
import '../providers/arabic_progress_provider.dart';
import 'arabic_letters_screen.dart';
import 'arabic_madd_screen.dart';
import 'arabic_numbers_screen.dart';

/// شاشة قسم العربي: بانر تقدّم + مداخل الحروف والأرقام والمدود والألعاب.
class ArabicHubScreen extends ConsumerStatefulWidget {
  const ArabicHubScreen({super.key, this.initialSection});

  /// فتح قسم فرعي مباشرة: `letters` أو `numbers` أو `madd`.
  final String? initialSection;

  @override
  ConsumerState<ArabicHubScreen> createState() => _ArabicHubScreenState();
}

class _ArabicHubScreenState extends ConsumerState<ArabicHubScreen> {
  @override
  void initState() {
    super.initState();
    final String? section = widget.initialSection;
    if (section == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (section == 'letters') {
        _openLetters();
      } else if (section == 'numbers') {
        _openNumbers();
      } else if (section == 'madd') {
        _openMadd();
      }
    });
  }

  void _openLetters() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ArabicLettersScreen()),
      );

  void _openNumbers() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ArabicNumbersScreen()),
      );

  void _openMadd() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ArabicMaddScreen()),
      );

  void _openGames() => Navigator.of(context).pushNamed('/games');

  @override
  Widget build(BuildContext context) {
    final Set<int> heard = ref.watch(arabicHeardProvider);
    final int total = arabicLetters.length;
    final double progress = total == 0 ? 0 : heard.length / total;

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
                              'العربي',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'حروف وأرقام ومدود — منهج رياض الأطفال',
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
                  _ArabicBanner(heardCount: heard.length, progress: progress),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HubTile(
                          color: const Color(0xFFFF5A65),
                          art: 'أ',
                          title: 'الحروف',
                          sub: '${arabicNumber(total)} حرف مع الأصوات',
                          tag: 'أ-ي',
                          onTap: _openLetters,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HubTile(
                          color: const Color(0xFF2563EB),
                          art: '١',
                          title: 'الأرقام',
                          sub: 'من ٠ إلى ${arabicNumber(arabicNumbers.length - 1)}',
                          tag: '٠-٢٠',
                          onTap: _openNumbers,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _HubTile(
                          color: const Color(0xFF10B981),
                          art: 'با',
                          title: 'المدود',
                          sub: 'المد بالألف والواو والياء',
                          tag: 'كلمات',
                          onTap: _openMadd,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HubTile(
                          color: AppColors.sun,
                          art: '🎮',
                          title: 'ألعاب عربي',
                          sub: 'ألعاب ممتعة وتحديات',
                          tag: 'ألعاب',
                          darkText: true,
                          onTap: _openGames,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BrutalButton(
                    onPressed: () =>
                        Navigator.of(context).pushNamed(AppRouter.journeyRoute),
                    color: AppColors.grape,
                    expand: true,
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.paper,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: AppColors.ink, width: 2.5),
                          ),
                          child: const Text('🗺️', style: TextStyle(fontSize: 20)),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'رحلتي',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                'مسار من ١٠ مستويات بالترتيب — من الحروف للأرقام',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x9914224A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_left_rounded,
                            size: 18, color: AppColors.ink),
                      ],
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

/// بانر أحمر متدرّج: ترحيب + شريط تقدّم الحروف المسموعة.
class _ArabicBanner extends StatelessWidget {
  const _ArabicBanner({required this.heardCount, required this.progress});

  final int heardCount;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFF7078), Color(0xFFF24B57)],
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
                  border: Border.all(color: AppColors.ink, width: 3),
                  boxShadow: AppShadows.hardSm,
                ),
                child: const Text(
                  'أ',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'يلا نتعلّم عربي!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              const Text('🦉', style: TextStyle(fontSize: 30)),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.ink, width: 2.5),
              boxShadow: AppShadows.hardSm,
            ),
            child: Column(
              children: <Widget>[
                Text(
                  'سمعت ${arabicNumber(heardCount)} من ${arabicNumber(arabicLetters.length)} حرف',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      border: Border.all(color: AppColors.ink, width: 2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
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
    );
  }
}

/// مربّع مدخل ملوّن داخل قسم العربي.
class _HubTile extends StatelessWidget {
  const _HubTile({
    required this.color,
    required this.art,
    required this.title,
    required this.sub,
    required this.tag,
    required this.onTap,
    this.darkText = false,
  });

  final Color color;
  final String art;
  final String title;
  final String sub;
  final String tag;
  final VoidCallback onTap;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    final Color textColor = darkText ? AppColors.ink : Colors.white;
    return BrutalButton(
      onPressed: onTap,
      color: color,
      radius: 22,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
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
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: textColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            sub,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: textColor.withValues(alpha: 0.9),
            ),
            maxLines: 2,
          ),
          const SizedBox(height: 8),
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
