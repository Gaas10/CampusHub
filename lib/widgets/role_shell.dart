import 'package:flutter/material.dart';

import 'app_logo.dart';

/// One tab of a role's navigation: its label, icons and screen.
class RoleTab {
  const RoleTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}

/// The frame shared by the Student, Lecturer and Admin shells.
///
/// Phones (narrower than 600 px) get a NavigationBar at the bottom. Tablets
/// and the web get a NavigationRail on the left. Both show the same tabs, so
/// each shell only lists its tabs and this widget does the rest.
class RoleShell extends StatefulWidget {
  const RoleShell({super.key, required this.tabs});

  final List<RoleTab> tabs;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  static const _railBreakpoint = 600.0;

  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    // The key gives each tab its own state, even if two tabs use the same
    // kind of screen.
    final screen = KeyedSubtree(
      key: ValueKey(_index),
      child: widget.tabs[_index].screen,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _railBreakpoint) {
          return Scaffold(
            body: screen,
            bottomNavigationBar: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _select,
              destinations: [
                for (final tab in widget.tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.label,
                  ),
              ],
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              SafeArea(
                right: false,
                child: NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: AppLogo(size: 44),
                  ),
                  destinations: [
                    for (final tab in widget.tabs)
                      NavigationRailDestination(
                        icon: Icon(tab.icon),
                        selectedIcon: Icon(tab.selectedIcon),
                        label: Text(tab.label),
                      ),
                  ],
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: screen),
            ],
          ),
        );
      },
    );
  }
}
