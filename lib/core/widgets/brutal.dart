import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/service_providers.dart';
import '../theme/app_theme.dart';

/// كارت بلغة التصميم v2: حد كحلي سميك + ظل حاد + زوايا مدورة.
class BrutalCard extends StatelessWidget {
  const BrutalCard({
    super.key,
    required this.child,
    this.color = AppColors.paper,
    this.padding = const EdgeInsets.all(14),
    this.radius = 22,
    this.shadows = AppShadows.hard,
    this.borderWidth = 3,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final List<BoxShadow> shadows;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.ink, width: borderWidth),
        boxShadow: shadows,
      ),
      child: child,
    );
  }
}

/// زرار v2: بيتحرك ٣ بكسل لتحت لما يتداس وبيختفي ظله — إحساس الزرار الحقيقي.
class BrutalButton extends StatefulWidget {
  const BrutalButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.color = AppColors.paper,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    this.radius = 18,
    this.expand = false,
    this.shadows = AppShadows.hard,
    this.borderWidth = 3,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool expand;
  final List<BoxShadow> shadows;
  final double borderWidth;
  final bool enabled;

  @override
  State<BrutalButton> createState() => _BrutalButtonState();
}

class _BrutalButtonState extends State<BrutalButton> {
  bool _down = false;

  bool get _active => widget.enabled && widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final double shift = _down && _active ? 3 : 0;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _active ? (_) => setState(() => _down = true) : null,
      onTapUp: _active ? (_) => setState(() => _down = false) : null,
      onTapCancel: _active ? () => setState(() => _down = false) : null,
      onTap: _active ? widget.onPressed : null,
      child: Transform.translate(
        offset: Offset(shift, shift),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          width: widget.expand ? double.infinity : null,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: _active
                ? widget.color
                : widget.color.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(widget.radius),
            border: Border.all(color: AppColors.ink, width: widget.borderWidth),
            boxShadow: shift == 0 ? widget.shadows : AppShadows.none,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// بادج صغير (pill) بحد كحلي وظل صغير.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.text,
    this.background = AppColors.paper,
    this.foreground = AppColors.ink,
    this.fontSize = 11,
    this.icon,
  });

  final String text;
  final Color background;
  final Color foreground;
  final double fontSize;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2.5),
        boxShadow: AppShadows.hardSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: fontSize + 3, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w900,
                color: foreground,
                height: 1.2,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان قسم في الشاشة الرئيسية.
class BrutalSectionTitle extends StatelessWidget {
  const BrutalSectionTitle({
    super.key,
    required this.title,
    this.sub,
    this.trailing,
  });

  final String title;
  final String? sub;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: AppColors.ink,
                  ),
                ),
                if (sub != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    sub!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0x9914224A),
                    ),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// زرار رجوع موحّد.
class BrutalBackButton extends StatelessWidget {
  const BrutalBackButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BrutalButton(
      onPressed: onPressed,
      radius: 999,
      shadows: AppShadows.hardSm,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.arrow_back_rounded, size: 16, color: AppColors.ink),
          SizedBox(width: 4),
          Text(
            'رجوع',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// زرار "اسمع": بيشغّل ملف صوت مسجّل بالاسم النسبي داخل assets/audio.
class SpeakerPill extends ConsumerWidget {
  const SpeakerPill({
    super.key,
    required this.clip,
    this.label = 'اسمع',
    this.color = AppColors.paper,
  });

  final String clip;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BrutalButton(
      onPressed: () => ref.read(clipAudioProvider).play(clip),
      color: color,
      radius: 999,
      shadows: AppShadows.hardSm,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Text('🔊', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
