import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:taskflow/core/l10n/app_loc.dart';
import '../../core/theme/colors.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  int _idx(BuildContext ctx) {
    final loc = GoRouterState.of(ctx).uri.toString();
    if (loc.startsWith('/tasks')) return 1;
    if (loc.startsWith('/projects')) return 2;
    if (loc.startsWith('/settings')) return 3;
    return 0;
  }

  void _onTap(BuildContext ctx, int i) {
    switch (i) {
      case 0:
        ctx.go('/home');
        break;
      case 1:
        ctx.go('/tasks');
        break;
      case 2:
        ctx.go('/projects');
        break;
      case 3:
        ctx.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext ctx) {
    final l = L.of(ctx)!;
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    final idx = _idx(ctx);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? C.bgCard : Colors.white,
          border: Border(
            top: BorderSide(
              color: isDark ? C.border : Colors.grey.shade200,
              width: 1,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: l.home,
                  isActive: idx == 0,
                  onTap: () => _onTap(ctx, 0),
                ),
                _NavItem(
                  icon: Icons.task_outlined,
                  activeIcon: Icons.task,
                  label: l.tasks,
                  isActive: idx == 1,
                  onTap: () => _onTap(ctx, 1),
                ),
                _NavItem(
                  icon: Icons.folder_outlined,
                  activeIcon: Icons.folder,
                  label: l.projects,
                  isActive: idx == 2,
                  onTap: () => _onTap(ctx, 2),
                ),
                _NavItem(
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: l.settings,
                  isActive: idx == 3,
                  onTap: () => _onTap(ctx, 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext ctx) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive 
              ? C.accent.withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(C.radiusInner),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive ? activeIcon : icon,
              color: isActive 
                  ? C.accent
                  : (isDark ? C.textSecondary : Colors.grey.shade600),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive 
                    ? C.accent
                    : (isDark ? C.textSecondary : Colors.grey.shade600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
