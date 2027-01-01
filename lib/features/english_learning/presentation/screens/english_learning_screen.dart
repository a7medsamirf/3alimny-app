import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/domain/difficulty_config.dart';
import '../../../../core/domain/difficulty_level.dart';
import '../../../child_profile/presentation/providers/child_profile_provider.dart';
import '../../domain/phonics_content.dart';

/// قسم تعليم الإنجليزية.
///
/// هذا القسم **LTR** داخل تطبيق عربي: نلفّ المحتوى بـ [Directionality.ltr]
/// فقط، فيبقى شريط التنقل والواجهة العامة RTL. النطق الإنجليزي عبر
/// [AudioService.speakEnglish]، وعدد البطاقات يتبع مستوى الصعوبة.
class EnglishLearningScreen extends ConsumerWidget {
  const EnglishLearningScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DifficultyConfig config = ref.watch(difficultyConfigProvider);
    final List<PhonicsItem> items =
        phonicsItems.take(config.letterCount).toList(growable: false);
    final bool showSentence = config.level != DifficultyLevel.easy;

    final int columns = switch (context.screenSize) {
      ScreenSize.compact => 2,
      ScreenSize.medium => 3,
      ScreenSize.expanded => 4,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('تعلّم الإنجليزية'),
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
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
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
                    'Tap a card to hear the letter and the word.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: showSentence ? 0.95 : 0.9,
                    ),
                    itemBuilder: (BuildContext context, int index) {
                      final PhonicsItem item = items[index];
                      return _PhonicsCard(
                        item: item,
                        showSentence: showSentence,
                        onTap: () => ref.read(clipAudioProvider).play(
                              'en/letter-${item.letter.toLowerCase()}',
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
      ),
    );
  }
}

/// بطاقة حرف إنجليزي: الحرف، الكلمة، رمزها، وجملة للمستويات المتقدمة.
class _PhonicsCard extends StatelessWidget {
  const _PhonicsCard({
    required this.item,
    required this.showSentence,
    required this.onTap,
  });

  final PhonicsItem item;
  final bool showSentence;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    item.letter,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontSize: 36,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const Spacer(),
                  Text(item.emoji, style: const TextStyle(fontSize: 24)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                item.word,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (showSentence) ...<Widget>[
                const SizedBox(height: 6),
                Expanded(
                  child: Text(
                    item.sentence,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
