import 'app_module.dart';
import '../../features/arabic_learning/arabic_learning_module.dart';
import '../../features/english_learning/english_learning_module.dart';
import '../../features/mini_games/mini_games_module.dart';
import '../../features/uc_mas/uc_mas_module.dart';

/// **السجل المركزي للأقسام** — المكان الوحيد الذي تُعلَن فيه الأقسام.
///
/// إضافة قسم جديد = سطر واحد هنا + مجلد الميزة الخاص به. حذف قسم = حذف سطره
/// (ومجلده). لا تُعدَّل الشاشة الرئيسية ولا الراوتر ولا أي قسم آخر.
///
/// الترتيب هنا هو ترتيب البطاقات في الشاشة الرئيسية.
const List<AppModule> appModules = <AppModule>[
  ArabicLearningModule(),
  EnglishLearningModule(),
  MiniGamesModule(),
  UcMasModule(),
];

/// فهرس المفاتيح لبناء المسارات بسرعة.
final Map<String, AppModule> appModulesByKey = <String, AppModule>{
  for (final AppModule module in appModules) module.section.key: module,
};
