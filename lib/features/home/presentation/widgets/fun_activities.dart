import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/services/service_providers.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';

/// نافذة «ارسم ولون»: لوحة رسم حرّة للأطفال باختيار الألوان ومسح اللوحة.
class FreeDrawSheet extends StatefulWidget {
  const FreeDrawSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const FreeDrawSheet(),
    );
  }

  @override
  State<FreeDrawSheet> createState() => _FreeDrawSheetState();
}

class _DrawStroke {
  _DrawStroke(this.color, this.points);
  final Color color;
  final List<Offset> points;
}

class _FreeDrawSheetState extends State<FreeDrawSheet> {
  static const List<Color> _palette = <Color>[
    Color(0xFFFF5A65),
    Color(0xFFFF9E3D),
    Color(0xFFFFD233),
    Color(0xFF10B981),
    Color(0xFF2563EB),
    Color(0xFF8B5CF6),
    Color(0xFF14224A),
  ];

  Color _selectedColor = _palette[0];
  final List<_DrawStroke> _strokes = <_DrawStroke>[];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.ink, width: 3),
        boxShadow: AppShadows.hard,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'ارسم ولون',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                BrutalButton(
                  onPressed: () => setState(() => _strokes.clear()),
                  color: AppColors.paper,
                  radius: 12,
                  borderWidth: 2.2,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: const Text(
                    'مسح',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                BrutalButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.sun,
                  radius: 12,
                  borderWidth: 2.2,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.all(6),
                  child: const Icon(Icons.close_rounded, size: 18, color: AppColors.ink),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // اختيار اللون.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (final Color c in _palette)
                  GestureDetector(
                    onTap: () => setState(() => _selectedColor = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: _selectedColor == c ? 38 : 32,
                      height: _selectedColor == c ? 38 : 32,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.ink,
                          width: _selectedColor == c ? 3.2 : 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // لوحة الرسم.
            Container(
              height: 270,
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.ink, width: 2.8),
                boxShadow: AppShadows.hardSm,
              ),
              clipBehavior: Clip.antiAlias,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onPanStart: (DragStartDetails d) => setState(
                  () => _strokes.add(_DrawStroke(_selectedColor, <Offset>[d.localPosition])),
                ),
                onPanUpdate: (DragUpdateDetails d) => setState(() {
                  if (_strokes.isNotEmpty) {
                    _strokes.last.points.add(d.localPosition);
                  }
                }),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _FreeDrawPainter(strokes: _strokes),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FreeDrawPainter extends CustomPainter {
  _FreeDrawPainter({required this.strokes});

  final List<_DrawStroke> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    for (final _DrawStroke s in strokes) {
      final Paint paint = Paint()
        ..color = s.color
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (s.points.length == 1) {
        canvas.drawCircle(s.points.first, 4.5, Paint()..color = s.color);
        continue;
      }
      final Path path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
      for (int i = 1; i < s.points.length; i++) {
        path.lineTo(s.points[i].dx, s.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FreeDrawPainter oldDelegate) => true;
}

/// نافذة «قصص مصورة»: قصص عربية قصيرة وهادفة للأطفال.
class StoriesSheet extends StatefulWidget {
  const StoriesSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const StoriesSheet(),
    );
  }

  @override
  State<StoriesSheet> createState() => _StoriesSheetState();
}

class _StoryItem {
  const _StoryItem(this.title, this.emoji, this.body, this.moral, this.color);
  final String title;
  final String emoji;
  final String body;
  final String moral;
  final Color color;
}

class _StoriesSheetState extends State<StoriesSheet> {
  static const List<_StoryItem> _stories = <_StoryItem>[
    _StoryItem(
      'الأرنب السريع والسلحفاة',
      '🐢🐇',
      'تحدى الأرنب السلحفاة في سباق. جرى الأرنب بسرعة ثم نام تحت شجرة، أما السلحفاة فمشت بهدوء وثبات حتى وصلت خط النهاية وفازت!',
      'العبرة: المثابرة والهدوء أهم من التسرّع.',
      Color(0xFFFF5A65),
    ),
    _StoryItem(
      'النملة النشيطة',
      '🐜🌾',
      'جمعت النملة طعامها طوال الصيف بينما كان الجندب يلعب. وعندما جاء الشتاء، ساعدته النملة وشاركته طعامها بحب.',
      'العبرة: العمل والاجتهاد ومساعدة الأصدقاء.',
      Color(0xFF10B981),
    ),
    _StoryItem(
      'النجمة الصغيرة',
      '⭐🌙',
      'كانت نجمة صغيرة تخاف من الظلام، لكن القمر قال لها: نورك الصغير يضيء السماء! فابتسمت وتلألأت بفرح.',
      'العبرة: كل واحد فينا مميّز وله دور جميل.',
      Color(0xFF3E6FC4),
    ),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final _StoryItem story = _stories[_index];
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.ink, width: 3),
        boxShadow: AppShadows.hard,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'قصص مصورة',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                BrutalButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.sun,
                  radius: 12,
                  borderWidth: 2.2,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.all(6),
                  child: const Icon(Icons.close_rounded, size: 18, color: AppColors.ink),
                ),
              ],
            ),
            const SizedBox(height: 12),
            BrutalCard(
              color: story.color,
              radius: 22,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: <Widget>[
                  Text(story.emoji, style: const TextStyle(fontSize: 46)),
                  const SizedBox(height: 8),
                  Text(
                    story.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.paper,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.ink, width: 2.2),
                    ),
                    child: Column(
                      children: <Widget>[
                        Text(
                          story.body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Pill(
                          text: story.moral,
                          background: AppColors.sun,
                          fontSize: 11,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: BrutalButton(
                    onPressed: () => setState(
                      () => _index = (_index - 1 + _stories.length) % _stories.length,
                    ),
                    color: AppColors.paper,
                    radius: 14,
                    shadows: AppShadows.hardSm,
                    child: const Center(
                      child: Text(
                        'القصة السابقة',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.ink),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BrutalButton(
                    onPressed: () => setState(() => _index = (_index + 1) % _stories.length),
                    color: AppColors.sun,
                    radius: 14,
                    shadows: AppShadows.hardSm,
                    child: const Center(
                      child: Text(
                        'القصة التالية',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.ink),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// نافذة «أناشيد وأغاني»: إكسيلوفون ملوّن بـ ٨ نغمات حقيقية من `assets/audio/music/`.
class MusicNotesSheet extends ConsumerWidget {
  const MusicNotesSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => const MusicNotesSheet(),
    );
  }

  static const List<(String, String, Color)> _notes = <(String, String, Color)>[
    ('دو', 'music/note-1', Color(0xFFFF5A65)),
    ('ري', 'music/note-2', Color(0xFFFF9E3D)),
    ('مي', 'music/note-3', Color(0xFFFFD233)),
    ('فا', 'music/note-4', Color(0xFF10B981)),
    ('صول', 'music/note-5', Color(0xFF25B5D5)),
    ('لا', 'music/note-6', Color(0xFF2563EB)),
    ('سي', 'music/note-7', Color(0xFF8B5CF6)),
    ('دو+', 'music/note-8', Color(0xFFEE6FA5)),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.ink, width: 3),
        boxShadow: AppShadows.hard,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    'اعزف نغمتك المرحة!',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                BrutalButton(
                  onPressed: () => Navigator.of(context).pop(),
                  color: AppColors.sun,
                  radius: 12,
                  borderWidth: 2.2,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.all(6),
                  child: const Icon(Icons.close_rounded, size: 18, color: AppColors.ink),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _notes.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.9,
              ),
              itemBuilder: (BuildContext context, int i) {
                final (String label, String clip, Color color) = _notes[i];
                return BrutalButton(
                  onPressed: () => ref.read(clipAudioProvider).play(clip),
                  color: color,
                  radius: 18,
                  borderWidth: 2.6,
                  shadows: AppShadows.hardSm,
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const Icon(Icons.music_note_rounded, size: 24, color: Colors.white),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
