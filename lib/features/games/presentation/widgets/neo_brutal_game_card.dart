import 'package:material_ui/material_ui.dart';

/// لون الحدود والظلال الموحّد لستايل Neo-Brutalism في شاشة الألعاب.
const Color kNeoInk = Color(0xFF0F172A);

/// كارت لعبة قابل لإعادة الاستخدام بأسلوب Neo-Brutalism.
///
/// - حواف دائرية `20px` + حد خارجي `3px` باللون `#0F172A`.
/// - ظل صلب مزاح `(4, 4)` بدون نعومة (`blurRadius: 0`).
/// - عند الضغط (`onTapDown` / `onTapUp`) يتحرك الكارت للأسفل واليمين مع تقليل الظل.
/// - للألعاب القادمة (`isComingSoon: true`): خلفية بيضاء + شارة «قريباً» في الزاوية العلوية.
/// - لا تُرسم أي إطارات أو ظلال إضافية حول الصورة نفسها.
class NeoBrutalGameCard extends StatefulWidget {
  const NeoBrutalGameCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.onTap,
    this.imageAsset,
    this.fallbackEmoji = '🎮',
    this.isComingSoon = false,
    this.animationIndex = 0,
  });

  final String title;
  final String subtitle;
  final Color backgroundColor;
  final String? imageAsset;
  final String fallbackEmoji;
  final bool isComingSoon;
  final VoidCallback onTap;

  /// ترتيب الكارت لتأثير الدخول المتدرّج السلس.
  final int animationIndex;

  @override
  State<NeoBrutalGameCard> createState() => _NeoBrutalGameCardState();
}

class _NeoBrutalGameCardState extends State<NeoBrutalGameCard> {
  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed == value) return;
    setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final Color cardBg =
        widget.isComingSoon ? Colors.white : widget.backgroundColor;
    final bool useDarkText =
        widget.isComingSoon || cardBg.computeLuminance() > 0.52;
    final Color titleColor = useDarkText ? kNeoInk : Colors.white;
    final Color subtitleColor = useDarkText
        ? const Color(0xCC0F172A)
        : Colors.white.withValues(alpha: 0.94);

    // حركة الضغط: للأسفل واليمين مع تقليل الظل الصلب لإحساس الزر الحقيقي.
    final Offset pressOffset =
        _isPressed ? const Offset(3, 3) : Offset.zero;
    final Offset shadowOffset =
        _isPressed ? const Offset(1, 1) : const Offset(4, 4);

    final int delayMs = widget.animationIndex.clamp(0, 8) * 45;
    final int durationMs = 340 + delayMs;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: durationMs),
      curve: Curves.easeOutBack,
      builder: (BuildContext context, double value, Widget? child) {
        final double t = value.clamp(0.0, 1.0);
        final double start = delayMs / durationMs;
        final double local = ((t - start) / (1.0 - start)).clamp(0.0, 1.0);
        return Opacity(
          opacity: local,
          child: Transform.translate(
            offset: Offset(0, (1.0 - local) * 16),
            child: Transform.scale(
              scale: 0.90 + 0.10 * local,
              child: child,
            ),
          ),
        );
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(pressOffset.dx, pressOffset.dy, 0),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: kNeoInk, width: 3),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: kNeoInk,
                offset: shadowOffset,
                blurRadius: 0,
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // صورة PNG شفافة بدون أي إطارات أو ظلال داخلية.
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: widget.imageAsset != null
                            ? Image.asset(
                                widget.imageAsset!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, _, _) => Center(
                                  child: Text(
                                    widget.fallbackEmoji,
                                    style: const TextStyle(fontSize: 42),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  widget.fallbackEmoji,
                                  style: const TextStyle(fontSize: 44),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w900,
                        color: titleColor,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      widget.subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: subtitleColor,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.isComingSoon)
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3C4),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: kNeoInk, width: 1.8),
                    ),
                    child: const Text(
                      'قريباً',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: kNeoInk,
                        height: 1.1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
