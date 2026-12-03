import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Destination descriptor for primary navigation.
class AtelierNavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const AtelierNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });
}

/// Floating dark obsidian pill bottom navigation dock matching the Studio Indhu UI design.
/// Active tab renders inside a crisp white circular highlight; inactive tabs render clean white icons.
class AtelierBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;

  const AtelierBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  static const List<AtelierNavItem> items = [
    AtelierNavItem(
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_outlined,
    ),
    AtelierNavItem(
      label: 'Customers',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_outlined,
    ),
    AtelierNavItem(
      label: 'Orders',
      icon: Icons.insert_chart_outlined_rounded,
      activeIcon: Icons.insert_chart_outlined_rounded,
    ),
    AtelierNavItem(
      label: 'Fabrics',
      icon: Icons.layers_outlined,
      activeIcon: Icons.layers_outlined,
    ),
    AtelierNavItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_outline_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: AppColors.obsidianDark,
            borderRadius: BorderRadius.circular(34),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E141322),
                blurRadius: 20,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < items.length; i++)
                _DockNavButton(
                  item: items[i],
                  selected: currentIndex == i,
                  onTap: () => onChanged(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockNavButton extends StatelessWidget {
  final AtelierNavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _DockNavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      child: Tooltip(
        message: item.label,
        child: InkWell(
          key: Key('nav_${item.label.toLowerCase()}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(28),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: selected ? Colors.white : Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Icon(
              selected ? item.activeIcon : item.icon,
              size: 24,
              color: selected
                  ? AppColors.obsidianDark
                  : Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tablet/desktop side NavigationRail matching the 5 primary destinations.
class AtelierNavigationRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onChanged;

  const AtelierNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.cardWhite,
        border: Border(right: BorderSide(color: AppColors.lavenderBorder)),
      ),
      child: NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: onChanged,
        backgroundColor: AppColors.cardWhite,
        indicatorColor: AppColors.crimsonSoft,
        labelType: NavigationRailLabelType.all,
        selectedLabelTextStyle: const TextStyle(
          color: AppColors.royalPurple,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelTextStyle: const TextStyle(
          color: AppColors.mutedCharcoal,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        destinations: [
          for (final item in AtelierBottomNavigation.items)
            NavigationRailDestination(
              icon: Icon(item.icon, color: AppColors.mutedCharcoal),
              selectedIcon: Icon(item.activeIcon, color: AppColors.royalPurple),
              label: Text(item.label),
            ),
        ],
      ),
    );
  }
}
