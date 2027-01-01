import 'package:material_ui/material_ui.dart';

/// ألوان التصميم v2 — نفس بالِت علّمني (نفس القيم في نسخة الويب).
class AppColors {
  AppColors._();

  static const Color cream = Color(0xFFFBF7EC);
  static const Color paper = Colors.white;
  static const Color ink = Color(0xFF14224A);
  static const Color night = Color(0xFF111A38);
  static const Color inkShadow = Color(0xFF0E1730);

  static const Color sun = Color(0xFFFFD233);
  static const Color bubble = Color(0xFFFF6B6B);
  static const Color aqua = Color(0xFF3E6FC4);
  static const Color leaf = Color(0xFF17A97C);
  static const Color tangerine = Color(0xFFFF9E3D);
  static const Color grape = Color(0xFFB4A4EE);

  /// ألوان كروت الحروف: ٧ ألوان بتلف على الحروف.
  static const List<Color> letterPalette = <Color>[
    Color(0xFFE8503F),
    Color(0xFFF08A1E),
    Color(0xFF12B5B0),
    Color(0xFF3E6FC4),
    Color(0xFF8B5CF6),
    Color(0xFFEE6FA5),
    Color(0xFF14A06F),
  ];

  /// لون كارت الحرف بحسب ترتيبه.
  static Color letterTint(int index) =>
      letterPalette[index % letterPalette.length];
}

/// الظلال الحادة (hard shadows) اللي بتميّز لغة التصميم.
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> hard = <BoxShadow>[
    BoxShadow(color: AppColors.inkShadow, offset: Offset(4, 4)),
  ];
  static const List<BoxShadow> hardSm = <BoxShadow>[
    BoxShadow(color: AppColors.inkShadow, offset: Offset(2, 2)),
  ];
  static const List<BoxShadow> hardLg = <BoxShadow>[
    BoxShadow(color: AppColors.inkShadow, offset: Offset(7, 7)),
  ];
  static const List<BoxShadow> none = <BoxShadow>[];
}

/// ثيم التطبيق: خط عربي مضمّن، حدود سميكة، وظلال حادة.
class AppTheme {
  AppTheme._();

  static const String fontFamily = 'AppUI';

  /// [extraFallback] بيضيف خطوط احتياطية بعد Roboto — بيستخدمه اختبار
  /// البروفات عشان يحمّل خط إيموجي، فالإيموجي يبان في الصور المرسومة.
  static ThemeData light({List<String> extraFallback = const <String>[]}) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.bubble,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.bubble,
      secondary: AppColors.sun,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
    );

    const TextTheme textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
        height: 1.3,
      ),
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w900,
        color: AppColors.ink,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: AppColors.ink,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF6B6A87),
        height: 1.5,
      ),
      labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      // النصوص اللاتينية (English) بتقع على Roboto المضمّن لو مفيش حرف في خط العربي.
      fontFamilyFallback: <String>['Roboto', ...extraFallback],
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: textTheme,
      visualDensity: VisualDensity.comfortable,
      splashFactory: NoSplash.splashFactory,
      cardTheme: const CardThemeData(
        color: AppColors.paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: AppColors.ink, width: 3),
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.paper,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
          side: BorderSide(color: AppColors.ink, width: 3),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cream,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.ink, width: 3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.sun,
          foregroundColor: AppColors.ink,
          minimumSize: const Size.fromHeight(54),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: AppColors.ink, width: 3),
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
        ),
        iconTheme: IconThemeData(color: AppColors.ink),
      ),
    );
  }
}
