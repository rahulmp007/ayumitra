import 'package:ayumitra/src/features/auth/bindings/auth_binding.dart';
import 'package:ayumitra/src/features/auth/presentation/pages/login.dart';
import 'package:ayumitra/src/features/splash/bindings/splash_bindings.dart';
import 'package:ayumitra/src/features/splash/presentation/pages/splash.dart';

import 'package:get/get.dart';
import 'app_routes.dart';

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const Splash(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const Login(),
      binding: AuthBinding(),
    ),
  ];
}
