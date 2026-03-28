import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/sizes.dart';
import '../controllers/forgot_password_controller.dart';
import '../widgets/success_widget.dart';

class ResetPasswordScreen extends StatelessWidget {
  const ResetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xxl),
          child: SuccessWidget(
            imagePath: AppImages.appLogo,
            title: 'Check your email',
            subtitle: 'We have sent a password reset link',
            buttonText: 'Done',
            onPressed: () => Get.offAllNamed('/login'),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSizes.xxl, 0, AppSizes.xxl, AppSizes.xxl),
          child: TextButton(
            onPressed: () {
              if (Get.isRegistered<ForgotPasswordController>()) {
                Get.find<ForgotPasswordController>().resendEmail();
              } else {
                Get.snackbar(
                  'Password Reset',
                  'Reset email resent.',
                  snackPosition: SnackPosition.BOTTOM,
                  margin: const EdgeInsets.all(16),
                );
              }
            },
            child: const Text('Resend Email'),
          ),
        ),
      ),
    );
  }
}

