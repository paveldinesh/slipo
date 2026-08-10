import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_colors.dart';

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
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.only(left: 28, right: 28, bottom: 20),
        height: 74,
        decoration: BoxDecoration(
          color: AppColors.navBarBackground,
          borderRadius: BorderRadius.circular(36),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Home
            Expanded(
              child: Center(
                child: _NavItemPill(
                  svgPath: 'assets/images/Icons/Home icon.svg',
                  isActive: currentIndex == 0,
                  onTap: () => onItemTap(0),
                  label: 'Home',
                ),
              ),
            ),
            // 2. Stats
            Expanded(
              child: Center(
                child: _NavItemPill(
                  svgPath: 'assets/images/Icons/Stats.svg',
                  isActive: currentIndex == 1,
                  onTap: () => onItemTap(1),
                  label: 'Stats',
                ),
              ),
            ),
            // 3. Centre (+) Scan Action — Locked in Dead-Center Position
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: onFabTap,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: AppColors.navBarActivePill,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.add, color: AppColors.navBarActiveIcon, size: 22),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Scan',
                        style: TextStyle(
                          fontFamily: 'Roboto',
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navBarInactiveIcon,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 4. Search
            Expanded(
              child: Center(
                child: _NavItemPill(
                  svgPath: 'assets/images/Icons/Search.svg',
                  isActive: currentIndex == 3,
                  onTap: () => onItemTap(3),
                  label: 'Search',
                ),
              ),
            ),
            // 5. Vault
            Expanded(
              child: Center(
                child: _NavItemPill(
                  svgPath: 'assets/images/Icons/warrenty.svg',
                  isActive: currentIndex == 4,
                  onTap: () => onItemTap(4),
                  label: 'Vault',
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            width: 48,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive ? AppColors.navBarActivePill : Colors.transparent,
              borderRadius: BorderRadius.circular(24),
            ),
            child: SvgPicture.asset(
              svgPath,
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                isActive ? AppColors.navBarActiveIcon : AppColors.navBarInactiveIcon,
                BlendMode.srcIn,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 10,
              fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              color: isActive ? Colors.white : AppColors.navBarInactiveIcon,
            ),
          ),
        ],
      ),
    );
  }
}
