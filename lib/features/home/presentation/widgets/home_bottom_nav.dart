import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import 'home_illustrations.dart';

/// شريط التنقل السفلي بستايل علّمني: زوايا علوية مدوّرة وحد كحلي واضح.
class HomeBottomNav extends StatelessWidget {
  const HomeBottomNav({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  /// 0 = الرئيسية، 1 = جوائزي، 2 = لوحة الشرف.
  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(color: AppColors.ink, width: 2.8),
          left: BorderSide(color: AppColors.ink, width: 2.8),
          right: BorderSide(color: AppColors.ink, width: 2.8),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _NavItem(
                  label: 'الرئيسية',
                  selected: currentIndex == 0,
                  icon: HomeNavIcon(active: currentIndex == 0, size: 28),
                  onTap: () => onChanged(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  label: 'جوائزي',
                  selected: currentIndex == 1,
                  icon: RewardsNavIcon(active: currentIndex == 1, size: 28),
                  onTap: () => onChanged(1),
                ),
              ),
              Expanded(
                child: _NavItem(
                  label: 'لوحة الشرف',
                  selected: currentIndex == 2,
                  icon: HonorNavIcon(active: currentIndex == 2, size: 28),
                  onTap: () => onChanged(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFFF6D6) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            icon,
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                color: selected ? AppColors.ink : const Color(0x9914224A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
