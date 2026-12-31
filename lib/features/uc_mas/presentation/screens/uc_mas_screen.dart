import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/responsive.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../widgets/soroban_abacus.dart';

/// قسم اليوسي ماس والحساب الذهني.
///
/// المرحلة الأولى تعرض المعداد التفاعلي بعدد أعمدة يتبع الصعوبة. تمارين
/// الحساب الذهني المتدرجة (بمؤقت وأسئلة متسلسلة) تأتي في المرحلة الثانية،
/// لكن الإعدادات الجاهزة لها موجودة في [DifficultyConfig] (maxOperand،
/// mentalMathSeconds، allowSubtraction).
class UcMasScreen extends ConsumerStatefulWidget {
  const UcMasScreen({super.key});

  @override
  ConsumerState<UcMasScreen> createState() => _UcMasScreenState();
}

class _UcMasScreenState extends ConsumerState<UcMasScreen> {
  int _value = 0;
  int _generation = 0;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DifficultyConfig config = ref.watch(difficultyConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('اليوسي ماس'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 12),
            child: Center(
              child: Chip(
                label: Text(config.level.labelAr),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: context.horizontalPadding,
          vertical: 8,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: <Widget>[
                        Text('العدد على المعداد',
                            style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 4),
                        Text(
                          '$_value',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 44,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SorobanAbacus(
                  key: ValueKey<String>(
                    'abacus-$_generation-${config.sorobanColumns}',
                  ),
                  columns: config.sorobanColumns,
                  onChanged: (int value) => setState(() => _value = value),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _generation++;
                          _value = 0;
                        }),
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('تصفير'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Chip(
                        label: Text(
                          config.sorobanColumns == 1
                              ? 'عمود واحد'
                              : '${config.sorobanColumns} أعمدة',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Card(
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.4,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('كيف أستخدم المعداد؟',
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Text(
                          '• الخرزة العلوية تساوي ٥، وكل خرزة سفلية تساوي ١.\n'
                          '• المس الخرزات باللمس أو بالماوس لتمثيل العدد.\n'
                          '• كل عمود خانة: آحاد، عشرات، مئات. عدد الأعمدة '
                          'يزيد مع مستوى الصعوبة.',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
