import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/text_strings.dart';
import '../../../data/controllers/auth_controller.dart';

class LoginForm extends GetView<AuthController> {
  const LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.formKey,
      child: Column(
        children: [
          TextFormField(
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: AppTexts.email,
              prefixIcon: Icon(Icons.email_outlined),
            ),
            validator: controller.validateEmail,
          ),
          const SizedBox(height: 12),
          Obx(
            () => TextFormField(
              controller: controller.passwordController,
              textInputAction: TextInputAction.done,
              obscureText: controller.obscurePassword.value,
              decoration: InputDecoration(
                labelText: AppTexts.password,
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: controller.toggleObscure,
                  icon: Icon(
                    controller.obscurePassword.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: controller.validatePassword,
              onFieldSubmitted: (_) => controller.submit(),
            ),
          ),
        ],
      ),
    );
  }
}

