import 'package:flutter/material.dart';
import 'package:staylive_mobile_app/core/constant/app_colors.dart';
import 'package:staylive_mobile_app/features/habit/habit_screen.dart';
import 'package:staylive_mobile_app/features/healthy_food/healthy_food_screen.dart';
import 'package:staylive_mobile_app/features/sharing/sharing_screen.dart';
import 'package:staylive_mobile_app/features/setting/setting_screen.dart';

class _NavMenu {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;
  final Widget screen;

  const _NavMenu({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
    required this.screen,
  });
}

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;

  const CustomBottomNavBar({super.key, required this.currentIndex});

  static const List<_NavMenu> _menus = [
    _NavMenu(
      activeIcon: Icons.local_fire_department_rounded,
      inactiveIcon: Icons.local_fire_department_outlined,
      label: 'Habit',
      screen: HabitTrackerScreen(),
    ),
    _NavMenu(
      activeIcon: Icons.storefront_rounded,
      inactiveIcon: Icons.storefront_outlined,
      label: 'Local Food',
      screen: LocalFoodScreen(),
    ),
    _NavMenu(
      activeIcon: Icons.groups_rounded,
      inactiveIcon: Icons.groups_outlined,
      label: 'Sharing',
      screen: SharingScreen(),
    ),
    _NavMenu(
      activeIcon: Icons.settings_rounded,
      inactiveIcon: Icons.settings_outlined,
      label: 'Settings',
      screen: SettingsScreen(),
    ),
  ];

  void _navigateTo(BuildContext context, int index) {
    if (index == currentIndex) return;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => _menus[index].screen,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.cardBorder)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(_menus.length, (index) {
              final menu = _menus[index];
              final isSelected = currentIndex == index;

              return _BottomNavItem(
                icon: isSelected ? menu.activeIcon : menu.inactiveIcon,
                label: menu.label,
                isSelected: isSelected,
                onTap: () => _navigateTo(context, index),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.softBlueBg : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 22,
                color: isSelected ? AppColors.primaryBlue : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? AppColors.primaryBlue : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
