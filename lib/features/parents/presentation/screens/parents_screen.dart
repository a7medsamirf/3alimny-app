import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/app/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/welcome_child_dialog.dart';
import '../../../arabic_learning/domain/arabic_content.dart';
import '../../../arabic_learning/presentation/providers/arabic_progress_provider.dart';
import '../../../child_profile/domain/models/child_profile.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../../../english_learning/domain/english_content.dart';
import '../../../english_learning/presentation/providers/english_progress_provider.dart';
import '../../../games/presentation/providers/games_progress_provider.dart';
import '../../../rewards/domain/sticker.dart';

/// تقرير الأهل: كل الأرقام من تقدّم الطفل المحفوظ على الجهاز، مفيش أي حاجة
/// بتتبعت لأي سيرفر. الوصول ليها من الشاشة الرئيسية بيمر ببوابة حسابية.
class ParentsScreen extends ConsumerWidget {
  const ParentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ChildProfile profile = ref.watch(childProfileProvider);
    final GamesProgress games = ref.watch(gamesProgressProvider);
    final int arabicHeard = ref.watch(arabicHeardProvider).length;
    final int englishHeard = ref.watch(englishHeardProvider).length;
    final int stickersOpen = unlockedStickers(games).length;
    final int totalPlays =
        games.plays.values.fold<int>(0, (int a, int b) => a + b);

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
                              'للأهل',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: AppColors.ink,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'تقرير تقدّم الطفل — كله محفوظ على الجهاز',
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
                  BrutalCard(
                    child: Row(
                      children: <Widget>[
                        const Text('🧒', style: TextStyle(fontSize: 30)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                profile.isOnboarded ? profile.name : 'لسه مفيش ملف',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.ink,
                                ),
                              ),
                              Text(
                                '${profile.age} سنة · مستوى ${profile.effectiveDifficulty.labelAr}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0x9914224A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _StatCard(
                          emoji: '⭐',
                          value: '${games.stars}',
                          label: 'نجوم',
                          color: AppColors.sun,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          emoji: '🎮',
                          value: '$totalPlays',
                          label: 'مرة لعب',
                          color: AppColors.leaf,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          emoji: '🎈',
                          value: '$stickersOpen',
                          label: 'ستيكر',
                          color: AppColors.grape,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BrutalCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _ProgressRow(
                          title: 'حروف العربي',
                          done: arabicHeard,
                          total: arabicLetters.length,
                          color: AppColors.bubble,
                        ),
                        const SizedBox(height: 12),
                        _ProgressRow(
                          title: 'حروف الإنجليزي',
                          done: englishHeard,
                          total: englishLetters.length,
                          color: AppColors.aqua,
                        ),
                        const SizedBox(height: 12),
                        _ProgressRow(
                          title: 'الألعاب المختلفة',
                          done: games.plays.length,
                          total: 9,
                          color: AppColors.leaf,
                        ),
                        const SizedBox(height: 12),
                        _ProgressRow(
                          title: 'أيام اللعب',
                          done: games.days.length,
                          total: 30,
                          color: AppColors.tangerine,
                        ),
                      ],
                    ),
                  ),
                  const BrutalSectionTitle(
                    title: 'إعدادات وحساب',
                    sub: 'كلها محمية ببوابة الوالدين',
                  ),
                  _ActionTile(
                    emoji: '✏️',
                    title: 'تعديل ملف الطفل',
                    subtitle: 'الاسم والعمر ومستوى الصعوبة',
                    onTap: () async {
                      final ChildProfileDraft? draft =
                          await WelcomeChildDialog.show(
                        context,
                        initialName: profile.name,
                        initialAge: profile.age,
                        isEditing: true,
                      );
                      if (draft == null) return;
                      await ref.read(childProfileProvider.notifier).createProfile(
                            name: draft.name,
                            age: draft.age,
                          );
                    },
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    emoji: '🎓',
                    title: 'شهادة التقدّم',
                    subtitle: 'شهادة باسم الطفل ونجومه',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRouter.certificateRoute),
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    emoji: '🎧',
                    title: 'مكتبة الصوت',
                    subtitle: 'كل الأصوات المسجّلة — اسمعها قبل الطفل',
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRouter.audioLibraryRoute),
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    emoji: '💳',
                    title: 'الاشتراك وإزالة الإعلانات',
                    subtitle: 'إدارة النسخة المدفوعة',
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRouter.subscriptionRoute),
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    emoji: '🔒',
                    title: 'الخصوصية وبيانات الطفل',
                    subtitle: 'كل البيانات على الجهاز — مفيش حسابات',
                    onTap: () => _showPrivacy(context),
                  ),
                  const SizedBox(height: 10),
                  _ActionTile(
                    emoji: '🗑️',
                    title: 'حذف بيانات الطفل',
                    subtitle: 'يمسح الملف والتقدّم من الجهاز',
                    danger: true,
                    onTap: () => _confirmDelete(context, ref),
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

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        icon: const Icon(Icons.privacy_tip_outlined),
        title: const Text('الخصوصية'),
        content: const Text(
          'اسم الطفل وعمره وتقدّمه (النجوم، الحروف المسموعة، الألعاب) محفوظين '
          'على هذا الجهاز فقط، ومش بيتبعتوا لأي سيرفر. مفيش حسابات ولا تسجيل دخول.\n\n'
          'الإعلانات مصنّفة G ومحتواها موجّه للأطفال، وبتختفي بالكامل مع الاشتراك.',
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('فهمت'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('حذف بيانات الطفل؟'),
        content: const Text(
          'هيتشال اسم الطفل وعمره وتقدّمه، والتطبيق هيرجع لشاشة الترحيب.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(childProfileProvider.notifier).deleteProfile();
    if (context.mounted) Navigator.of(context).pop();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.emoji,
    required this.value,
    required this.label,
    required this.color,
  });

  final String emoji;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
      child: Column(
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0xCC14224A),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.title,
    required this.done,
    required this.total,
    required this.color,
  });

  final String title;
  final int done;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final double ratio = total == 0 ? 0 : (done / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ink,
                ),
              ),
            ),
            Text(
              '$done من $total',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: Color(0x9914224A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: Container(
            width: double.infinity,
            height: 12,
            decoration: BoxDecoration(
              color: AppColors.cream,
              border: Border.all(color: AppColors.ink, width: 2.5),
              borderRadius: BorderRadius.circular(999),
            ),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: ratio,
              child: Container(color: color),
            ),
          ),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: danger ? const Color(0xFFFFE1DC) : AppColors.paper,
      expand: true,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: <Widget>[
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: danger ? const Color(0xFFB3261E) : AppColors.ink,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0x9914224A),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_left_rounded, size: 18, color: AppColors.ink),
        ],
      ),
    );
  }
}
