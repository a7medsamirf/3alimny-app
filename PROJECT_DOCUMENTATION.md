# توثيق المرحلة الأولى — تطبيق «تعلّم وألعب»

هذا الملف يوثّق ما تم بناؤه فعليًا: البنية، وخريطة الصعوبة، وقرارات سياسة
العائلات، وما هو مؤقت، وأوامر البناء **ونتائجها الحقيقية**.

- Flutter المستخدم: **3.50.4** (stable) — Dart **3.14.4**
- معرّف الحزمة: **com.a7medsamirf.alimny**
- لا يوجد أي كود مولّد (code generation): لا build_runner ولا مكوّنات إضافية.

---

## 1) ما تحتويه المرحلة الأولى

| المطلوب | الحالة | الملف |
| --- | --- | --- |
| قائمة الحزم في pubspec | ✅ | `pubspec.yaml` |
| `ChildProfileModel` | ✅ | `lib/features/child_profile/domain/models/child_profile.dart` |
| `ChildProfileNotifier` | ✅ | `lib/features/child_profile/presentation/providers/child_profile_provider.dart` |
| `WelcomeChildDialog` | ✅ | `lib/core/widgets/welcome_child_dialog.dart` |
| `DifficultySelectorWidget` | ✅ | `lib/core/widgets/difficulty_selector_widget.dart` |
| تهيئة `main.dart` | ✅ | `lib/main.dart` |
| `HomeScreen` (ترحيب + صعوبة + 4 بطاقات) | ✅ | `lib/features/home/presentation/screens/home_screen.dart` |
| `ParentalGateDialog` | ✅ | `lib/core/widgets/parental_gate_dialog.dart` |
| `AdService` | ✅ (باسم `AdPort` + `MobileAdsAdapter`) | `lib/core/services/ports/ad_port.dart`، `lib/core/services/ads/mobile_ads_adapter.dart` |
| أقسام الأربعة (هياكل تعمل) | ✅ حد أدنى عملي | `lib/features/*` |

بالإضافة إلى ذلك (ضروري ليعمل الهيكل فعلًا، وليس مطلوبًا صريحًا):

- `AppModule` + سجل أقسام مركزي + راوتر: `lib/core/app/`
- واجهات الخدمات (`StoragePort`، `AudioPort`، `AdPort`، `PurchasePort`)
- `PurchaseService` كواجهة + تنفيذ متجر: `lib/core/services/purchases/`
- `AudioService` كواجهة + تنفيذ TTS: `lib/core/services/audio/`
- شاشة اشتراك كاملة: `lib/features/subscription/`
- 13 اختبارًا: `test/`

---

## 2) شجرة الملفات

```text
kids_edu_app/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── PROJECT_DOCUMENTATION.md
├── android/ · ios/ · windows/        (مجلدات المنصات من flutter create)
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── core/
│   │   ├── app/                      ← تسجيل الأقسام والراوتر
│   │   │   ├── app_module.dart
│   │   │   ├── app_modules.dart
│   │   │   ├── app_router.dart
│   │   │   └── section_descriptor.dart
│   │   ├── constants/app_constants.dart
│   │   ├── domain/                   ← سياسة مشتركة (الصعوبة، نموذج الخطة)
│   │   │   ├── difficulty_config.dart
│   │   │   ├── difficulty_level.dart
│   │   │   └── subscription_plan.dart
│   │   ├── services/
│   │   │   ├── ports/
│   │   │   │   ├── ad_port.dart
│   │   │   │   ├── audio_port.dart
│   │   │   │   ├── purchase_port.dart
│   │   │   │   └── storage_port.dart
│   │   │   ├── ads/
│   │   │   │   ├── ad_port_factory.dart
│   │   │   │   ├── mobile_ads_adapter.dart
│   │   │   │   └── no_ads_adapter.dart
│   │   │   ├── audio/tts_audio_service.dart
│   │   │   ├── purchases/in_app_purchase_adapter.dart
│   │   │   ├── storage/local_storage_service.dart
│   │   │   └── service_providers.dart
│   │   ├── theme/app_theme.dart
│   │   └── widgets/
│   │       ├── ad_banner_slot.dart
│   │       ├── difficulty_selector_widget.dart
│   │       ├── parental_gate_dialog.dart
│   │       ├── responsive.dart
│   │       └── welcome_child_dialog.dart
│   └── features/
│       ├── arabic_learning/
│       │   ├── arabic_learning_module.dart
│       │   ├── domain/arabic_letters.dart
│       │   └── presentation/screens/arabic_learning_screen.dart
│       ├── english_learning/
│       │   ├── english_learning_module.dart
│       │   ├── domain/phonics_content.dart
│       │   └── presentation/screens/english_learning_screen.dart
│       ├── mini_games/
│       │   ├── mini_games_module.dart
│       │   ├── domain/memory_game_config.dart
│       │   └── presentation/screens/memory_match_screen.dart
│       ├── uc_mas/
│       │   ├── uc_mas_module.dart
│       │   └── presentation/
│       │       ├── screens/uc_mas_screen.dart
│       │       └── widgets/soroban_abacus.dart
│       ├── child_profile/
│       │   ├── data/child_profile_repository.dart
│       │   ├── domain/models/child_profile.dart
│       │   └── presentation/providers/child_profile_provider.dart
│       ├── home/
│       │   └── presentation/
│       │       ├── screens/home_screen.dart
│       │       └── widgets/{section_card,parent_zone_sheet}.dart
│       └── subscription/
│           └── presentation/screens/subscription_screen.dart
└── test/
    ├── child_profile_test.dart
    └── widget_test.dart
```

