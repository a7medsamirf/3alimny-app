import 'package:flutter/foundation.dart';

import '../ports/audio_port.dart';

/// تنفيذ صامت لـ[AudioPort].
///
/// التطبيق بيشتغل بملفات صوت مسجّلة (assets/audio) عن طريق `ClipAudioService`،
/// ومفيش نطق آلي (TTS) في أي قسم. الواجهة القديمة سايبينها موجودة لأن شاشات
/// المرحلة الأولى (الإنجليزية واليوسي ماس) لسه بتنادي عليها، ولما تتحوّل
/// لملفات صوت حقيقية هتتشال.
class SilentAudioService implements AudioPort {
  const SilentAudioService();

  @override
  bool get isSupported => false;

  @override
  Future<void> speakArabic(String text) async {
    debugPrint('SilentAudioService: النطق الآلي متوقف — الأصوات المسجّلة هي المستخدمة');
  }

  @override
  Future<void> speakEnglish(String text) async => speakArabic(text);

  @override
  Future<void> stop() async {}
}
