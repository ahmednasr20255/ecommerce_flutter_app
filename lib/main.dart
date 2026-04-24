import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';

import '../config/firebase_options.dart';

import 'data/repositories/user_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/services/auth_service.dart';

import 'features/authentication/screens/login_screen.dart';
import 'features/authentication/bindings/auth_binding.dart';
import 'features/authentication/bindings/login_binding.dart';
import 'features/authentication/bindings/app_start_binding.dart';
import 'features/authentication/screens/splash_screen.dart';
import 'features/authentication/screens/signup_screen.dart';
import 'features/authentication/bindings/forget_password_binding.dart';
import 'features/authentication/screens/forgot_password_screen.dart';
import 'features/authentication/screens/reset_password_screen.dart';
import 'features/authentication/bindings/verify_email_binding.dart';
import 'features/authentication/screens/verify_email_screen.dart';
import 'features/authentication/screens/success_screen.dart';
import 'features/home/bindings/home_binding.dart';
import 'features/navigation/bindings/navigation_binding.dart';
import 'features/profile/bindings/profile_binding.dart';
import 'features/navigation/screens/navigation_menu.dart';
import 'features/onboarding/bindings/onboarding_binding.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/cart/bindings/cart_binding.dart';
import 'features/cart/screens/cart_screen.dart';
import 'features/checkout/screens/checkout_order_success_screen.dart';
import 'features/checkout/screens/checkout_screen.dart';
import 'features/shop/bindings/shop_binding.dart';
import 'features/shop/bindings/wishlist_binding.dart';
import 'features/orders/bindings/orders_binding.dart';
import 'features/orders/models/order_model.dart';
import 'features/orders/screens/order_details_screen.dart';
import 'features/orders/screens/orders_screen.dart';
import 'features/shop/screens/subcategories_screen.dart';
import 'features/shop/screens/wishlist_screen.dart';
import 'utils/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize GetStorage FIRST (VERY IMPORTANT)
  await GetStorage.init();

  try {
    // 2. Initialize Firebase (VERY IMPORTANT)
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully');
  } on FirebaseException catch (e) {
    debugPrint('Firebase initialization failed: ${e.code} - ${e.message}');
    // Handle specific Firebase errors
    if (e.code.contains('google-play-services') ||
        e.code.contains('play-services')) {
      debugPrint('Google Play Services not available - using fallback mode');
      // Continue with app launch in limited mode
    } else {
      debugPrint(
          'Firebase initialization failed - continuing with limited functionality');
    }
  } catch (e) {
    debugPrint('Unexpected error during Firebase initialization: $e');
    // Continue with app launch even if Firebase fails
  }

  // Register core services and repositories before app starts
  try {
    // Register core repositories and services
    Get.put(UserRepository(), permanent: true);
    Get.put(AuthRepository(), permanent: true);
    Get.put(AuthService(), permanent: true);
    debugPrint('Core services and repositories registered successfully');
  } catch (e) {
    debugPrint('Core service registration failed: $e');
  }

  // 3. RUN SEEDER (ONLY AFTER FIREBASE IS READY)
  try {
    debugPrint('');
    //await DummyDataSeeder().seedAllData();
    debugPrint('Seeder completed successfully');
    debugPrint(' Seeder completed successfully');
  } catch (e) {
    debugPrint(' Seeder failed: $e');
    // Continue with app launch even if seeder fails
  }

  // 4. RUN APP
  debugPrint(' Starting Flutter app...');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-Commerce App',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/splash',
      smartManagement: SmartManagement.onlyBuilder,
      getPages: [
        GetPage(
          name: '/splash',
          page: () => const SplashScreen(),
          binding: AppStartBinding(),
        ),
        GetPage(
          name: '/onboarding',
          page: () => const OnboardingScreen(),
          binding: OnboardingBinding(),
        ),
        GetPage(
          name: '/login',
          page: () => const LoginScreen(),
          binding: LoginBinding(),
        ),
        GetPage(
          name: '/signup',
          page: () => const SignupScreen(),
          binding: AuthBinding(),
        ),
        GetPage(
          name: '/forgot-password',
          page: () => const ForgotPasswordScreen(),
          binding: ForgetPasswordBinding(),
        ),
        GetPage(
          name: '/reset-password',
          page: () => const ResetPasswordScreen(),
        ),
        GetPage(
          name: '/verify-email',
          page: () => const VerifyEmailScreen(),
          binding: VerifyEmailBinding(),
        ),
        GetPage(
          name: '/success',
          page: () => const SuccessScreen(),
        ),
        GetPage(
          name: '/menu',
          page: () => const NavigationMenu(),
          bindings: [
            NavigationBinding(),
            HomeBinding(),
            ShopBinding(),
            WishlistBinding(),
            CartBinding(),
            OrdersBinding(),
            ProfileBinding(),
          ],
        ),
        GetPage(
          name: '/home',
          page: () => const NavigationMenu(),
          bindings: [
            NavigationBinding(),
            HomeBinding(),
            ShopBinding(),
            WishlistBinding(),
            CartBinding(),
            OrdersBinding(),
            ProfileBinding(),
          ],
        ),
        GetPage(
          name: '/cart',
          page: () => const CartScreen(),
          bindings: [CartBinding(), OrdersBinding()],
        ),
        GetPage(
          name: '/checkout',
          page: () => const CheckoutScreen(),
          bindings: [CartBinding(), OrdersBinding()],
        ),
        GetPage(
          name: '/checkout-success',
          page: () => const CheckoutOrderSuccessScreen(),
        ),
        GetPage(
          name: '/orders',
          page: () => const OrdersScreen(),
          binding: OrdersBinding(),
        ),
        GetPage(
          name: '/order-details',
          page: () {
            final args = Get.arguments;
            if (args is OrderModel) {
              return OrderDetailsScreen(order: args);
            }
            return Scaffold(
              appBar: AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Get.back(),
                ),
              ),
              body: const Center(child: Text('Order not found')),
            );
          },
          binding: OrdersBinding(),
        ),
        GetPage(
          name: '/wishlist',
          page: () => const WishlistScreen(),
          binding: WishlistBinding(),
        ),
        GetPage(
          name: '/subcategories',
          page: () {
            final all = Get.parameters['all'];
            if (all == '1' || all == 'true') {
              return const SubcategoriesScreen(showAllProducts: true);
            }
            final category = Get.parameters['category'];
            return SubcategoriesScreen(
              category: category != null && category.isNotEmpty
                  ? category
                  : 'Clothes',
            );
          },
          bindings: [WishlistBinding(), CartBinding()],
        ),
      ],
    );
  }
}