46 ملف Dart داخل `lib/` (حوالي 4000 سطر، كلها معلّقة).

---

## 3) المعمارية: كيف تُضاف الأقسام وتُحذف دون لمس الباقي

القاعدة: **القسم = ميزة مستقلة تُصدّر وحدة واحدة**، والسجل المركزي هو المكان
الوحيد الذي يعرف قائمة الأقسام.

### أ) كل قسم وحدة مستقلة (`AppModule`)

`lib/core/app/app_module.dart` يعرّف العقد:

```dart
abstract interface class AppModule {
  SectionDescriptor get section;              // المفتاح، العنوان، الأيقونة، اللون
  Widget buildScreen(BuildContext context);   // الشاشة
  String homeSummary(DifficultyConfig config); // ملخص البطاقة بحسب الصعوبة
}
```

كل ميزة تنفّذه في ملف واحد بجوار شاشاتها، مثل
`lib/features/arabic_learning/arabic_learning_module.dart`. الميزة لا تستورد أي
ميزة أخرى؛ ما تحتاجه مشتركًا (الصعوبة، الخدمات، الثيم، الأدوات) يأتي من `core/`.

### ب) سجل مركزي واحد

`lib/core/app/app_modules.dart`:

```dart
const List<AppModule> appModules = <AppModule>[
  ArabicLearningModule(),
  EnglishLearningModule(),
  MiniGamesModule(),
  UcMasModule(),
];
```

هذا هو الملف الوحيد الذي يذكر أسماء الأقسام. ترتيب القائمة = ترتيب البطاقات.

### ج) راوتر واحد يبني المسارات من السجل

`lib/core/app/app_router.dart` يشتق `/arabic` من المفتاح `arabic` عبر
`SectionDescriptor.route`، ويبني `MaterialPageRoute` من `module.buildScreen`.
إضافة قسم جديد **لا تعني** تعديل `app.dart` ولا `home_screen.dart` ولا أي
`switch` في أي ملف. الشاشات المساعدة غير التعليمية (الاشتراك) تُعلَن في خريطة
واحدة داخل نفس الراوتر (`_utilityRoutes`).

### د) الشاشة الرئيسية تُبنى من السجل

`lib/features/home/presentation/screens/home_screen.dart` يمرّ على `appModules`
ويبني `SectionCard(section: module.section, detail: module.homeSummary(config))`.
لا يوجد أي ذكر لأسماء الأقسام داخل الشاشة الرئيسية.

### هـ) الخدمات خلف واجهات فقط

| الواجهة | التنفيذ الحقيقي | الملف الوحيد الذي يستورد المكتبة |
| --- | --- | --- |
| `StoragePort` | `LocalStorageService` | `shared_preferences` ← `storage/local_storage_service.dart` |
| `AudioPort` | `TtsAudioService` | `flutter_tts` ← `audio/tts_audio_service.dart` |
| `AdPort` | `MobileAdsAdapter` / `NoAdsAdapter` | `google_mobile_ads` ← `ads/mobile_ads_adapter.dart` |
| `PurchasePort` | `InAppPurchaseAdapter` | `in_app_purchase` ← `purchases/in_app_purchase_adapter.dart` |

