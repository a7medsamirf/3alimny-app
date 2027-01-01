import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_edu_app/core/services/ads/no_ads_adapter.dart';
import 'package:kids_edu_app/core/services/audio/clip_audio_service.dart';
import 'package:kids_edu_app/core/services/service_providers.dart';
import 'package:kids_edu_app/core/services/storage/local_storage_service.dart';
import 'package:kids_edu_app/core/theme/app_theme.dart';
import 'package:kids_edu_app/features/colors/presentation/screens/coloring_screen.dart';
import 'package:kids_edu_app/features/games/domain/game_catalog.dart';
import 'package:kids_edu_app/features/games/domain/quiz_models_v2.dart';
import 'package:kids_edu_app/features/games/domain/game_questions_b2.dart' as q2;
import 'package:kids_edu_app/features/games/domain/game_questions_b3.dart' as q3;
import 'package:kids_edu_app/features/games/domain/game_questions_b4.dart' as q4;
import 'package:kids_edu_app/features/games/presentation/screens/color_cards_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/color_train_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/dots_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/find_letter_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/listen_choose_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/match_letter_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/music_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/numpad_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/order_letters_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/puzzle_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/tap_count_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/trace_screen.dart';
import 'package:kids_edu_app/features/games/presentation/screens/word_spell_screen.dart';
import 'package:kids_edu_app/features/games/presentation/widgets/game_icons.dart';
import 'package:kids_edu_app/features/games/presentation/widgets/quiz_shell_v2.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// كل لعبة متعملة لازم تفتح من غير استثناء — دي الألعاب اللي كانت «قريباً»
/// في الريبو وبقت شغالة بعد النقل.
class _SilentAudio extends ClipAudioService {
  @override
  Future<void> play(String clip) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'child_profile_v1': '{"name":"يوسف","age":6,"difficulty_override":null}',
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

Widget _quiz(String key, String title, QuestionBuilder builder) => QuizGameScreen(
      gameKey: key,
      title: title,
      icon: gameIcon(key),
      builder: builder,
    );

void main() {
  test('كل الألعاب في الكتالوج بقت شغالة', () {
    expect(gameCatalog.length, 37);
    expect(readyGames.length, 37);
  });

  final Map<String, Widget Function()> screens = <String, Widget Function()>{
    'color_cards': ColorCardsScreen.new,
    'color_train': ColorTrainScreen.new,
    'dots': DotsScreen.new,
    'find_letter': FindLetterScreen.new,
    'listen_choose': ListenChooseScreen.new,
    'match_letter': MatchLetterScreen.new,
    'music': MusicScreen.new,
    'numpad': NumpadScreen.new,
    'order_letters': OrderLettersScreen.new,
    'puzzle': PuzzleScreen.new,
    'tap_count': TapCountScreen.new,
    'trace': () => const TraceScreen(numbers: false),
    'ntrace': () => const TraceScreen(numbers: true),
    'word': () => const WordSpellScreen(spell: false),
    'spell': () => const WordSpellScreen(spell: true),
    'coloring': ColoringScreen.new,
    'quiz_sizecmp': () => _quiz('sizecmp', 'الكبير والصغير', q2.buildSizeCompare),
    'quiz_shapes': () => _quiz('shapes', 'الأشكال', q2.buildShapes),
    'quiz_countmatch':
        () => _quiz('countmatch', 'وصّل الرقم', q2.buildCountMatch),
    'quiz_animalsound':
        () => _quiz('animalsound', 'اسمع الصوت', q2.buildAnimalSound),
    'quiz_wordpic': () => _quiz('wordpic', 'حرف وكلمة', q2.buildWordPic),
    'quiz_wildfarm': () => _quiz('wildfarm', 'البرية والمزرعة', q2.buildWildFarm),
    'quiz_babymatch': () => _quiz('babymatch', 'الأم وصغيرها', q2.buildBabyMatch),
    'quiz_balloons': () => _quiz('balloons', 'بالونات الأرقام', q3.buildBalloons),
    'quiz_position': () => _quiz('position', 'الحرف فين؟', q4.buildPosition),
    'quiz_mix': () => _quiz('quiz', 'امتحان صغير', q4.buildQuizMix),
    'quiz_firstsound': () => _quiz('firstsound', 'أول صوت', q4.buildFirstSound),
    'quiz_soundhunt': () => _quiz('soundhunt', 'صوت الحرف', q4.buildSoundHunt),
  };

  for (final MapEntry<String, Widget Function()> entry in screens.entries) {
    testWidgets('بيفتح من غير استثناء: ${entry.key}',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      final ProviderContainer container = await _container();
      await tester.pumpWidget(_wrap(container, entry.value()));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }
}
