import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/appbar/appbar.dart';
import '../../../common/widgets/products/main_product_image.dart';
import '../controllers/images_controller.dart';

/// Product detail screen
class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final ImagesController imagesController;
  final List<String> _images = [
    'assets/images/products/clothes/clothes_1.png',
    'assets/images/products/clothes/clothes_2.png',
    'assets/images/products/electronics/electronics_1.png',
  ];
  int _selectedImageIndex = 0;

  @override
  void initState() {
    super.initState();
    // Get controller (already registered globally)
    imagesController = Get.find<ImagesController>();
    
    // Initialize controller with product images
    if (_images.isNotEmpty) {
      imagesController.productImages.assignAll(_images);
      imagesController.selectedImage.value = _images.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: TAppBar(
        showBackArrow: true,
        title: Text(
          'Product Details',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Product image
            MainProductImage(
              height: 300,
              borderRadius: 12,
            ),
            
            SizedBox(height: 24),
            
            // Product info placeholder
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Product Title',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Product description goes here...',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
