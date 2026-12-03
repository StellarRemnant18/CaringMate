
import 'package:flutter/material.dart';

import 'core/app_state.dart';
import 'core/app_theme.dart';
import 'screens/auth_gate.dart';
import 'widgets/caring_mate_splash.dart';

class CarelderApp extends StatefulWidget {
  const CarelderApp({super.key});

  @override
  State<CarelderApp> createState() => _CarelderAppState();
}

class _CarelderAppState extends State<CarelderApp> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;

      setState(() {
        _showSplash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return MaterialApp(
      title: 'CaringMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: controller.themeMode,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);

        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(
              controller.largeTextEnabled ? 1.12 : 1,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _showSplash
          ? const CaringMateSplash()
          : const AuthGate(),
    );
  }
}
