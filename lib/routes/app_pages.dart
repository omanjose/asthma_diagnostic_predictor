import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/prediction_controller.dart';
import '../views/history_screen.dart';
import '../views/home_screen.dart';
import '../views/login_screen.dart';
import '../views/prediction_screen.dart';
import '../views/profile_screen.dart';
import '../views/result_screen.dart';
import '../views/signup_screen.dart';
import '../views/splash_screen.dart';
import 'app_routes.dart';

class AppPages {
  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashScreen(),
    ),
    GetPage(
      name: Routes.LOGIN,
      page: () => LoginScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: Routes.SIGNUP,
      page: () => SignupScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
    GetPage(
      name: Routes.HOME,
      page: () => HomeScreen(),
      bindings: [
        BindingsBuilder(() {
          Get.lazyPut<AuthController>(() => AuthController());
          Get.lazyPut<PredictionController>(() => PredictionController());
        }),
      ],
    ),
    GetPage(
      name: Routes.PREDICTION,
      page: () => PredictionScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<PredictionController>(() => PredictionController());
      }),
    ),
    GetPage(
      name: Routes.RESULT,
      page: () => ResultScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<PredictionController>(() => PredictionController());
      }),
    ),
    GetPage(
      name: Routes.HISTORY,
      page: () => HistoryScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<PredictionController>(() => PredictionController());
      }),
    ),
    GetPage(
      name: Routes.PROFILE,
      page: () => ProfileScreen(),
      binding: BindingsBuilder(() {
        Get.lazyPut<AuthController>(() => AuthController());
      }),
    ),
  ];
}