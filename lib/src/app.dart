import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'ui/routes.dart';
import 'ui/screens/login_screen.dart';
import 'ui/screens/shell_screen.dart';

class EduSmartApp extends StatelessWidget {
  const EduSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, _AppConfig>(
      selector: (_, st) => _AppConfig(
        isDarkMode: st.isDarkMode,
        themeVariant: st.themeVariant,
        textScale: st.textScale,
        accMode: st.accMode,
        // Start at login only if user is not logged in OR user never logged in before.
        showLogin: !st.isLoggedIn || !st.keepSignedIn,
      ),
      shouldRebuild: (a, b) =>
          a.isDarkMode != b.isDarkMode ||
          a.themeVariant != b.themeVariant ||
          a.textScale != b.textScale ||
          a.accMode != b.accMode ||
          a.showLogin != b.showLogin,
      builder: (context, cfg, _) {
        final st = context.read<AppState>();
        return MaterialApp(
          title: 'EduSmart',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(st, Brightness.light),
          darkTheme: buildTheme(st, Brightness.dark),
          themeMode: cfg.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          builder: (context, child) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: TextScaler.linear(cfg.textScale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
          // Use home to avoid route "shake" on app start (login -> redirect -> shell).
          home: cfg.showLogin ? const LoginScreen() : const ShellScreen(),
          onGenerateRoute: Routes.onGenerateRoute,
        );
      },
    );
  }
}

class _AppConfig {
  final bool isDarkMode;
  final ThemeVariant themeVariant;
  final double textScale;
  final AccessibilityMode accMode;
  final bool showLogin;

  const _AppConfig({
    required this.isDarkMode,
    required this.themeVariant,
    required this.textScale,
    required this.accMode,
    required this.showLogin,
  });
}
