import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';
import '../constants/spacing.dart';

// Main Shell with floating capsule navigation bar matching reference design
class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _activeIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith('/home')) return 0;
    if (loc.startsWith('/analytics')) return 1;
    if (loc.startsWith('/search')) return 3;
    if (loc.startsWith('/warranty')) return 4;
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final int idx = _activeIndex(context);

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: _ReceiptVaultBottomBar(
        currentIndex: idx,
        onItemTap: (i) {
          switch (i) {
            case 0: context.go('/home'); break;
            case 1: context.go('/analytics'); break;
            case 3: context.go('/search'); break;
            case 4: context.go('/warranty'); break;
          }
        },
        onFabTap: () => context.push('/scan'),
      ),
    );
  }
}

// Floating Capsule Navigation Bar in Original Order (Home | Stats | + | Search | Vault)
class _ReceiptVaultBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onItemTap;
  final VoidCallback onFabTap;

  const _ReceiptVaultBottomBar({
    required this.currentIndex,
    required this.onItemTap,
    required this.onFabTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final navBarBg = isDark ? AppColors.navBarBackground : const Color(0xFFF3F3F5);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: spaceLg, right: spaceLg, bottom: spaceMd),
        child: Row(
          children: [
            // 1. Navigation Tabs Capsule (Left / Center)
            Expanded(
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  color: navBarBg,
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(6), // Padding to the outer section
                child: Row(
                  children: [
                    Expanded(
                      flex: currentIndex == 0 ? 2 : 1,
                      child: _NavItemPill(
                        svgPath: 'assets/images/Icons/Home icon.svg',
                        isActive: currentIndex == 0,
                        onTap: () => onItemTap(0),
                        label: 'Home',
                      ),
                    ),
                    Expanded(
                      flex: currentIndex == 1 ? 2 : 1,
                      child: _NavItemPill(
                        svgPath: 'assets/images/Icons/Stats.svg',
                        isActive: currentIndex == 1,
                        onTap: () => onItemTap(1),
                        label: 'Stats',
                      ),
                    ),
                    Expanded(
                      flex: currentIndex == 3 ? 2 : 1,
                      child: _NavItemPill(
                        svgPath: 'assets/images/Icons/Search.svg',
                        isActive: currentIndex == 3,
                        onTap: () => onItemTap(3),
                        label: 'Search',
                      ),
                    ),
                    Expanded(
                      flex: currentIndex == 4 ? 2 : 1,
                      child: _NavItemPill(
                        svgPath: 'assets/images/Icons/warrenty.svg',
                        isActive: currentIndex == 4,
                        onTap: () => onItemTap(4),
                        label: 'Vault',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            // 2. Floating Action Button (+) (Right)
            GestureDetector(
              onTap: onFabTap,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.add,
                  color: Colors.white,
                  size: 28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItemPill extends StatelessWidget {
  final String svgPath;
  final bool isActive;
  final VoidCallback onTap;
  final String label;

  const _NavItemPill({
    required this.svgPath,
    required this.isActive,
    required this.onTap,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final activeBg = isDark ? Colors.white : Colors.white;
    final activeFg = isDark ? Colors.black : Colors.black;
    final inactiveFg = isDark ? AppColors.navBarInactiveIcon : const Color(0xFF8E929B);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.fastOutSlowIn,
        height: double.infinity,
        decoration: BoxDecoration(
          color: isActive ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          boxShadow: isActive ? [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ] : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.asset(
              svgPath,
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(
                isActive ? activeFg : inactiveFg,
                BlendMode.srcIn,
              ),
            ),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: activeFg,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
