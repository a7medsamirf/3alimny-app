import 'package:material_ui/material_ui.dart';

import '../../../../core/app/section_descriptor.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/brutal.dart';

/// كارت مسار تعلّم بلغة v2: خلفية ملوّنة، مربّع أبيض للأيقونة، وبادج أرقام.
///
/// يُبنى من [SectionDescriptor] اللي القسم نفسه بيعلنه، فالشاشة الرئيسية ما
/// تعرفش أي أقسام موجودة.
class PathCard extends StatelessWidget {
  const PathCard({
    super.key,
    required this.section,
    required this.tag,
    required this.onTap,
    this.wide = false,
  });

  final SectionDescriptor section;

  /// بادج الأرقام تحت الكارت (مثال: «٢٨ حرف · ٢١ رقم»).
  final String tag;

  final VoidCallback onTap;

  /// كارت عريض بعرض الشاشة بدل نص العرض.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final Widget art = Container(
      width: wide ? 44 : 40,
      height: wide ? 44 : 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.ink, width: 2.5),
        boxShadow: AppShadows.hardSm,
      ),
      child: Icon(section.icon, size: wide ? 24 : 22, color: AppColors.ink),
    );

    final Widget titles = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          section.titleAr,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          section.subtitleAr,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.9),
            height: 1.2,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );

    return BrutalButton(
      onPressed: onTap,
      color: section.color,
      radius: 22,
      padding: const EdgeInsets.all(12),
      child: wide
          ? Row(
              children: <Widget>[
                art,
                const SizedBox(width: 10),
                Expanded(child: titles),
                const SizedBox(width: 8),
                Pill(text: tag, fontSize: 10),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    art,
                    const SizedBox(width: 8),
                    Expanded(child: titles),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.paper.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: AppColors.ink, width: 2),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
