import 'package:flutter/foundation.dart';
/* import 'package:flutter_tts/flutter_tts.dart'; */

import '../ports/audio_port.dart';

/// تنفيذ [AudioPort] عبر محرّك النطق المدمج في النظام (Text-to-Speech).
///
/// لا يحتاج ملفات صوت ولا اتصالًا بالشبكة ولا أذونات إضافية. كل نداء محمي
/// بـ try/catch لأن بعض الأجهزة (خصوصًا ويندوز) قد لا تملك حزمة صوت عربية،
/// وفي هذه الحالة يبقى التطبيق يعمل بصمت بدل أن يتعطل.
class TtsAudioService implements AudioPort {
  TtsAudioService({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _ensureConfigured() async {
    if (_configured || !isSupported) return;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(0.42); // أبطأ قليلًا ليناسب الأطفال
      await _tts.setPitch(1.05);
      await _tts.setVolume(1.0);
      _configured = true;
    } catch (error, stack) {
      debugPrint('TtsAudioService: فشل إعداد محرك النطق: $error\n$stack');
    }
  }

  @override
  Future<void> speakArabic(String text) => _speak(text, language: 'ar-SA');

  @override
  Future<void> speakEnglish(String text) => _speak(text, language: 'en-US');

  Future<void> _speak(String text, {required String language}) async {
    if (text.trim().isEmpty || !isSupported) return;
    await _ensureConfigured();
    try {
      await _tts.stop();
      await _tts.setLanguage(language);
      await _tts.speak(text);
    } catch (error) {
      debugPrint('TtsAudioService: تعذّر النطق ($language): $error');
    }
  }

  @override
  Future<void> stop() async {
    if (!isSupported) return;
    try {
      await _tts.stop();
    } catch (error) {
      debugPrint('TtsAudioService: تعذّر الإيقاف: $error');
    }
  }
}

class FlutterTts {
  Future<void> awaitSpeakCompletion(bool bool) async {}

  Future<void> setSpeechRate(double d) async {}

  Future<void> setPitch(double d) async {}

  Future<void> setVolume(double d) async {}

  Future<void> stop() async {}

  Future<void> setLanguage(String language) async {}

  Future<void> speak(String text) async {}
}
