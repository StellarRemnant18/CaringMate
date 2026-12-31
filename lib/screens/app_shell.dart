
import 'package:flutter/material.dart';

import '../core/app_navigation.dart';
import '../core/app_theme.dart';
import '../models/auth_user.dart';
import '../services/auth_service.dart';
import 'care_page.dart';
import 'dashboard_page.dart';
import 'health_page.dart';
import 'profile_page.dart';
import 'services_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.user,
    required this.authService,
  });

  final AuthUser user;
  final AuthService authService;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  late final ValueNotifier<AuthUser> _userNotifier;

  final _tabNavigatorKeys = List<GlobalKey<NavigatorState>>.generate(
    5,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  void initState() {
    super.initState();
    _userNotifier = ValueNotifier<AuthUser>(widget.user);
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.user != widget.user) {
      _userNotifier.value = widget.user;
    }
  }

  @override
  void dispose() {
    _userNotifier.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  void _openPageOnTab(int index, Widget page) {
    _selectTab(index);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _tabNavigatorKeys[index].currentState?.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => page,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ValueListenableBuilder<AuthUser>(
        valueListenable: _userNotifier,
        builder: (context, user, child) {
          return DashboardPage(
            displayName: user.displayName,
          );
        },
      ),
      const HealthPage(),
      const CarePage(),
      const ServicesPage(),
      ValueListenableBuilder<AuthUser>(
        valueListenable: _userNotifier,
        builder: (context, user, child) {
          return ProfilePage(
            user: user,
            authService: widget.authService,
          );
        },
      ),
    ];

    final tabNavigators = List<Widget>.generate(
      pages.length,
      (index) => Navigator(
        key: _tabNavigatorKeys[index],
        onGenerateRoute: (_) => MaterialPageRoute<void>(
          builder: (_) => pages[index],
        ),
      ),
    );

    return Scaffold(
      body: AppShellNavigation(
        selectTab: _selectTab,
        openPage: _openPageOnTab,
        child: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: tabNavigators,
          ),
        ),
      ),
      bottomNavigationBar: _PrimaryBottomNavigationBar(
        selectedIndex: _selectedIndex,
        onSelected: _selectTab,
      ),
    );
  }
}

class _PrimaryBottomNavigationBar extends StatelessWidget {
  const _PrimaryBottomNavigationBar({
    required this.selectedIndex,
    required this.onSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;

  static const _destinations = <({String label, IconData icon})>[
    (label: 'Home', icon: Icons.home_rounded),
    (label: 'Health', icon: Icons.monitor_heart_rounded),
    (label: 'Care', icon: Icons.favorite_rounded),
    (label: 'Services', icon: Icons.explore_rounded),
    (label: 'Profile', icon: Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : brandNavy;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: dark
                ? const Color(0xFF263B3A)
                : const Color(0xFFE2E8E7),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (var index = 0;
                    index < _destinations.length;
                    index++)
                  Expanded(
                    child: _NavigationDestinationButton(
                      label: _destinations[index].label,
                      icon: _destinations[index].icon,
                      selected: index == selectedIndex,
                      foreground: foreground,
                      onTap: () => onSelected(index),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(
                top: 7,
                bottom: 2,
              ),
              child: Container(
                width: 112,
                height: 4,
                decoration: BoxDecoration(
                  color: dark
                      ? const Color(0xFF586C6A)
                      : const Color(0xFFCBD5D4),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationDestinationButton extends StatelessWidget {
  const _NavigationDestinationButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final selectedColor = Theme.of(context).colorScheme.primary;
    final idleColor = Theme.of(context).colorScheme.onSurfaceVariant;
    final color = selected ? selectedColor : idleColor;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(2, 6, 2, 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 28,
                decoration: BoxDecoration(
                  color: selected
                      ? selectedColor.withOpacity(0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 18,
                  color: color,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  color: selected
                      ? selectedColor
                      : foreground.withOpacity(0.68),
                  fontSize: 11,
                  height: 1,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
