import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../data/controllers/auth_controller.dart';

class TermsCheckbox extends GetView<AuthController> {
  const TermsCheckbox({super.key});

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodySmall;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(
          () => Checkbox(
            value: controller.acceptedTerms.value,
            onChanged: controller.toggleAcceptTerms,
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'I agree to the ',
              style: textStyle,
              children: [
                TextSpan(
                  text: 'Privacy Policy',
                  style: textStyle?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  recognizer: controller.buildPrivacyRecognizer(),
                ),
                const TextSpan(text: ' and '),
                TextSpan(
                  text: 'Terms of Use',
                  style: textStyle?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                  recognizer: controller.buildTermsRecognizer(),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

