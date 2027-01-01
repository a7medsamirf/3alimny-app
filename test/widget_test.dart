import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kids_edu_app/app.dart';
import 'package:kids_edu_app/core/services/ads/no_ads_adapter.dart';
import 'package:kids_edu_app/core/services/service_providers.dart';
import 'package:kids_edu_app/core/services/storage/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يبني التطبيق كاملًا مع تخزين وهمي وإعلانات معطّلة.
///
/// هذا هو أثر فصل الخدمات خلف واجهات: الاختبار يستبدل التخزين والإعلانات دون
/// لمس أي شاشة أو أي مكتبة خارجية.
Future<void> pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        storagePortProvider.overrideWithValue(LocalStorageService(prefs)),
        adPortProvider.overrideWithValue(const NoAdsAdapter()),
      ],
      child: const KidsEduApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('أول تشغيل: نافذة الترحيب ثم الشاشة الرئيسية باسم الطفل',
      (WidgetTester tester) async {
    await pumpApp(tester);

    // نافذة الترحيب تظهر تلقائيًا في أول تشغيل.
    expect(find.text('أهلًا بك!'), findsOneWidget);
    expect(find.text('يلا نبدأ'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'يوسف');
    await tester.tap(find.text('يلا نبدأ').last);
    await tester.pumpAndSettle();

    // بعد الحفظ يظهر الترحيب بالاسم وبطاقات الأقسام.
    expect(find.textContaining('يوسف'), findsWidgets);
    expect(find.text('مسارات التعلّم'), findsOneWidget);
    expect(find.text('العربي'), findsOneWidget);
    expect(find.text('اليوسي ماس'), findsOneWidget);
  });

  testWidgets('تبديل الصعوبة يحدّث ملخص الأقسام فورًا',
      (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField).first, 'مريم');
    // اختيار عمر 4 سنوات ← المستوى السهل.
    await tester.tap(find.widgetWithText(ChoiceChip, '4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('يلا نبدأ').last);
    await tester.pumpAndSettle();

    expect(find.text('عمود واحد'), findsOneWidget);

    // التبديل إلى "صعب" يغيّر ملخص القسم فورًا إلى 12 بطاقة.
    final Finder hardButton = find.text('صعب');
    await tester.ensureVisible(hardButton);
    await tester.pumpAndSettle();
    await tester.tap(hardButton);
    await tester.pumpAndSettle();
    expect(find.text('3 أعمدة'), findsOneWidget);
  });

  testWidgets('كل بطاقة قسم تفتح شاشتها عبر الراوتر',
      (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byType(TextField).first, 'عمر');
    await tester.tap(find.text('يلا نبدأ').last);
    await tester.pumpAndSettle();

    // بطاقة "اليوسي ماس" ← شاشة القسم (المعداد).
    final Finder ucMasCard = find.text('اليوسي ماس');
    await tester.ensureVisible(ucMasCard);
    await tester.pumpAndSettle();
    await tester.tap(ucMasCard);
    await tester.pumpAndSettle();
    expect(find.text('العدد على المعداد'), findsOneWidget);

    // رجوع إلى الشاشة الرئيسية.
    final NavigatorState navigator =
        tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('مسارات التعلّم'), findsOneWidget);
  });
}
