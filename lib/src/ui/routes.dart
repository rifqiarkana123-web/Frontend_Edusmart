import 'package:flutter/material.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/shell_screen.dart';
import 'screens/material_detail_screen.dart';
import 'screens/class_detail_screen.dart';
import '../state/app_state.dart';

class Routes {
  static const login = '/login';
  static const shell = '/';
  static const register = '/register';
  static const materialDetail = '/material';
  static const classDetail = '/class';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case classDetail:
        final id = settings.arguments as String;
        return MaterialPageRoute(builder: (_) => ClassDetailScreen(classId: id));
      case materialDetail:
        final args = settings.arguments as MaterialDetailArgs;
        return MaterialPageRoute(builder: (_) => MaterialDetailScreen(args: args));
      case shell:
      default:
        return MaterialPageRoute(builder: (_) => const ShellScreen());
    }
  }
}
