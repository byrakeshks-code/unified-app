import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';

/// Bottom-nav host that implements the 5-tab layout (Home, Templates, Media,
/// Stickers, Settings) with haptics and M3 styling.
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({super.key, required this.child});

  final Widget child;

  static const _destinations = [
    _Dest('/home', 'Home', Icons.home_outlined, Icons.home_rounded),
    _Dest('/templates', 'Videos', Icons.play_circle_outline, Icons.play_circle_rounded),
    _Dest('/media', 'Media', Icons.collections_outlined, Icons.collections_rounded),
    _Dest('/stickers', 'Stickers', Icons.sticky_note_2_outlined, Icons.sticky_note_2_rounded),
    _Dest('/settings', 'You', Icons.person_outline, Icons.person_rounded),
  ];

  int _indexFor(String location) {
    final i = _destinations.indexWhere((d) => location.startsWith(d.route));
    return i < 0 ? 0 : i;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final selected = _indexFor(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppTheme.space8, 0, AppTheme.space8, AppTheme.space8),
          child: ClipRRect(
            borderRadius: AppTheme.brCard,
            child: NavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (i) {
                HapticFeedback.selectionClick();
                context.go(_destinations[i].route);
              },
              destinations: [
                for (final d in _destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dest {
  const _Dest(this.route, this.label, this.icon, this.selectedIcon);
  final String route;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
