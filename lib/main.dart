import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/unity/unity_bridge_service.dart';
import 'presentation/controllers/ar_controller.dart';
import 'presentation/screens/splash_screen.dart';
import 'presentation/screens/onboarding_screen.dart';
import 'presentation/screens/ar_camera_screen.dart';
import 'presentation/screens/result_screen.dart';
import 'presentation/screens/premium_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  // Init storage
  await GetStorage.init();

  // Register services
  Get.put(UnityBridgeService(), permanent: true);
  Get.put(ARController(), permanent: true);

  runApp(const BugzzApp());
}

class BugzzApp extends StatelessWidget {
  const BugzzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Bugzz AR',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF4444),
          secondary: Color(0xFFFF6B00),
        ),
        fontFamily: 'Roboto',
      ),
      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/onboarding', page: () => const OnboardingScreen()),
        GetPage(
          name: '/camera',
          page: () => const ARCameraScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/result',
          page: () => const ResultScreen(),
          transition: Transition.downToUp,
        ),
        GetPage(
          name: '/premium',
          page: () => const PremiumScreen(),
          transition: Transition.downToUp,
        ),
      ],
    );
  }
}
