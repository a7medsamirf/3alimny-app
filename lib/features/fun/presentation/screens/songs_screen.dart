import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/audio/clip_audio_service.dart';
import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import '../../../../core/widgets/responsive.dart';
import '../widgets/fun_sub_illustrations.dart';

class _SongData {
  const _SongData({
    required this.title,
    required this.subtitle,
    required this.durationSeconds,
    required this.notes,
    required this.thumb,
  });

  final String title;
  final String subtitle;
  final int durationSeconds;
  final List<String> notes;
  final Widget thumb;
}

/// شاشة «أناشيد وأغاني»: مشغّل أنشودة تفاعلي ملوّن + قائمة الأناشيد.
///
/// تعزف ألحانًا مبهجة من نغمات `assets/audio/music/` الحقيقية مع شريط تقدّم حيّ
/// وأزرار تشغيل / إيقاف / السابق / التالي / كتم الصوت.
class SongsScreen extends ConsumerStatefulWidget {
  const SongsScreen({super.key});

  @override
  ConsumerState<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends ConsumerState<SongsScreen> {
  static const List<_SongData> _songs = <_SongData>[
    _SongData(
      title: 'أنشودة الحروف العربية',
      subtitle: 'أ ب ت ث ج ح خ... تعلّم وغنّي معنا!',
      durationSeconds: 165,
      notes: <String>[
        'music/note-1',
        'music/note-3',
        'music/note-5',
        'music/note-6',
        'music/note-5',
        'music/note-3',
        'music/note-2',
        'music/note-1',
      ],
      thumb: SingingStarArt(size: 56),
    ),
    _SongData(
      title: 'أنشودة الأرقام المرحة',
      subtitle: '١ ٢ ٣ ٤ ٥... عدّ معنا بسعادة!',
      durationSeconds: 135,
      notes: <String>[
        'music/note-1',
        'music/note-2',
        'music/note-3',
        'music/note-4',
        'music/note-5',
        'music/note-6',
        'music/note-7',
        'music/note-8',
      ],
      thumb: NumbersSongThumb(),
    ),
    _SongData(
      title: 'أنشودة حيوانات المزرعة',
      subtitle: 'تعرّف على أصوات الحيوانات اللطيفة!',
      durationSeconds: 110,
      notes: <String>[
        'music/note-5',
        'music/note-3',
        'music/note-5',
        'music/note-3',
        'music/note-4',
        'music/note-2',
        'music/note-1',
      ],
      thumb: FarmSongThumb(),
    ),
    _SongData(
      title: 'أنشودة الصباح والنشاط',
      subtitle: 'صباح الخير يا أطفال!',
      durationSeconds: 150,
      notes: <String>[
        'music/note-3',
        'music/note-5',
        'music/note-8',
        'music/note-7',
        'music/note-6',
        'music/note-5',
        'music/note-3',
      ],
      thumb: MorningSongThumb(),
    ),
  ];

  int _currentIndex = 0;
  bool _playing = false;
  int _elapsedSeconds = 84;
  int _noteStep = 0;
  Timer? _timer;
  ClipAudioService? _audio;

  _SongData get _current => _songs[_currentIndex];

  @override
  void initState() {
    super.initState();
    _audio = ref.read(clipAudioProvider);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audio?.stop();
    super.dispose();
  }

  void _togglePlay() {
    if (_playing) {
      _pause();
    } else {
      _startPlaying();
    }
  }

  void _startPlaying() {
    _timer?.cancel();
    setState(() => _playing = true);
    _playCurrentNote();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        if (_elapsedSeconds >= _current.durationSeconds) {
          _elapsedSeconds = 0;
        }
      });
      _playCurrentNote();
    });
  }

  void _playCurrentNote() {
    final List<String> notes = _current.notes;
    final String note = notes[_noteStep % notes.length];
    _noteStep++;
    _audio?.play(note);
  }

  void _pause() {
    _timer?.cancel();
    _audio?.stop();
    setState(() => _playing = false);
  }

  void _selectSong(int index, {bool autoPlay = true}) {
    setState(() {
      _currentIndex = index % _songs.length;
      if (_currentIndex < 0) _currentIndex = _songs.length - 1;
      _elapsedSeconds = 0;
      _noteStep = 0;
    });
    if (autoPlay) {
      _startPlaying();
    }
  }

  String _formatTime(int seconds) {
    final int mins = seconds ~/ 60;
    final int secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final ClipAudioService audio = ref.watch(clipAudioProvider);
    final double progress = (_elapsedSeconds / _current.durationSeconds)
        .clamp(0.0, 1.0);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.horizontalPadding,
            10,
            context.horizontalPadding,
            18,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: context.contentMaxWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ValueListenableBuilder<bool>(
                    valueListenable: audio.muted,
                    builder: (BuildContext context, bool muted, _) =>
                        FunSubTopBar(
                      title: 'علّمني',
                      muted: muted,
                      onToggleMute: audio.toggleMuted,
                      onBack: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // عنوان الشاشة مع العصفور المغنّي.
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      SingingBirdBadge(size: 42),
                      SizedBox(width: 6),
                      Text(
                        'أناشيد وأغاني',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(
                        Icons.music_note_rounded,
                        size: 24,
                        color: AppColors.bubble,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // كارت مشغّل الأنشودة المرجاني.
                  BrutalCard(
                    color: const Color(0xFFFF5A65),
                    radius: 24,
                    borderWidth: 2.8,
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFDE73),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: AppColors.ink,
                                        width: 2.2,
                                      ),
                                      boxShadow: AppShadows.hardSm,
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Icon(
                                          Icons.star_rounded,
                                          size: 13,
                                          color: AppColors.bubble,
                                        ),
                                        SizedBox(width: 4),
                                        Text(
                                          'الأنشودة المفضلة',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.ink,
                                            height: 1.1,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    _current.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                      height: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    _current.subtitle,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withValues(alpha: 0.92),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            const SingingStarArt(size: 88),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // شريط التقدّم الأخضر مع المؤشر الدائري.
                        LayoutBuilder(
                          builder: (BuildContext context, BoxConstraints c) {
                            const double thumb = 16;
                            final double maxW = c.maxWidth;
                            final double fillW =
                                (maxW * progress).clamp(thumb * 0.5, maxW);
                            return GestureDetector(
                              onTapDown: (TapDownDetails d) {
                                final double ratio =
                                    (d.localPosition.dx / maxW).clamp(0.0, 1.0);
                                final double rtlRatio = 1.0 - ratio;
                                setState(() {
                                  _elapsedSeconds =
                                      (rtlRatio * _current.durationSeconds)
                                          .round();
                                });
                              },
                              child: SizedBox(
                                height: thumb + 2,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: <Widget>[
                                    Container(
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: AppColors.paper,
                                        borderRadius: BorderRadius.circular(999),
                                        border: Border.all(
                                          color: AppColors.ink,
                                          width: 2,
                                        ),
                                      ),
                                      child: Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: Container(
                                          width: fillW,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFB5E853),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                          ),
                                        ),
                                      ),
                                    ),
                                    PositionedDirectional(
                                      start: (fillW - thumb * 0.5).clamp(
                                        0.0,
                                        (maxW - thumb).clamp(0.0, maxW),
                                      ),
                                      child: Container(
                                        width: thumb,
                                        height: thumb,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFB5E853),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.ink,
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 3),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              _formatTime(_elapsedSeconds),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              _formatTime(_current.durationSeconds),
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        // أزرار التحكم بالمشغّل.
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            ValueListenableBuilder<bool>(
                              valueListenable: audio.muted,
                              builder: (BuildContext context, bool muted, _) =>
                                  IconButton(
                                onPressed: audio.toggleMuted,
                                icon: Icon(
                                  muted
                                      ? Icons.volume_off_rounded
                                      : Icons.volume_up_rounded,
                                  color: AppColors.ink,
                                  size: 22,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            BrutalButton(
                              onPressed: () => _selectSong(_currentIndex - 1),
                              color: AppColors.paper,
                              radius: 12,
                              borderWidth: 2.3,
                              shadows: AppShadows.hardSm,
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.skip_next_rounded,
                                size: 22,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            BrutalButton(
                              onPressed: _togglePlay,
                              color: AppColors.sun,
                              radius: 14,
                              borderWidth: 2.6,
                              shadows: AppShadows.hardSm,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                                vertical: 9,
                              ),
                              child: Icon(
                                _playing
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 26,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 10),
                            BrutalButton(
                              onPressed: () => _selectSong(_currentIndex + 1),
                              color: AppColors.paper,
                              radius: 12,
                              borderWidth: 2.3,
                              shadows: AppShadows.hardSm,
                              padding: const EdgeInsets.all(8),
                              child: const Icon(
                                Icons.skip_previous_rounded,
                                size: 22,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(width: 34),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Row(
                    children: <Widget>[
                      Icon(
                        Icons.queue_music_rounded,
                        size: 21,
                        color: AppColors.ink,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'قائمة الأغاني والأناشيد',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // قائمة الأناشيد.
                  for (int i = 1; i < _songs.length; i++) ...<Widget>[
                    _SongRowCard(
                      song: _songs[i],
                      durationLabel: _formatTime(_songs[i].durationSeconds),
                      active: _currentIndex == i && _playing,
                      onPlay: () => _currentIndex == i && _playing
                          ? _pause()
                          : _selectSong(i),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SongRowCard extends StatelessWidget {
  const _SongRowCard({
    required this.song,
    required this.durationLabel,
    required this.active,
    required this.onPlay,
  });

  final _SongData song;
  final String durationLabel;
  final bool active;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    return BrutalCard(
      color: active ? const Color(0xFFFFF6D6) : const Color(0xFFFFFDF5),
      radius: 18,
      borderWidth: 2.5,
      shadows: AppShadows.hardSm,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        children: <Widget>[
          song.thumb,
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: <Widget>[
                    BrutalButton(
                      onPressed: onPlay,
                      color: active ? AppColors.sun : AppColors.paper,
                      radius: 10,
                      borderWidth: 2.0,
                      shadows: AppShadows.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            active ? 'إيقاف' : 'شغّل',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Icon(
                            active
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                            size: 14,
                            color: AppColors.ink,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      durationLabel,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0x9914224A),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
