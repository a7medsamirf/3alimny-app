import 'package:material_ui/material_ui.dart';

import '../../../../core/app/section_descriptor.dart';

/// بطاقة قسم في الشاشة الرئيسية.
///
/// تُبنى من [SectionDescriptor] الذي يعلنه القسم نفسه، فلا تعرف هذه البطاقة
/// أي أقسام موجودة. لمسة واحدة تنقل الطفل إلى القسم عبر مساره.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.section,
    required this.detail,
    required this.onTap,
    this.isCompact = true,
  });

  /// وصف القسم (يأتي من وحدة القسم).
  final SectionDescriptor section;

  /// ملخص المحتوى الحالي (مثال: "١٠ حروف") — يأتي من وحدة القسم أيضًا.
  final String detail;

  /// عند الضغط.
  final VoidCallback onTap;

  /// تخطيط أفقي (شاشات ضيقة) أو عمودي.
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Widget iconBubble = Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: section.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Icon(section.icon, size: 30, color: section.color),
    );

    final Widget texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          section.titleAr,
          style: theme.textTheme.titleLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          section.subtitleAr,
          style: theme.textTheme.bodyMedium,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: section.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            detail,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: section.color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: isCompact
              ? Row(
                  children: <Widget>[
                    iconBubble,
                    const SizedBox(width: 14),
                    Expanded(child: texts),
                    const SizedBox(width: 8),
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 16, color: theme.colorScheme.outline),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    iconBubble,
                    const SizedBox(height: 14),
                    texts,
                  ],
                ),
        ),
      ),
    );
  }
}
