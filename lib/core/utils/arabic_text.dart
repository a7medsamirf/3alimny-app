/// أدوات نص عربي بسيطة.
library;

/// علامات التشكيل: فتحة، ضمة، كسرة، سكون، شدّة، تنوين، وألف خنجرية.
final RegExp _diacritics = RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED]');

/// بيشيل التشكيل من الكلمة (أَسَد ← أسد) عشان الحروف تتفصل للتلعيب.
String stripArabicDiacritics(String text) => text.replaceAll(_diacritics, '');

/// حروف الكلمة بعد شيل التشكيل والمسافات.
List<String> arabicLettersOf(String word) =>
    stripArabicDiacritics(word).replaceAll(' ', '').split('');
