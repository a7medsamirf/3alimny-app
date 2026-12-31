import 'package:material_ui/material_ui.dart';

import '../../../../core/app/section_descriptor.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';
import 'home_illustrations.dart';

/// كارت مسار تعلّم بلغة التصميم v2 المحسّنة:
/// خلفية ملوّنة نابضة، عنوان ووصف واضحين، رسمة كرتونية خاصة، وبادج أبيض أسفل الكارت.
///
/// يُبنى ديناميكيًا من [SectionDescriptor] الذي يعلنه كل قسم.
class PathCard extends StatelessWidget {
  const PathCard({
    super.key,
    required this.section,
    required this.tag,
    required this.onTap,
    this.wide = false,
  });

  final SectionDescriptor section;

  /// بادج الملخص أسفل الكارت (مثال: «٢٨ حرف · ٢١ رقم»).
  final String tag;

  final VoidCallback onTap;

  /// كارت عريض بعرض الشاشة (يُستخدم فقط لو عدد الأقسام فردي).
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Widget art = PathIllustration(
      sectionKey: section.key,
      fallbackIcon: section.icon,
      size: wide ? 54 : 42,
    );

    final Widget titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          section.titleAr,
          style: TextStyle(
            fontSize: wide ? 16.5 : 13.8,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.15,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 3),
        Text(
          section.subtitleAr,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.94),
            height: 1.2,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    final Widget badge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.ink, width: 2),
      ),
      child: Text(
        tag,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w900,
          color: AppColors.ink,
          height: 1.2,
        ),
      ),
    );

    return BrutalButton(
      onPressed: onTap,
      color: section.color,
      radius: 22,
      borderWidth: 2.8,
      shadows: AppShadows.hard,
      padding: EdgeInsets.fromLTRB(
        wide ? 14 : 9,
        wide ? 12 : 11,
        wide ? 14 : 9,
        10,
      ),
      child: wide
          ? Row(
              children: <Widget>[
                art,
                const SizedBox(width: 10),
                Expanded(child: titles),
                const SizedBox(width: 12),
                badge,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    art,
                    const SizedBox(width: 4),
                    Expanded(child: titles),
                  ],
                ),
                const SizedBox(height: 10),
                badge,
              ],
            ),
    );
  }
}
