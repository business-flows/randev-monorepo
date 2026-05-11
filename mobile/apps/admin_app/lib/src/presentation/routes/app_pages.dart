import 'package:get/get.dart';

import '../bindings/admin_bindings.dart';
import '../screens/screens.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.login;
  static const home = Routes.dashboard;

  static final routes = [
    GetPage(
      name: Routes.login,
      page: () => const LoginScreen(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: Routes.dashboard,
      page: () => const DashboardScreen(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: Routes.businesses,
      page: () => const BusinessesScreen(),
      binding: BusinessModerationBinding(),
    ),
    GetPage(
      name: Routes.users,
      page: () => const UsersScreen(),
      binding: UserManagementBinding(),
    ),
    GetPage(
      name: Routes.moderation,
      page: () => const ModerationScreen(),
      binding: BusinessModerationBinding(),
    ),
    GetPage(
      name: Routes.analytics,
      page: () => const AnalyticsScreen(),
      binding: DashboardBinding(),
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsScreen(),
    ),
  ];
}

abstract class Routes {
  Routes._();

  static const login = '/login';
  static const dashboard = '/dashboard';
  static const businesses = '/businesses';
  static const users = '/users';
  static const moderation = '/moderation';
  static const analytics = '/analytics';
  static const settings = '/settings';
}
