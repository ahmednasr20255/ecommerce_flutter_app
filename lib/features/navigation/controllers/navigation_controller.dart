import 'package:get/get.dart';

class NavigationController extends GetxController {
  static const int tabHome = 0;
  static const int tabStore = 1;
  static const int tabWishlist = 2;
  static const int tabProfile = 3;

  /// Must match [NavigationMenu] tab count (Home, Store, Wishlist, Profile).
  static const int tabCount = 4;

  final RxInt selectedIndex = 0.obs;

  int _clampTabIndex(int index) {
    if (index < 0) return 0;
    if (index >= tabCount) return tabCount - 1;
    return index;
  }

  @override
  void onInit() {
    super.onInit();
    // Hot reload / stale state can leave an invalid index; normalize once.
    selectedIndex.value = _clampTabIndex(selectedIndex.value);
  }

  void changeIndex(int index) {
    selectedIndex.value = _clampTabIndex(index);
  }

  void goToWishlist() {
    changeIndex(tabWishlist);
  }
}

