import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kids_edu_app/features/audio_library/domain/audio_clip.dart';

/// كل مقطع في مكتبة الصوت لازم يكون له ملف mp3 فعلًا في assets/audio.
/// الاختبار ده بيمنع إن المكتبة تعرض صوت مش موجود على الجهاز.
void main() {
  test('كل مقاطع المكتبة لها ملفات مسجّلة', () {
    final List<String> missing = <String>[];
    int total = 0;
    for (final AudioGroup group in audioGroups()) {
      expect(group.clips, isNotEmpty, reason: 'المجموعة ${group.title} فاضية');
      for (final AudioClip clip in group.clips) {
        total++;
        final File file = File('assets/audio/${clip.clip}.mp3');
        if (!file.existsSync()) missing.add('${group.key}: ${clip.clip}');
      }
    }
    expect(total, greaterThan(300));
    expect(missing, isEmpty, reason: 'مقاطع بدون ملف: $missing');
  });

  test('مفيش مسار مكرر في المكتبة', () {
    final List<String> paths = <String>[
      for (final AudioGroup group in audioGroups())
        for (final AudioClip clip in group.clips) clip.clip,
    ];
    final Set<String> unique = paths.toSet();
    expect(unique.length, paths.length, reason: 'فيه مسارات مكررة في المكتبة');
  });
}
