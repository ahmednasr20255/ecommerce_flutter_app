import 'package:get/get.dart';

class HomeController extends GetxController {
  final RxInt currentBannerIndex = 0.obs;

  void onBannerChanged(int index) {
    currentBannerIndex.value = index;
  }
}

