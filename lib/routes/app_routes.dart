import 'package:material_ui/material_ui.dart';

import '../pages/auth/login_page.dart';
import '../pages/auth/forgot_password_screen.dart';
import '../pages/auth/verify_otp_screen.dart';
import '../pages/auth/reset_password_screen.dart';
import '../pages/auth/change_password_page.dart';
import '../pages/admin/admin_homepage.dart';
import '../pages/user/user_homepage.dart';
import '../pages/admin/user_creationpage.dart';
import '../pages/user/product_detail_page.dart';

class AppRoutes {
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOTP = '/verify-otp';
  static const String resetPassword = '/reset-password';
  static const String changePassword = '/change-password';
  static const String admin = '/admin';
  static const String user = '/user';
  static const String userCreation = '/user-creation';
  static const String productDetail = '/product-detail';

  static final Map<String, WidgetBuilder> routes = {
    login: (_) => const LoginPage(),
    forgotPassword: (_) => const ForgotPasswordScreen(),
    verifyOTP: (_) => const VerifyOTPScreen(),
    resetPassword: (_) => const ResetPasswordScreen(),
    changePassword: (_) => const ChangePasswordPage(),
    admin: (_) => const AdminHomePage(),
    user: (_) => const UserHomePage(),
    userCreation: (_) => const UserCreationPage(),
    productDetail: (_) => const ProductDetailPage(productId: 1),
  };
}
