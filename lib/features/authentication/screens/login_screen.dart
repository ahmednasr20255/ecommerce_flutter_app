import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../../../utils/constants/sizes.dart';
import '../../../data/controllers/login_controller.dart';
import '../widgets/auth_divider.dart';
import '../widgets/login_form.dart';
import '../widgets/login_header.dart';
import '../widgets/social_icon_button.dart';

class LoginScreen extends GetView<LoginController> {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is properly initialized
    final controller = Get.find<LoginController>();
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LoginHeader(),
              const SizedBox(height: 24),
              const LoginForm(),
              const SizedBox(height: 12),
              if (kDebugMode) ...[
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                    foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                  ),
                  onPressed: () => Get.offAllNamed('/menu'),
                  child: const Text('Go to Home (Debug)'),
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Obx(
                    () => Checkbox(
                      value: controller.rememberMe.value,
                      onChanged: controller.toggleRememberMe,
                    ),
                  ),
                  const Text('Remember me'),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Get.toNamed('/forgot-password'),
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: controller.login,
                child: Obx(() => controller.isLoading.value 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Sign In')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Get.toNamed('/signup'),
                child: const Text('Create Account'),
              ),
              const SizedBox(height: 20),
              const AuthDivider(text: 'Or sign in with'),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SocialIconButton(
                    tooltip: 'Google',
                    onPressed: controller.signInWithGoogle,
                    child: const Text(
                      'G',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SocialIconButton(
                    tooltip: 'Facebook',
                    onPressed: controller.signInWithFacebook,
                    child: const Text(
                      'f',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
