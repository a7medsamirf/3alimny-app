import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/child_profile/presentation/providers/child_profile_provider.dart';
import '../domain/difficulty_level.dart';
import '../theme/app_theme.dart';
import 'brutal.dart';

/// أداة تبديل مستوى الصعوبة بلغة التصميم v2 (أزرار brutal بحد كحلي وظل حاد).
///
/// تقرأ المستوى الحالي من [difficultyLevelProvider] وتكتب عبر
/// [ChildProfileNotifier.setDifficulty]، فيتحدّث محتوى كل الأقسام فورًا.
class DifficultySelectorWidget extends ConsumerWidget {
  const DifficultySelectorWidget({
    super.key,
    this.showHelperText = true,
    this.compact = false,
  });

  /// إظهار السطر التوضيحي أسفل الأزرار.
  final bool showHelperText;

  /// عرض مضغوط بسطر واحد يناسب الشاشة الرئيسية بدون ازدحام.
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DifficultyLevel current = ref.watch(difficultyLevelProvider);
    final bool isManual = ref.watch(childProfileProvider).hasManualDifficulty;

    final Widget chips = Row(
      children: <Widget>[
        for (int i = 0; i < DifficultyLevel.values.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: _DifficultyChip(
              level: DifficultyLevel.values[i],
              selected: DifficultyLevel.values[i] == current,
              compact: compact,
              onTap: () => ref
                  .read(childProfileProvider.notifier)
                  .setDifficulty(DifficultyLevel.values[i]),
            ),
          ),
        ],
      ],
    );

    if (compact) {
      return Row(
        children: <Widget>[
          const Text(
            'المستوى:',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: chips),
          if (isManual) ...<Widget>[
            const SizedBox(width: 8),
            Tooltip(
              message: 'حسب العمر',
              child: BrutalButton(
                onPressed: () => ref
                    .read(childProfileProvider.notifier)
                    .resetDifficultyToAge(),
                color: AppColors.paper,
                radius: 999,
                borderWidth: 2,
                shadows: AppShadows.hardSm,
                padding: const EdgeInsets.all(6),
                child: const Icon(
                  Icons.restart_alt_rounded,
                  size: 16,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            const Icon(Icons.tune_rounded, size: 19, color: AppColors.ink),
            const SizedBox(width: 8),
            const Text(
              'مستوى الصعوبة',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w900,
                color: AppColors.ink,
              ),
            ),
            const Spacer(),
            if (isManual)
              GestureDetector(
                onTap: () => ref
                    .read(childProfileProvider.notifier)
                    .resetDifficultyToAge(),
                child: const Pill(
                  text: 'حسب العمر ↺',
                  background: AppColors.cream,
                  fontSize: 10.5,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        chips,
        if (showHelperText) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            isManual
                ? 'المستوى مثبّت يدويًا (${current.ageRangeAr}).'
                : 'المستوى يتبع عمر الطفل تلقائيًا (${current.ageRangeAr}).',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0x9914224A),
            ),
          ),
        ],
      ],
    );
  }
}

class _DifficultyChip extends StatelessWidget {
  const _DifficultyChip({
    required this.level,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final DifficultyLevel level;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onTap,
      color: selected ? AppColors.sun : AppColors.paper,
      radius: 999,
      borderWidth: 2.2,
      shadows: selected ? AppShadows.hardSm : AppShadows.none,
      padding: EdgeInsets.symmetric(
        vertical: compact ? 6 : 9,
        horizontal: compact ? 6 : 10,
      ),
      child: Center(
        child: Text(
          level.labelAr,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: compact ? 11.5 : 13,
            fontWeight: FontWeight.w900,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}
