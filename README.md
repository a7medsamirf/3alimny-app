# تعلّم وألعب — هيكل تطبيق أطفال تعليمي (Flutter)

هيكل أساسي (Boilerplate) لتطبيق تعليمي تفاعلي للأطفال يعمل بكود واحد على
**أندرويد** و**آيفون** و**ويندوز**، مبني بمعمارية Feature-First طبقية مع
`flutter_riverpod`، ويطبّق متطلبات سياسة العائلات في Google Play للإعلانات
وبوابة الوالدين.

المرحلة الأولى: ملف الطفل ومستوى الصعوبة، الشاشة الرئيسية، بوابة الوالدين،
خدمة الإعلانات، وبنية الأقسام الأربعة (كل قسم قابل للتوسعة منفردًا).

> التفاصيل الكاملة (البنية، خريطة الصعوبة، قرارات سياسة العائلات، نتائج
> البناء الحقيقية، وخطوات إضافة قسم جديد) في **[PROJECT_DOCUMENTATION.md](PROJECT_DOCUMENTATION.md)**.

---

## 1) المتطلبات

| الأداة | الإصدار المستخدم في التطوير |
| --- | --- |
| Flutter | **3.50.4** (stable) |
| Dart | **3.14.4** (يأتي معه) |
| JDK | 17 (لبناء أندرويد) |
| Android SDK | compileSdk 36، build-tools 36.0.0، minSdk 23+ |

`pubspec.yaml` يحدد `environment.sdk: ^3.14.4` ليطابق إصدار Dart هذا.

## 2) التشغيل

```bash
flutter pub get
flutter run                     # يختار الجهاز المتصل تلقائيًا
```

### أندرويد

```bash
flutter devices                 # تأكد من ظهور الجهاز/المحاكي
flutter run -d <device-id>
flutter build apk --debug       # ملف APK للتجربة
flutter build appbundle --release
```

### آيفون (يحتاج جهاز macOS + Xcode)

```bash
cd ios && pod install && cd ..
flutter run -d <iphone-id>
flutter build ipa --release
```

### ويندوز (يحتاج Windows + Visual Studio 2022 مع C++ Desktop workload)

```powershell
flutter config --enable-windows-desktop
flutter run -d windows
flutter build windows --release
```

على ويندوز **لا تُهيَّأ الإعلانات ولا تُعرض** (AdMob غير مدعوم على سطح المكتب)،
ولا تظهر أي مساحة إعلانية فارغة.

## 3) الإصدارات: كيف تُثبَّت بدقة

- كل الاعتماديات في `pubspec.yaml` مكتوبة بنطاقات caret (`^2.5.6` مثلًا)، أي
  «هذا الإصدار أو أي إصدار أحدث داخل نفس الرقم الرئيسي».
- `pubspec.lock` الموجود في المستودع نتج عن `flutter pub get` حقيقي على
  Flutter 3.50.4، فهو يعكس إصدارات موجودة فعلًا وقت التوليد.
- لتحديث الإصدارات لاحقًا استخدم:

```bash
flutter pub upgrade           # أحدث الإصدارات المسموح بها بالنطاقات الحالية
flutter pub upgrade --major-versions   # عند الرغبة في قفزة رقم رئيسي
```

لا تعتمد على أرقام مكتوبة في التوثيق: `flutter pub upgrade` هو الفيصل في تحديد
الإصدارات الدقيقة، و`flutter pub outdated` يبيّن ما هو متاح.

## 4) ما يجب فعله خارج الكود (قبل النشر الحقيقي فقط)

1. **معرّف AdMob للتطبيق** — القيم الحالية هي معرّفات الاختبار الرسمية من Google:
   - `android/app/src/main/AndroidManifest.xml` →
     `com.google.android.gms.ads.APPLICATION_ID`
   - `ios/Runner/Info.plist` → `GADApplicationIdentifier`
   - معرّفات الوحدات الإعلانية في `lib/core/constants/app_constants.dart`.
2. **معرّف الحزمة**: `com.a7medsamirf.alimny` مضبوط في
   `android/app/build.gradle.kts` (namespace + applicationId)،
   و`ios/Runner.xcodeproj/project.pbxproj`، وفي حزمة Kotlin لـ `MainActivity`.
   (ملاحظة: `3alimny` غير صالح لأن مقطع اسم الحزمة يجب أن يبدأ بحرف.)
3. **منتجات الاشتراك**: `kids_edu_premium_monthly` و`kids_edu_premium_yearly`
   في Google Play Console / App Store Connect. بدونها تظهر شاشة الاشتراك رسالة
   «المتجر غير متاح» بدل الأسعار.
4. **أيقونة التطبيق واسم المتجر والتوقيع** (keystore للإصدار) — لم تُلمس في
   هذه المرحلة.
5. **ملفات سياسة الخصوصية** المطلوبة لمتجر Google Play (روابط تظهر داخل
   التطبيق في منطقة الآباء) — مكانها جاهز، والنص لم يُضف بعد.

## 5) الاختبارات

```bash
flutter analyze     # لا ملاحظات
flutter test        # 13 اختبارًا: نموذج الطفل، خريطة الصعوبة، شاشات، تنقل
```
