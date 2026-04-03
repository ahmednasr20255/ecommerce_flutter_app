import 'package:get/get.dart';

class ProfileController extends GetxController {
  final String userName = 'Ahmed Nasr';
  final String userEmail = 'ahmednasr202223@gmail.com';

  /// Add `assets/images/profile/user_profile.png` (or any image) to show a circular avatar.
  static const String profileImageAsset = 'assets/images/profile/user_profile.png';

  final RxBool notificationsEnabled = true.obs;
  final RxBool darkModeEnabled = false.obs;

  void setNotifications(bool value) => notificationsEnabled.value = value;

  void setDarkMode(bool value) => darkModeEnabled.value = value;
}