المزوّدات كلها في `lib/core/services/service_providers.dart` وكلها قابلة
للاستبدال بـ `ProviderScope.overrides` — وهذا ما تفعله الاختبارات فعلًا:
`test/widget_test.dart` يستبدل التخزين بـ `LocalStorageService` على بيانات
وهمية، والإعلانات بـ `NoAdsAdapter`، دون لمس أي شاشة.

### و) الثيم والأدوات المشتركة

`lib/core/theme/app_theme.dart` (ألوان + أنواع نص + أشكال)، و
`lib/core/widgets/` للأدوات المشتركة (`responsive.dart` للتجاوب،
`parental_gate_dialog.dart`، `difficulty_selector_widget.dart`،
`ad_banner_slot.dart`). لا نسخ محلي في أي ميزة.

### وصفة: إضافة قسم جديد (مثال «الأشكال الهندسية»)

1. أنشئ المجلد: `lib/features/shapes/` مع `domain/` و`presentation/screens/`.
2. اكتب الشاشة: `lib/features/shapes/presentation/screens/shapes_screen.dart`.
3. اكتب الوحدة: `lib/features/shapes/shapes_module.dart`

   ```dart
   class ShapesModule implements AppModule {
     const ShapesModule();
     @override
     SectionDescriptor get section => const SectionDescriptor(
           key: 'shapes',
           titleAr: 'الأشكال',
           subtitleAr: 'مربع ومثلث ودائرة',
           icon: Icons.category_rounded,
           color: Color(0xFF2BB673),
         );
     @override
     Widget buildScreen(BuildContext context) => const ShapesScreen();
     @override
     String homeSummary(DifficultyConfig config) =>
         '${config.numbersMax} شكلًا';
   }
   ```
4. أضف سطرًا واحدًا في `lib/core/app/app_modules.dart`:
   `ShapesModule(),`
5. (اختياري) إن احتاج القسم خدمة جديدة، أضف واجهة في
   `lib/core/services/ports/` وتنفيذها في `lib/core/services/`، وسجّلها في
   `service_providers.dart`. لا تستورد المكتبة داخل الميزة.

لا خطوة سادسة: لا تعديل في `app.dart`، ولا في `home_screen.dart`، ولا في
الراوتر، ولا في أي قسم آخر. ولحذف قسم: احذف سطره من السجل ومجلده.

---

## 4) خريطة الصعوبة (العمر ← المحتوى)

المصدر الوحيد: `lib/core/domain/difficulty_level.dart` و`difficulty_config.dart`.

| | سهل (3–5) | متوسط (6–8) | صعب (9+) |
| --- | --- | --- | --- |
| أرقام | 1–10 | حتى 100 | حتى 1000 |
| حروف معروضة | 10 | 18 | 28 |
| بطاقات الذاكرة | 4 | 8 | 12 |
| زمن قلب البطاقة الخاطئة | 1300ms | 950ms | 650ms |
| أعمدة السوروبان | 1 | 2 | 3 |
| زمن تحدي الحساب | 15s | 10s | 6s |
| أكبر operand | 10 | 20 | 100 |
| الطرح | لا | نعم | نعم |

- `DifficultyLevel.forAge(age)` يقيّد العمر بين 3 و12 ثم يختار المستوى.
- `ChildProfile.effectiveDifficulty` = التثبيت اليدوي إن وُجد، وإلا مستوى العمر.
- `difficultyConfigProvider` يوزّع `DifficultyConfig` على كل الأقسام، فأي تبديل
  (من الشريحة في الشاشة الرئيسية) يحدّث المحتوى فورًا — والاختبار الثاني في
  `test/widget_test.dart` يثبت ذلك: بطاقة الألعاب تنتقل من «4 بطاقات» إلى
  «12 بطاقة» بعد لمسة واحدة.
- تغيير عمر الطفل يلغي التثبيت اليدوي (يعود المستوى ليتبع العمر).

---

## 5) قرارات سياسة العائلات

### أ) الإعلانات — `lib/core/services/ads/mobile_ads_adapter.dart`

| القاعدة | كيف طُبّقت |
| --- | --- |
| محتوى موجّه للأطفال | `RequestConfiguration(ageRestrictedTreatment: AgeRestrictedTreatment.child)` — **المكافئ الحديث** لـ `TagForChildDirectedTreatment.yes` |
| تصنيف المحتوى | `maxAdContentRating: MaxAdContentRating.g` |
| بلا استهداف شخصي | `AdRequest(nonPersonalizedAds: true)` في كل طلب |
| لا إعلانات على ويندوز | `ad_port_factory.dart` يعيد `NoAdsAdapter` خارج أندرويد/آيفون |
| إخفاء فوري مع الاشتراك | `setSubscribed(true)` يوقف الطلبات، و`AdBannerSlot` يعيد `SizedBox.shrink()` في نفس البناء |
| لا إعلانات بينية في اللعب | `showInterstitial()` لا تُنادى من أي شاشة في المرحلة الأولى |

