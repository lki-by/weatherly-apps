import 'package:get/get.dart';
import 'package:weatherly/controllers/auth_controller.dart';
import 'core/routes.dart';
import 'screens/splash_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/detail_weather_screen.dart';
import 'screens/profile_screen.dart';

class AppPages {
  static const String initialRoute = Routes.splash;

  static final routes = <GetPage>[
    GetPage(name: Routes.splash, page: () => const SplashScreen()),
    GetPage(name: Routes.welcome, page: () => const WelcomeScreen()),
    GetPage(name: Routes.login, page: () => LoginScreen()),
    GetPage(name: Routes.register, page: () => RegisterScreen()),
    GetPage(name: Routes.home, page: () => HomeScreen()),
    GetPage(
      name: Routes.detail,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return DetailWeatherScreen(
          data: args['data'],
        );
      },
    ),
    GetPage(
      name: Routes.profile,
      page: () {
        final authC = Get.find<AuthController>();
        return ProfileScreen(username: authC.username.value);
      },
    ),
  ];
}
