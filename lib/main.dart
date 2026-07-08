import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'controllers/quiz_controller.dart';
import 'screens/home_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/result_screen.dart';
import 'screens/review_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set system UI overlay style for seamless aesthetics
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  bool isLight = false;

  try {
    final prefs = await SharedPreferences.getInstance();
    isLight = prefs.getBool('theme_light') ?? false;
  } catch (e) {
    // ignore
  }

  // Inject GetX Controller
  final controller = Get.put(QuizController());
  
  // Initialize with persisted settings
  controller.themeMode.value = isLight ? ThemeMode.light : ThemeMode.dark;

  runApp(const DeveloperLanguageQuizApp());
}

class DeveloperLanguageQuizApp extends StatelessWidget {
  const DeveloperLanguageQuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<QuizController>();

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFFFF9933),
      scaffoldBackgroundColor: Colors.black,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFFF9933),      // Saffron Accent
        secondary: Color(0xFFFFD700),    // Vibrant Gold
        surface: Color(0xFF140226),      // Deep Midnight purple
        error: Color(0xFFD32F2F),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white, fontSize: 16),
        bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
        headlineLarge: TextStyle(color: Colors.amber, fontSize: 32, fontWeight: FontWeight.bold),
      ),
    );

    final lightTheme = ThemeData(
      brightness: Brightness.light,
      primaryColor: const Color(0xFFFF9933),
      scaffoldBackgroundColor: const Color(0xFFFCF8F2), // Warm Cream
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFFF9933),      // Saffron Accent
        secondary: Color(0xFFFFB74D),    // Muted Saffron
        surface: Colors.white,
        error: Color(0xFFD32F2F),
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Color(0xFF2C1600), fontSize: 16),
        bodyMedium: TextStyle(color: Color(0xFF5C3C1C), fontSize: 14),
        headlineLarge: TextStyle(color: Color(0xFFFF6600), fontSize: 32, fontWeight: FontWeight.bold),
      ),
    );

    return Obx(() => GetMaterialApp(
      title: 'Dev Quiz Master',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: controller.themeMode.value,
      
      // Routing Setup
      initialRoute: '/home',
      getPages: [
        GetPage(
          name: '/home',
          page: () => HomeScreen(),
          transition: Transition.fade,
        ),
        GetPage(
          name: '/quiz',
          page: () => const QuizScreen(),
          transition: Transition.rightToLeftWithFade,
        ),
        GetPage(
          name: '/result',
          page: () => const ResultScreen(),
          transition: Transition.fadeIn,
        ),
        GetPage(
          name: '/review',
          page: () => ReviewScreen(),
          transition: Transition.downToUp,
        ),
      ],
    ));
  }
}
