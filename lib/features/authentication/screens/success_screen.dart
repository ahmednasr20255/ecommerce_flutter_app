import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/image_strings.dart';
import '../../../utils/constants/sizes.dart';
import '../widgets/success_widget.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xxl),
          child: SuccessWidget(
            imagePath: AppImages.appLogo,
            title: 'Email verified',
            subtitle: 'Your email has been successfully verified.',
            buttonText: 'Go to Login',
            onPressed: () => Get.offAllNamed('/login'),
          ),
        ),
      ),
    );
  }
}

