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
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_hub_screen.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_letters_screen.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_madd_screen.dart';
import 'package:kids_edu_app/features/arabic_learning/presentation/screens/arabic_numbers_screen.dart';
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
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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

void main() {
  setUpAll(() async {
    await _loadFont('AppUI', <String>['assets/fonts/NotoSansArabic-Bold.ttf']);
    await _loadFont('AppGlyph', <String>['assets/fonts/NotoNaskhArabic-Bold.ttf']);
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
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03-letters.png'),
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
}
