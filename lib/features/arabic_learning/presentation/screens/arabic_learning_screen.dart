import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../../domain/arabic_content.dart' as content;
import '../../domain/arabic_letters.dart';

/// قسم تعليم العربية.
///
/// واجهة RTL كاملة (اتجاه التطبيق الافتراضي)، ونطق صوتي عند لمس أي حرف
/// عبر [AudioService]. عدد الحروف المعروضة يأتي من مستوى الصعوبة الحالي،
/// فتتحدّث القائمة فورًا عند تغيير المستوى من الشاشة الرئيسية.
/// اسم مقطع صوت الحرف المسجّل (assets/audio) من محتوى القسم.
String _clipFor(String letter) {
  for (final content.ArabicLetter item in content.arabicLetters) {
    if (item.letter == letter) return item.audio;
  }
  return '';
}

class ArabicLearningScreen extends ConsumerWidget {
  const ArabicLearningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DifficultyConfig config = ref.watch(difficultyConfigProvider);
    final List<ArabicLetter> letters =
        arabicLetters.take(config.letterCount).toList(growable: false);

    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 3,
      ScreenSize.medium => 4,
      ScreenSize.expanded => 6,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('تعلّم العربية'),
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
                Text(
                  'المستوى ${config.level.labelAr} • ${letters.length} حرفًا',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'المس أي حرف لتسمع نطقه.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: letters.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final ArabicLetter item = letters[index];
                    return _LetterCard(
                      letter: item,
                      onTap: () => ref.read(clipAudioProvider).play(
                            _clipFor(item.letter),
                          ),
                    );
                  },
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

/// بطاقة حرف واحدة: الحرف كبيرًا، ثم الكلمة ورمزها.
class _LetterCard extends StatelessWidget {
  const _LetterCard({required this.letter, required this.onTap});

  final ArabicLetter letter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: FittedBox(
                  child: Text(
                    letter.letter,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontSize: 48,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              Text(letter.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 2),
              FittedBox(
                child: Text(
                  letter.exampleWord,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
