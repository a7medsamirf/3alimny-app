import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../child_profile/domain/models/child_profile.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../../rewards/domain/sticker.dart';

/// شهادة تقدّم باسم الطفل ونجومه — بتتفرج عليها من منطقة الآباء.
class CertificateScreen extends ConsumerWidget {
  const CertificateScreen({super.key});

  static const List<String> _months = <String>[
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ChildProfile profile = ref.watch(childProfileProvider);
    final GamesProgress games = ref.watch(gamesProgressProvider);
    final DateTime now = DateTime.now();
    final String date =
        '${now.day} ${_months[now.month - 1]} ${now.year}';
    final int stickersOpen = unlockedStickers(games).length;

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
                        child: Text(
                          'شهادة التقدّم',
                          style: TextStyle(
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
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.cream,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.ink, width: 4),
                      boxShadow: AppShadows.hardLg,
                    ),
                    child: Column(
                      children: <Widget>[
                        const Text('🏆', style: TextStyle(fontSize: 46)),
                        const SizedBox(height: 6),
                        const Text(
                          'شهادة تقدّم',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'علّمني — تعلّم وألعب',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0x9914224A),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profile.isOnboarded ? profile.name : 'بطل علّمني',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'أتمّ رحلة تعلّم حلوة وخلّص:',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xCC14224A),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _CertStat(
                                emoji: '⭐',
                                value: '${games.stars}',
                                label: 'نجوم',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CertStat(
                                emoji: '🎮',
                                value: '${games.plays.length}',
                                label: 'ألعاب',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CertStat(
                                emoji: '🎈',
                                value: '$stickersOpen',
                                label: 'ستيكرات',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          height: 3,
                          width: double.infinity,
                          color: AppColors.ink,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              date,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0x9914224A),
                              ),
                            ),
                            const Text(
                              '🦉 بومة علّمني',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'الشهادة دي بتتولد من تقدّم الطفل على الجهاز — مش محتاجة نت.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0x9914224A),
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

class _CertStat extends StatelessWidget {
  const _CertStat({
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.ink, width: 2.5),
      ),
      child: Column(
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 18)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0x9914224A),
            ),
          ),
        ],
      ),
    );
  }
}
