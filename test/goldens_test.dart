import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_edu_app/app.dart';
import 'package:kids_edu_app/core/services/ads/no_ads_adapter.dart';
import 'package:kids_edu_app/core/services/audio/clip_audio_service.dart';
import 'package:kids_edu_app/core/services/service_providers.dart';
import 'package:kids_edu_app/core/services/storage/local_storage_service.dart';
import 'package:kids_edu_app/core/theme/app_theme.dart';
import 'package:kids_edu_app/features/animals/presentation/screens/animals_screens.dart';
import 'package:kids_edu_app/features/arabic_learning/domain/letter_images.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_hub_screen.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_letters_screen.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_madd_screen.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_numbers_screen.dart';
import 'package:kids_edu_app/features/colors/presentation/screens/colors_screens.dart';
import 'package:kids_edu_app/features/english_learning/presentation/screens/english_hub_screen.dart';
import 'package:kids_edu_app/features/audio_library/presentation/screens/audio_library_screen.dart';
import 'package:kids_edu_app/features/games/domain/game_questions.dart';
import 'package:kids_edu_app/features/fun/presentation/screens/draw_color_screen.dart';
import 'package:kids_edu_app/features/fun/presentation/screens/songs_screen.dart';
import 'package:kids_edu_app/features/fun/presentation/screens/stories_screen.dart';
import 'package:kids_edu_app/features/home/presentation/providers/home_tab_provider.dart';
import 'package:kids_edu_app/features/home/presentation/widgets/app_bottom_bar_shell.dart';
import 'package:kids_edu_app/features/journey/domain/level.dart';
import 'package:kids_edu_app/features/journey/presentation/screens/journey_screen.dart';
import 'package:kids_edu_app/features/journey/presentation/screens/level_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/games_hub_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/memory_game_screen.dart';
import 'package:kids_edu_app/features/games/presentation/widgets/quiz_shell.dart';
import 'package:kids_edu_app/features/parents/presentation/screens/certificate_screen.dart';
import 'package:kids_edu_app/features/parents/presentation/screens/parents_screen.dart';
import 'package:kids_edu_app/features/rewards/presentation/screens/sticker_album_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// بروفات مرسومة فعليًا (golden) بمقاس تليفون ١٠٨٠×١٩٢٠.
///
/// بتتحمّل خطوط التطبيق الحقيقية (Noto Sans Arabic) وأيقونات Material، عشان
/// الصورة تكون قريبة من الشكل اللي الطفل هيشوفه. الرموز التعبيرية (emoji)
/// مش عندها خط في بيئة الاختبار، فبتظهر مربعات فاضية — على الجهاز بتظهر عادي.

Future<void> _loadFont(String family, List<String> paths) async {
  for (final String path in paths) {
    final File file = File(path);
    if (!file.existsSync()) continue;
    final Uint8List bytes = file.readAsBytesSync();
    final FontLoader loader = FontLoader(family)
      ..addFont(Future<ByteData>.value(ByteData.view(bytes.buffer)));
    await loader.load();
    return;
  }
}

/// صوت صامت في الاختبارات: مفيش إضافات صوت في بيئة flutter test.
class _SilentAudio extends ClipAudioService {
  @override
  Future<void> play(String clip) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

const String _fontsDir = '/tmp/sdk/flutter/bin/cache/artifacts/material_fonts';

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'child_profile_v1': '{"name":"يوسف","age":6,"difficulty_override":null}',
    'arabic_heard_letter_1': true,
    'arabic_heard_letter_2': true,
    'arabic_heard_letter_3': true,
    'arabic_heard_letter_4': true,
    'arabic_heard_letter_5': true,
    'games_progress_v1':
        '{"stars":12,"plays":{"odd":2,"memory":1,"seq":1},"days":["2026-12-29","2026-12-30","2026-12-31"]}',
    'english_heard_letter_1': true,
    'english_heard_letter_2': true,
    'journey_progress_v1': '{"letters-1":true,"letters-2":true,"madd-1":true}',
  });
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  return ProviderContainer(
    overrides: [
      storagePortProvider.overrideWithValue(LocalStorageService(prefs)),
      adPortProvider.overrideWithValue(const NoAdsAdapter()),
      clipAudioProvider.overrideWithValue(_SilentAudio()),
    ],
  );
}

Widget _wrap(ProviderContainer container, Widget child) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(extraFallback: const <String>['AppEmoji']),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (BuildContext context, Widget? inner) {
        if (inner == null) return const SizedBox.shrink();
        return AppBottomBarShell(child: inner);
      },
      home: child,
    ),
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}


