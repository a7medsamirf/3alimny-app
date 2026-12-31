import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/difficulty_level.dart';
import '../../features/child_profile/presentation/providers/child_profile_provider.dart';

/// أداة تبديل مستوى الصعوبة.
///
/// تُستخدم في الشاشة الرئيسية وفي الإعدادات. تقرأ المستوى الحالي من
/// [difficultyLevelProvider] وتكتب عبر [ChildProfileNotifier.setDifficulty]،
/// فيتحدّث محتوى كل الأقسام فورًا لأنها تقرأ من [difficultyConfigProvider].
///
/// إذا كان المستوى مثبّتًا يدويًا يظهر زر "إرجاع للعمر" لإلغاء التثبيت.
class DifficultySelectorWidget extends ConsumerWidget {
  const DifficultySelectorWidget({super.key, this.showHelperText = true});

  /// إظهار السطر التوضيحي أسفل الأزرار.
  final bool showHelperText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final DifficultyLevel current = ref.watch(difficultyLevelProvider);
    final bool isManual = ref.watch(childProfileProvider).hasManualDifficulty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.tune_rounded,
                size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text('مستوى الصعوبة', style: theme.textTheme.titleMedium),
            const Spacer(),
            if (isManual)
              TextButton.icon(
                onPressed: () => ref
                    .read(childProfileProvider.notifier)
                    .resetDifficultyToAge(),
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('حسب العمر'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<DifficultyLevel>(
            showSelectedIcon: false,
            segments: <ButtonSegment<DifficultyLevel>>[
              for (final DifficultyLevel level in DifficultyLevel.values)
                ButtonSegment<DifficultyLevel>(
                  value: level,
                  label: Text(level.labelAr),
                  tooltip: level.ageRangeAr,
                ),
            ],
            selected: <DifficultyLevel>{current},
            onSelectionChanged: (Set<DifficultyLevel> selection) {
              ref
                  .read(childProfileProvider.notifier)
                  .setDifficulty(selection.first);
            },
          ),
        ),
        if (showHelperText) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            isManual
                ? 'المستوى مثبّت يدويًا (${current.ageRangeAr}).'
                : 'المستوى يتبع عمر الطفل تلقائيًا (${current.ageRangeAr}).',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
          ),
        ],
      ],
    );
  }
}
