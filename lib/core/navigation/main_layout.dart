import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:stardust/core/localization/stardust_localizations.dart';
import 'package:stardust/core/theme/theme.dart';
import 'package:stardust/core/widgets/glass_container.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/dashboard')) return 0;
    if (location.startsWith('/sky-map')) return 1;
    if (location.startsWith('/ar-observation')) return 2;
    if (location.startsWith('/journal')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        GoRouter.of(context).go('/dashboard');
        break;
      case 1:
        GoRouter.of(context).go('/sky-map');
        break;
      case 2:
        GoRouter.of(context).go('/ar-observation');
        break;
      case 3:
        GoRouter.of(context).go('/journal');
        break;
      case 4:
        GoRouter.of(context).go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final int selectedIndex = _calculateSelectedIndex(context);
    final l10n = context.l10n;

    return Scaffold(
      extendBody:
          true, // Crucial for showing blurred glass bar over screen contents
      body: child,
      bottomNavigationBar: Container(
        margin: EdgeInsets.fromLTRB(
          12,
          0,
          12,
          12 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24.0),
          boxShadow: glowShadow(
            color: AppColors.primaryAccent,
            radius: 10,
            opacity: 0.15,
          ),
        ),
        child: GlassContainer(
          borderRadius: 24.0,
          padding: EdgeInsets.zero,
          borderColor: AppColors.glassBorder.withOpacity(0.15),
          borderWidth: 1.0,
          child: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: (index) => _onItemTapped(index, context),
            backgroundColor: Colors.transparent,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColors.highlight,
            unselectedItemColor: AppColors.textSecondary.withOpacity(0.6),
            selectedLabelStyle: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 10,
            ),
            unselectedLabelStyle: const TextStyle(fontSize: 10),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.dashboard_rounded),
                activeIcon: const Icon(
                  Icons.dashboard_rounded,
                  color: AppColors.highlight,
                ),
                label: l10n.text('dashboard'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.map_outlined),
                activeIcon: const Icon(
                  Icons.map_rounded,
                  color: AppColors.highlight,
                ),
                label: l10n.text('skyMap'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.camera_alt_outlined),
                activeIcon: const Icon(
                  Icons.camera_alt_rounded,
                  color: AppColors.highlight,
                ),
                label: l10n.text('arView'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.book_outlined),
                activeIcon: const Icon(
                  Icons.book_rounded,
                  color: AppColors.highlight,
                ),
                label: l10n.text('journal'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.settings_outlined),
                activeIcon: const Icon(
                  Icons.settings_rounded,
                  color: AppColors.highlight,
                ),
                label: l10n.text('settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