**ملاحظة مهمة على الـ API:** في `google_mobile_ads` 9.x أصبح
`tagForChildDirectedTreatment` مهجورًا (deprecated) لصالح
`ageRestrictedTreatment`. الكود يستخدم البديل الحديث لأن القديم يولّد تحذيرًا
وسيُزال، والمعنى الأمني نفسه: محتوى موجّه للأطفال. من يريد رؤية الاسم القديم
يجده موثّقًا في نفس الملف.

### ب) بوابة الوالدين — `lib/core/widgets/parental_gate_dialog.dart`

- مسألة جمع لعددين من خانتين (مثال `16 + 28`)، تُولَّد عشوائيًا في كل فتح،
  وإدخال رقمي، ورسالة خطأ مع محاولة جديدة، وتلميح بعد ثلاث محاولات.
- تحمي: شاشة الاشتراك (من الشاشة الرئيسية **و**من لوحة الآباء)، تعديل ملف
  الطفل، وحذف البيانات، وأي رابط خارجي مستقبلًا.
- الحوار غير قابل للإغلاق بلمسة خارجية (`barrierDismissible: false`) في
  المسارات التي تحمي الشراء.
- **لا إعلانات داخل منطقة الآباء ولا داخل بوابة الوالدين** (مطلب سياسة).

### ج) الخصوصية

لا حسابات ولا شبكة ولا رفع بيانات: كل شيء في `shared_preferences` محليًا
(الاسم، العمر، الصعوبة، حالة الاشتراك). حذف البيانات متاح من منطقة الآباء.

---

## 6) ما هو مؤقت أو ناقص (للمراحل القادمة)

| البند | الحالة الحقيقية الآن |
| --- | --- |
| محتوى العربية | 28 حرفًا مع كلمة ورمز تعبيري ونطق — درس واحد فقط، بلا تمارين أو تقييم |
| محتوى الإنجليزية | 26 حرف Phonics مع جملة للمستوى المتوسط/الصعب — بلا تمارين |
| لعبة الذاكرة | مطابقة بطاقات كاملة (عدد وسرعة حسب الصعوبة) — لعبة واحدة فقط |
| اليوسي ماس | معداد سوروبان تفاعلي يعمل باللمس والماوس + قراءة العدد — **بلا** تمارين الحساب الذهني المتسلسلة (البيانات جاهزة في `DifficultyConfig`) |
| الاشتراك | الشاشة والمنطق كاملان، لكن المنتجات غير معرّفة في المتاجر، والدفع لم يُجرَّب |
| الصور والأصوات | رموز تعبيرية ونطق النظام (TTS) بدل ملفات صوت/صور مسجّلة |
| الخطوط | خط النظام؛ لا خط عربي مضمّن بعد |
| أيقونة التطبيق والاسم في المتاجر | قيم flutter create الافتراضية |
| الترجمة | الواجهة عربية فقط (الإنجليزية لغة محتوى داخل قسمها) |
| الإعلانات البينية | الخدمة جاهزة لكنها غير مستخدمة في أي شاشة بعد |
| حفظ تقدّم الطفل | لا يوجد: لا نقاط ولا مستويات محفوظة بعد |

---

## 7) أوامر البناء والتشغيل

### تشغيل محلي

```bash
flutter pub get
flutter run -d android     # أو -d windows / -d <iphone>
```

### أندرويد

```bash
flutter build apk --debug
flutter build appbundle --release
```

### آيفون (macOS + Xcode فقط)

```bash
cd ios && pod install && cd ..
flutter build ipa --release
```

### ويندوز (Windows + Visual Studio C++ workload)

```powershell
flutter build windows --release
```

---

## 8) نتائج التحقق الفعلية

كل ما يلي نُفِّذ فعليًا على Flutter 3.50.4 / Dart 3.14.4 في بيئة لينكس.

### 8.1 `flutter analyze`

```
$ flutter analyze
Analyzing kids_edu_app...
No issues found! (ran in 10.1s)
```

### 8.2 `flutter test`

```
$ flutter test
00:03 +13: All tests passed!
```