/// صور كلمات الحروف بتتحوّل لـui.Image بشكل async، فبروفة من غير تسخين
/// بتطلع من غير الصور. بنسخّنها هنا قبل ما نلتقط البروفة.
Future<void> _warmLetterImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    final BuildContext context = tester.element(find.byType(MaterialApp));
    for (final String asset in letterImageAssets.values) {
      await precacheImage(AssetImage(asset), context);
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await _loadFont('AppUI', <String>['assets/fonts/NotoSansArabic-Bold.ttf']);
    await _loadFont('AppGlyph', <String>['assets/fonts/NotoNaskhArabic-Bold.ttf']);
    // خط إيموجي في بيئة الرسم: من غيره الإيموجي بيطلع مربعات فاضية في البروفات
    // (على أندرويد و iOS النظام فيه خط إيموجي، فالمشكلة في المعاينة بس).
    await _loadFont('AppEmoji', <String>['test/fonts/NotoEmoji.ttf']);
    await _loadFont('MaterialIcons', <String>[
      '$_fontsDir/MaterialIcons-Regular.otf',
      'E:/MyWork/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    await _loadFont('Roboto', <String>[
      'assets/fonts/Roboto-Bold.ttf',
      '$_fontsDir/Roboto-Regular.ttf',
      '$_fontsDir/Roboto-Medium.ttf',
      '$_fontsDir/Roboto-Bold.ttf',
    ]);
  });

  testWidgets('golden: الشاشة الرئيسية', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KidsEduApp(),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(KidsEduApp),
      matchesGoldenFile('goldens/01-home.png'),
    );

    // نفس الشاشة بعد التمرير: مسارات التعلّم + الدخول السريع + كارت الاشتراك.
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -560),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(KidsEduApp),
      matchesGoldenFile('goldens/01b-home-scrolled.png'),
    );
  });

  testWidgets('golden: تبويب المرح', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    container.read(homeTabProvider.notifier).select(1);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const KidsEduApp(),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(KidsEduApp),
      matchesGoldenFile('goldens/13-fun-tab.png'),
    );
  });

  testWidgets('golden: قصص مصورة', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    container.read(homeTabProvider.notifier).select(1);
    await tester.pumpWidget(_wrap(container, const StoriesScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/14-stories.png'),
    );
  });

  testWidgets('golden: أناشيد وأغاني', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    container.read(homeTabProvider.notifier).select(1);
    await tester.pumpWidget(_wrap(container, const SongsScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/15-songs.png'),
    );
  });

  testWidgets('golden: ارسم ولون', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    container.read(homeTabProvider.notifier).select(1);
    await tester.pumpWidget(_wrap(container, const DrawColorScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/16-draw-color.png'),
    );
  });

  testWidgets('golden: قسم العربي', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, const ArabicHubScreen()),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02-arabic-hub.png'),
    );
  });

  testWidgets('golden: شاشة الحروف', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, const ArabicLettersScreen()),
    );
    await tester.pumpAndSettle();
    await _warmLetterImages(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-letters.png'),
    );
  });

  testWidgets('golden: تفاصيل حرف', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, const LetterDetailScreen(index: 0)),
    );
    await tester.pumpAndSettle();
    await _warmLetterImages(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03b-letter-detail.png'),
    );
  });











  testWidgets('golden: شاشة رقم', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, const NumberDetailScreen(index: 7)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04-number.png'),
    );
  });

  testWidgets('golden: شاشة مد', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, const MaddDetailScreen(index: 0)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05-madd.png'),
    );
  });

  testWidgets('golden: شاشة الألعاب', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const GamesHubScreen()));
    await tester.runAsync(() async {
      final BuildContext ctx = tester.element(find.byType(GamesHubScreen));
      for (final String asset in const <String>[
        'assets/images/games/detective_monkey.png',
        'assets/images/games/memory_cards.png',
        'assets/images/games/patterns.png',
        'assets/images/games/tracing_pencil.png',
        'assets/images/games/letter_match_puzzle.png',
        'assets/images/games/size_compare.png',
      ]) {
        await precacheImage(AssetImage(asset), ctx);
      }
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/13-games-hub.png'),
    );
  });

  testWidgets('golden: لعبة المختلف', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(
        container,
        QuizGameScreen(
          gameKey: 'odd',
          title: 'المختلف',
          emoji: '🔍',
          builder: buildOdd,
          totalRounds: 6,
          seed: 7,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/14-game-odd.png'),
    );
  });

  testWidgets('golden: لعبة الذاكرة', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, const MemoryGameScreen(seed: 3, demoReveal: true)),
    );
    await tester.runAsync(() async {
      final BuildContext ctx = tester.element(find.byType(MemoryGameScreen));
      await precacheImage(
        const AssetImage('assets/images/games/smiling_apple.png'),
        ctx,
      );
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/15-memory.png'),
    );
  });

  testWidgets('golden: ألبوم الستيكرات', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const StickerAlbumScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/16-stickers.png'),
    );
  });

  testWidgets('golden: تقرير الأهل', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const ParentsScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/17-parents.png'),
    );
  });

  testWidgets('golden: شهادة التقدّم', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const CertificateScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/18-certificate.png'),
    );
  });

  testWidgets('golden: مكتبة الصوت', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const AudioLibraryScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/19-audio-library.png'),
    );
  });

  testWidgets('golden: رحلتي', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const JourneyScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/20-journey.png'),
    );
  });

  testWidgets('golden: مستوى الحروف', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(
      _wrap(container, LevelScreen(level: levels.first)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/21-level.png'),
    );
  });

  testWidgets('golden: الحيوانات', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const AnimalsScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/11-animals.png'),
    );
  });

  testWidgets('golden: الألوان', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const ColorsScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/09-colors.png'),
    );
  });

  testWidgets('golden: هب الإنجليزي', (WidgetTester tester) async {
    _phone(tester);
    final ProviderContainer container = await _container();
    await tester.pumpWidget(_wrap(container, const EnglishHubScreen()));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06-english-hub.png'),
    );
  });
}
