import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/sizes.dart';
import '../../authentication/widgets/auth_divider.dart';
import '../../authentication/widgets/social_icon_button.dart';
import '../../../data/controllers/auth_controller.dart';
import '../widgets/signup_form.dart';
import '../widgets/terms_checkbox.dart';

class SignupScreen extends GetView<AuthController> {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xxl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SignupForm(),
              const SizedBox(height: 12),
              const TermsCheckbox(),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => controller.submit(),
                child: const Text('Create Account'),
              ),
              const SizedBox(height: 20),
              const AuthDivider(text: 'Or sign up with'),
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

