
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:atlas/app/theme/app_colors.dart';
import 'package:atlas/app/theme/theme_provider.dart';

class AnimatedNavigationBar extends ConsumerWidget {
  final int selectedIndex;

  const AnimatedNavigationBar({
    super.key,
    required this.selectedIndex,
  });

  static const Color _selectedBackground = Color(0xFFE8F8F7);
  static const Color _darkSelectedBackground = Color(0xFF25454D);

  static const List<_NavigationItem> _items = [
    _NavigationItem(
      label: 'Home',
      icon: Icons.home_outlined,
      route: '/home',
    ),
    _NavigationItem(
      label: 'Explore',
      icon: Icons.explore_outlined,
      route: '/explore',
    ),
    _NavigationItem(
      label: 'Trip',
      icon: Icons.map_outlined,
      route: '/trips',
    ),
    _NavigationItem(
      label: 'Journal',
      icon: Icons.menu_book_outlined,
      route: '/journal',
    ),
    _NavigationItem(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      route: '/settings',
    ),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeProvider);

    final backgroundColor =
    isDarkMode ? const Color(0xFF1B2A32) : Colors.white;

    final selectedBackground =
    isDarkMode ? _darkSelectedBackground : _selectedBackground;

    final iconColor =
    isDarkMode ? const Color(0xFF38C6C7) : AppColors.secondary;

    final labelColor =
    isDarkMode ? const Color(0xFFF1F5F6) : AppColors.darkNavy;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(22, 8, 22, 14),
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(40),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkNavy.withValues(
                alpha: isDarkMode ? 0.35 : 0.20,
              ),
              blurRadius: 22,
              spreadRadius: 2,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            _items.length,
                (index) => _buildNavigationItem(
              context,
              index,
              selectedBackground,
              iconColor,
              labelColor,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationItem(
      BuildContext context,
      int index,
      Color selectedBackground,
      Color iconColor,
      Color labelColor,
      ) {
    final item = _items[index];
    final isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          context.go(item.route);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 13 : 11,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? selectedBackground
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              item.icon,
              size: 21,
              color: iconColor,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOutCubic,
              child: isSelected
                  ? Row(
                children: [
                  const SizedBox(width: 6),
                  Text(
                    item.label,
                    style: TextStyle(
                      color: labelColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              )
                  : const SizedBox(width: 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem {
  final String label;
  final IconData icon;
  final String route;

  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}
