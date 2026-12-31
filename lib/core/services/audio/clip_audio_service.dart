import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// تشغيل ملفات الصوت المسجّلة المضمّنة مع التطبيق (assets/audio).
///
/// هذا هو المسار الصوتي الرسمي لمسار العربي: أصوات مصرية مسجّلة، مش نطق آلي.
/// صوت واحد في المرة: أي ملف جديد بيوقف اللي قبله، فمفيش صوتين بيركبوا على
/// بعض. كل نداء محمي بـ try/catch عشان الصوت ما يعطّلش الدرس أبدًا.
class ClipAudioService {
  ClipAudioService();

  AudioPlayer? _player;

  /// إنشاء المشغّل عند أول استخدام فقط، وبأمان: في بيئة الاختبار (ومحيط
  /// سطح المكتب من غير إضافات صوت) ممكن إنشاء المشغّل يفشل، والتطبيق لازم
  /// يفضل شغال من غير صوت بدل ما يقع.
  AudioPlayer? get _safePlayer {
    try {
      return _player ??= AudioPlayer();
    } catch (error) {
      debugPrint('ClipAudioService: مشغّل الصوت غير متاح: $error');
      return null;
    }
  }

  /// حالة الكتم — الواجهة بتستمع لها عشان تظبّط زرار الصوت.
  final ValueNotifier<bool> muted = ValueNotifier<bool>(false);

  bool get isMuted => muted.value;

  /// كتم/تشغيل الصوت في التطبيق كله.
  void setMuted(bool value) {
    muted.value = value;
    if (value) {
      stop();
    }
  }

  /// يقلب حالة الكتم ويرجّع الحالة الجديدة.
  bool toggleMuted() {
    setMuted(!muted.value);
    return muted.value;
  }

  /// تشغيل مقطع بالاسم النسبي داخل assets/audio، مثال: `letter-alif`.
  Future<void> play(String clip) async {
    if (clip.isEmpty || muted.value) return;
    try {
      final AudioPlayer? player = _safePlayer;
      if (player == null) return;
      await player.stop();
      await player.setSource(AssetSource('audio/$clip.mp3'));
      await player.resume();
    } catch (error) {
      debugPrint('ClipAudioService: تعذّر تشغيل $clip: $error');
    }
  }

  /// إيقاف أي صوت شغال.
  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (error) {
      debugPrint('ClipAudioService: تعذّر الإيقاف: $error');
    }
  }

  /// تحرير مشغّل الصوت عند إغلاق التطبيق.
  Future<void> dispose() async {
    try {
      await _player?.dispose();
    } catch (error) {
      debugPrint('ClipAudioService: تعذّر التحرير: $error');
    }
  }
}
