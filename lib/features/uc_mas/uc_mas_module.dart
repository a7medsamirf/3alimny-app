import 'package:material_ui/material_ui.dart';

import '../../core/app/app_module.dart';
import '../../core/app/section_descriptor.dart';
import '../../core/domain/difficulty_config.dart';
import 'presentation/screens/uc_mas_screen.dart';

/// وحدة قسم "اليوسي ماس والحساب الذهني".
class UcMasModule implements AppModule {
  const UcMasModule();

  @override
  SectionDescriptor get section => const SectionDescriptor(
        key: 'ucmas',
        titleAr: 'اليوسي ماس',
        subtitleAr: 'عداد سوروبان وحساب ذهني',
        icon: Icons.calculate_rounded,
        color: Color(0xFFFF9E3D),
      );

  @override
  Widget buildScreen(BuildContext context) => const UcMasScreen();

  @override
  String homeSummary(DifficultyConfig config) => config.sorobanColumns == 1
      ? 'عمود واحد'
      : '${config.sorobanColumns} أعمدة';
}