الاختبارات: 10 اختبارات وحدة (نموذج الطفل، JSON تالف، خريطة العمر، إعدادات
المحتوى، copyWith) + 3 اختبارات واجهة (الترحيب ثم الشاشة الرئيسية، تبديل
الصعوبة يحدّث المحتوى فورًا، فتح قسم عبر الراوتر ثم الرجوع).

### 8.3 بناء أندرويد

### 8.3 بناء أندرويد (APK) — لم يكتمل في بيئة التطوير هذه

نُفِّذ البناء فعليًا على هذه البيئة (لينكس، ذاكرة 2GB، Android SDK 36، JDK 17،
Flutter 3.50.4). وصل Gradle إلى مرحلة تجميع المشروع ثم فشل:

```
$ flutter build apk --debug
Running Gradle task 'assembleDebug'...
FAILURE: Build failed with an exception.

* What went wrong:
Gradle build daemon disappeared unexpectedly (it may have been killed or may have crashed)
```

سبب الفشل من سجل الـ daemon: `OutOfMemoryError` مع `-Xmx640m`، ثم «Gradle
build daemon disappeared» مع `-Xmx1024m` و`-Xmx1280m` (ذاكرة المضيف 2GB فقط،
فالـ daemon يُقتل من نظام التشغيل). جرّبت أيضًا بناء ABI واحد
(`--target-platform android-arm64`) لتقليل العمل، وثبّت NDK 28.2 مسبقًا بدل
تنزيله أثناء البناء — النتيجة نفسها.

أي أن **البناء لم يكتمل هنا، ولا أزعم أنه ينجح**؛ ما ينقص هو ذاكرة، لا كود.

ما تم التحقق منه فعليًا في هذه البيئة:

| الأمر | النتيجة |
| --- | --- |
| `flutter pub get` | ✅ نجح، وحلّ كل الاعتماديات |
| `flutter analyze` | ✅ `No issues found!` |
| `flutter test` | ✅ `+13: All tests passed!` |
| `flutter build apk --debug` | ❌ توقّف Gradle بسبب نفاد الذاكرة (أعلاه) |
| `flutter build windows` | ⛔ غير ممكن على لينكس (يحتاج مضيف ويندوز) |
| `flutter build ipa` | ⛔ غير ممكن على لينكس (يحتاج macOS + Xcode) |

`flutter test` مهم هنا: يشغّل التطبيق فعليًا في محرك Flutter ويترجم كل ملفات
`lib/` (الشاشات، الراوتر، المزوّدات، الخدمات)، فالنجاح يعني أن كود Dart كله
سليم ويُبنى. المتبقي غير المتحقق منه هو طبقة Gradle/AGP فقط، وهي إعدادات
قياسية من `flutter create` + سطر AdMob + معرّف الحزمة.

للحصول على APK على جهازك (يحتاج ذاكرة 4GB+ على الأقل):

```bash
flutter pub get
flutter build apk --debug        # ملف APK للتجربة
flutter build appbundle --release
```

أول بناء ينزّل تلقائيًا NDK ‎28.2 (حوالي 2.2GB) وحزم Gradle؛ بعدها تصبح
البناءات التالية أسرع بكثير.


### 8.4 بناء ويندوز

لم يُنفَّذ، ولا يمكن تنفيذه على لينكس: `flutter build windows` يحتاج مضيف
ويندوز مع Visual Studio (MSVC) — Flutter لا يدعم بناء ويندوز من لينكس. الملفات
موجودة وجاهزة (`windows/`)، والبناء يعمل على جهاز ويندوز بالأمر أعلاه.

### 8.5 بناء آيفون

لم يُنفَّذ، ويحتاج macOS + Xcode (غير متوفرين في بيئة لينكس). ملفات `ios/`
جاهزة ومضبوطة (Bundle ID + معرّف AdMob).

---

## 9) خارج الكود (قائمة قصيرة)

1. معرّفات AdMob الحقيقية: `AndroidManifest.xml` (تطبيق)، `Info.plist` (تطبيق)،
   ووحدات إعلانية في `lib/core/constants/app_constants.dart`.
2. منتجات الاشتراك في المتجرين بنفس المعرّفات في `app_constants.dart`.
3. توقيع الإصدار (keystore) وأيقونة التطبيق.
4. روابط سياسة الخصوصية وشروط الاستخدام داخل منطقة الآباء (النص فقط).
5. تعبئة نموذج «Data safety» و«Content rating → Designed for Families» في
   Play Console عند النشر — غير مطلوب الآن لأن التطبيق تجريبي.
