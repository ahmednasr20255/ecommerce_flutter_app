import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_storage/get_storage.dart';

import '../config/firebase_options.dart';

import 'data/repositories/user_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/services/auth_service.dart';
import 'features/shop/controllers/images_controller.dart';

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
import 'features/product/screens/product_detail_screen.dart';
import 'features/shop/bindings/product_binding.dart';
import 'utils/theme/theme.dart';
import 'data/seeder/dummy_data_seeder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize GetStorage FIRST (VERY IMPORTANT)
  await GetStorage.init();

  // 2. Initialize Firebase (check if already initialized)
  Future<void> initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
        debugPrint('Firebase initialized successfully');
      } else {
        debugPrint('Firebase already initialized');
      }
    } catch (e) {
      debugPrint('Firebase initialization failed: $e');
    }
  }

  final firebaseFuture = initializeFirebase();

  // 3. Register core services immediately (don't wait for Firebase)
  try {
    Get.put(UserRepository(), permanent: true);
    Get.put(AuthRepository(), permanent: true);
    Get.put(AuthService(), permanent: true);
  } catch (e) {
    debugPrint('Core service registration failed: $e');
  }

  // 4. Wait for Firebase to complete (non-blocking)
  await firebaseFuture;
  debugPrint('Firebase initialized successfully');

  // 5. Seed data if not already seeded
  final box = GetStorage();
  //box.remove('isSeeded');
  if (!(box.read('isSeeded') ?? false)) {
    debugPrint('Seeding data...');
    await DummyDataSeeder().seedAllData();
    // Seed Blue T-Shirt with correct price types
    box.write('isSeeded', true);
    debugPrint('Seeding completed');
  } else {
    debugPrint('Seeding skipped (already done)');
  }

  const blueTShirtPatchKey = 'blueTShirtColorsAndSizes_v2';
  if (!(box.read(blueTShirtPatchKey) ?? false)) {
    await DummyDataSeeder().ensureBlueTShirtHasAllSizes();
    box.write(blueTShirtPatchKey, true);
  }

  // 6. Register global controllers
  Get.put(ImagesController(), permanent: true);

  // 7. RUN APP immediately (no seeder delays)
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
        GetPage(
          name: '/product-detail',
          page: () => const ProductDetailScreen(
            title: '',
            brand: '',
            price: 0.0,
            originalPrice: 0.0,
            images: ['assets/images/products/clothes/clothes_1.png'],
          ),
          binding: ProductBinding(),
        ),
      ],
    );
  }
}
