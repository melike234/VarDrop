// [ALT MENÜ ÇUBUĞU] — 5 sekmeli alt navigasyon (Keşfet, Takvim, Stil, Stüdyo, Dolabım).
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Whering bire bir 5 ikonlu alt navigasyon çubuğu:
/// 0: Keşfet, 1: Takvim, 2: Stil, 3: Stüdyo, 4: Dolabım (aktifken #00AEFF mavi).
class WheringBottomNav extends StatelessWidget {
  const WheringBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final items = <_NavItemData>[
      const _NavItemData(
        label: 'Keşfet',
        icon: Icons.public_outlined,
        activeIcon: Icons.public,
      ),
      const _NavItemData(
        label: 'Takvim',
        icon: Icons.calendar_today_outlined,
        activeIcon: Icons.calendar_today,
      ),
      const _NavItemData(
        label: 'Stil',
        icon: Icons.diamond_outlined,
        activeIcon: Icons.diamond,
      ),
      const _NavItemData(
        label: 'Stüdyo',
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome,
      ),
      const _NavItemData(
        label: 'Dolabım',
        icon: Icons.checkroom_outlined,
        activeIcon: Icons.checkroom,
        activeColor: AppColors.actionBlue,
      ),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.borderHairline, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final color = isSelected
                  ? (item.activeColor ?? AppColors.inkPrimary)
                  : AppColors.inkSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isSelected ? item.activeIcon : item.icon,
                        size: 22,
                        color: color,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.label,
    required this.icon,
    required this.activeIcon,
    this.activeColor,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final Color? activeColor;
}
