import 'package:flutter/material.dart';

class AppShellNavigation extends InheritedWidget {
  const AppShellNavigation({
    super.key,
    required this.selectTab,
    required this.openPage,
    required super.child,
  });

  final ValueChanged<int> selectTab;
  final void Function(int tabIndex, Widget page) openPage;

  static AppShellNavigation of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AppShellNavigation>();
    assert(scope != null, 'AppShellNavigation is missing above this context.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppShellNavigation oldWidget) =>
      oldWidget.selectTab != selectTab || oldWidget.openPage != openPage;
}
