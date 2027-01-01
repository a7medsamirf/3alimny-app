/// صيغة العدد مع الاسم في العربي — قاعدة واحدة لكل الشاشات.
///
/// ١ ← مفرد (حاجة) · ٢ ← مثنى (حاجتين) · ٣–١٠ ← جمع (٣ حاجات) ·
/// ١١ وأكتر ← مفرد منصوب (١١ حاجة).
library;

import 'arabic_digits.dart';

/// «٣ حاجات» / «حاجتين» / «حاجة» — الرقم بالعربي الهندي.
String arabicCount(
  int count, {
  required String singular,
  required String dual,
  required String plural,
}) {
  if (count == 1) return singular;
  if (count == 2) return dual;
  if (count >= 3 && count <= 10) return '${arabicNumber(count)} $plural';
  return '${arabicNumber(count)} $singular';
}

/// عدد المرات: مرة / مرتين / ٤ مرات / ١١ مرة.
String arabicTimes(int count) => arabicCount(
      count,
      singular: 'مرة',
      dual: 'مرتين',
      plural: 'مرات',
    );

/// ضمير العدد: «عدّها» للمفرد و«عدّهم» لغيره.
String arabicPronoun(int count, {String singular = 'ها', String plural = 'هم'}) =>
    count == 1 ? singular : plural;
