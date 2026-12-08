import 'package:flutter/material.dart';
import 'package:vannstore_app/core/constants/vann_icons.dart';
import 'package:vannstore_app/core/theme/vann_colors.dart';
import 'package:vannstore_app/core/theme/vann_typography.dart';
import 'package:vannstore_app/core/widgets/vann_svg_icon.dart';

/// Bottom navigation bar matching Figma `Bottom nav · Penjual` (`71:839`).
class VannSellerBottomNav extends StatelessWidget {
  const VannSellerBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelectTab,
    required this.onProfileTap,
  });

  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: VannColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: VannColors.navShadow,
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItemButton(
                iconAsset: VannIcons.store,
                label: 'Ringkasan',
                isActive: currentIndex == 0,
                onTap: () => onSelectTab(0),
              ),
              _NavItemButton(
                iconAsset: VannIcons.package,
                label: 'Produk',
                isActive: currentIndex == 1,
                onTap: () => onSelectTab(1),
              ),
              _NavItemButton(
                iconAsset: VannIcons.orders,
                label: 'Pesanan',
                isActive: currentIndex == 2,
                onTap: () => onSelectTab(2),
              ),
              _NavItemButton(
                iconAsset: VannIcons.user,
                label: 'Profil',
                isActive: false,
                onTap: onProfileTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItemButton extends StatelessWidget {
  const _NavItemButton({
    required this.iconAsset,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String iconAsset;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = isActive ? VannColors.roseDeep : VannColors.muted;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 56,
              height: 30,
              decoration: BoxDecoration(
                color: isActive ? VannColors.roseSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: VannSvgIcon(iconAsset, size: 22, color: tint),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: VannTypography.labelExtraSmall(color: tint),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

