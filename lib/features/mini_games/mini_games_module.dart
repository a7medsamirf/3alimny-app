import 'package:material_ui/material_ui.dart';

import '../../core/app/app_module.dart';
import '../../core/app/section_descriptor.dart';
import '../../core/domain/difficulty_config.dart';
import 'presentation/screens/memory_match_screen.dart';

/// وحدة قسم "الألعاب التفاعلية" (حاليًا: مطابقة البطاقات).
class MiniGamesModule implements AppModule {
  const MiniGamesModule();

  @override
  SectionDescriptor get section => const SectionDescriptor(
        key: 'games',
        titleAr: 'ألعاب تفاعلية',
        subtitleAr: 'مطابقة بطاقات وتحديات',
        icon: Icons.extension_rounded,
        color: Color(0xFFFF8A3D),
      );

  @override
  Widget buildScreen(BuildContext context) => const MemoryMatchScreen();

  @override
  String homeSummary(DifficultyConfig config) {
    // جمع عربي سليم: 3–10 جمع (بطاقات)، و11+ مفرد (بطاقة).
    final int count = config.memoryCardCount;
    return count <= 10 ? '$count بطاقات' : '$count بطاقة';
  }
}
