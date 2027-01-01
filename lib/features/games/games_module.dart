import 'package:material_ui/material_ui.dart';

import '../../core/app/app_module.dart';
import '../../core/app/section_descriptor.dart';
import '../../core/domain/difficulty_config.dart';
import 'presentation/screens/games_hub_screen.dart';

/// وحدة قسم "الألعاب": كتالوج ألعاب علّمني بمحرّك اختيار من متعدد + الذاكرة.
class GamesModule implements AppModule {
  const GamesModule();

  @override
  SectionDescriptor get section => const SectionDescriptor(
        key: 'games',
        titleAr: 'الألعاب',
        subtitleAr: 'ألعاب لتنمية المهارات',
        icon: Icons.extension_rounded,
        color: Color(0xFF17A97C),
      );

  @override
  Widget buildScreen(BuildContext context) => const GamesHubScreen();

  @override
  String homeSummary(DifficultyConfig config) => '٩ ألعاب شغالة';
}
