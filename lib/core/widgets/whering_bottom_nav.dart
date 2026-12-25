// P-0.1 · [ALT MENÜ ÇUBUĞU] — 4 sade ince ikonlu sekme (Dolabım, Kombinler, Keşfet, Profil).
import 'package:flutter/material.dart';
import 'package:vardrop/core/theme/app_theme.dart';

/// Indyx esintili 4 sade ince çizgili alt navigasyon çubuğu:
/// 0: Dolabım, 1: Kombinler, 2: Keşfet, 3: Profil.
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
    const items = <_NavItemData>[
      _NavItemData(
        label: 'Dolabım',
        icon: Icons.checkroom_outlined,
        activeIcon: Icons.checkroom_rounded,
      ),
      _NavItemData(
        label: 'Kombinler',
        icon: Icons.auto_awesome_outlined,
        activeIcon: Icons.auto_awesome_rounded,
      ),
      _NavItemData(
        label: 'Keşfet',
        icon: Icons.explore_outlined,
        activeIcon: Icons.explore_rounded,
      ),
      _NavItemData(
        label: 'Profil',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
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
          height: 60,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == currentIndex;
              final color = isSelected
                  ? AppColors.brandForest
                  : AppColors.inkSecondary;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    onTap(index);
                  },
                  splashColor: AppColors.brandSandSoft.withValues(alpha: 0.4),
                  highlightColor: Colors.transparent,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.brandSandSoft
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          size: 20,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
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
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}
