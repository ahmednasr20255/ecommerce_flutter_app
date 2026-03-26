import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'features/authentication/screens/login_screen.dart';
import 'features/authentication/bindings/login_binding.dart';
import 'features/onboarding/bindings/onboarding_binding.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'utils/theme/theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce App',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/onboarding',
      getPages: [
        GetPage(
          name: '/onboarding',
          page: () => const OnboardingScreen(),
          binding: OnboardingBinding(),
        ),
        GetPage(
          name: '/login',
          page: () => const LoginScreen(),
          binding: LoginBinding(),
        ),
      ],
    );
  }
}
