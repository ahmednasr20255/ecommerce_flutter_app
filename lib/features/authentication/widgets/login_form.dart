import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/text_strings.dart';
import '../../../data/controllers/login_controller.dart';

class LoginForm extends GetView<LoginController> {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure controller is properly initialized
    if (!Get.isRegistered<LoginController>()) {
      return const Center(child: CircularProgressIndicator());
    }

    final controller = Get.find<LoginController>();

    return Form(
      child: Column(
        children: [
          // Email field - simple form without Obx
          TextFormField(
            key: const ValueKey('email_field'),
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: AppTexts.email,
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: controller.validateEmail,
            autofocus: true, // Auto-focus for better UX
          ),
          const SizedBox(height: 12),
          
          // Password field - only Obx for password visibility
          TextFormField(
            key: const ValueKey('password_field'),
            controller: controller.passwordController,
            textInputAction: TextInputAction.done,
            obscureText: !controller.isPasswordVisible.value,
            decoration: InputDecoration(
              labelText: AppTexts.password,
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: Obx(
                () => IconButton(
                  onPressed: controller.togglePasswordVisibility,
                  icon: Icon(
                    controller.isPasswordVisible.value
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            validator: controller.validatePassword,
            onFieldSubmitted: (_) => controller.login(),
          ),
        ],
      ),
    );
  }
}

