import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

class CustomerNavItem {
  const CustomerNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
}

class CustomerBottomNav extends StatelessWidget {
  const CustomerBottomNav({
    super.key,
    required this.currentRoute,
    required this.onSelectRoute,
  });

  final String currentRoute;
  final ValueChanged<String> onSelectRoute;

  static const items = [
    CustomerNavItem(
      label: 'Beranda',
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      route: '/home',
    ),
    CustomerNavItem(
      label: 'Aktivitas',
      icon: Icons.receipt_long_outlined,
      activeIcon: Icons.receipt_long,
      route: '/activity',
    ),
    CustomerNavItem(
      label: 'Akun',
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      route: '/account',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmSurface,
        border: Border(top: BorderSide(color: AppColors.warmBorder)),
        boxShadow: [
          BoxShadow(
            color: Color(0x14162B4D),
            blurRadius: 18,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: items.map((item) {
            final isActive =
                currentRoute == item.route ||
                currentRoute.startsWith('${item.route}/');
            return Expanded(
              child: Semantics(
                button: true,
                selected: isActive,
                focusable: true,
                label: item.label,
                onTap: () => onSelectRoute(item.route),
                child: ExcludeSemantics(
                  child: InkWell(
                    onTap: () => onSelectRoute(item.route),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 60),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 160),
                            width: 28,
                            height: 3,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.accent
                                  : Colors.transparent,
                              borderRadius: AppRadius.pillBorder,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 40,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AppColors.navySoft
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                            ),
                            child: Icon(
                              isActive ? item.activeIcon : item.icon,
                              size: 22,
                              color: isActive
                                  ? AppColors.navyPrimary
                                  : AppColors.charcoalMuted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.labelMd.copyWith(
                              color: isActive
                                  ? AppColors.navyPrimary
                                  : AppColors.charcoalMuted,
                              fontWeight: isActive
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
