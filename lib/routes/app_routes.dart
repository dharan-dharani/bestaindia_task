import 'package:material_ui/material_ui.dart';

import '../pages/auth/login_page.dart';
import '../pages/auth/change_password_page.dart';
import '../pages/admin/admin_homepage.dart';
import '../pages/user/user_homepage.dart';
import '../pages/admin/user_creationpage.dart';

class AppRoutes {
  static const String login = '/login';
  static const String changePassword = '/change-password';
  static const String admin = '/admin';
  static const String user = '/user';
  static const String userCreation = '/user-creation';

  static final Map<String, WidgetBuilder> routes = {
    login: (_) => const LoginPage(),
    changePassword: (_) => const ChangePasswordPage(),
    admin: (_) => const AdminHomePage(),
    user: (_) => const UserHomePage(),
    userCreation: (_) => const UserCreationPage(),
  };
}
