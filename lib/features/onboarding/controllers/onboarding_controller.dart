import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/image_strings.dart';

class OnboardingItem {
  const OnboardingItem({
    required this.imagePath,
    required this.title,
    required this.subtitle,
  });

  final String imagePath;
  final String title;
  final String subtitle;
}

class OnboardingController extends GetxController {
  final PageController pageController = PageController();
  final RxInt currentPageIndex = 0.obs;

  final List<OnboardingItem> pages = const [
    OnboardingItem(
      imagePath: AppImages.onboarding1,
      title: 'Discover Great Products',
      subtitle: 'Browse thousands of items picked for your daily needs.',
    ),
    OnboardingItem(
      imagePath: AppImages.onboarding2,
      title: 'Fast & Secure Checkout',
      subtitle: 'Save your address and pay quickly with trusted methods.',
    ),
    OnboardingItem(
      imagePath: AppImages.onboarding3,
      title: 'Track Every Order',
      subtitle: 'Get real-time updates from order confirmation to delivery.',
    ),
  ];

  bool get isLastPage => currentPageIndex.value == pages.length - 1;

  void onPageChanged(int index) {
    currentPageIndex.value = index;
  }

  void goToNextPage() {
    if (isLastPage) {
      skip();
      return;
    }

    pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void skip() {
    Get.toNamed('/login');
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
