import 'package:get/get.dart';

import '../models/category_model.dart';
import '../models/brand_model.dart';
import '../models/product_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/brand_repository.dart';
import '../repositories/product_repository.dart';

/// Controller for seeding dummy data to Firestore
class DummyDataController extends GetxController {
  final CategoryRepository _categoryRepo = CategoryRepository();
  final BrandRepository _brandRepo = BrandRepository();
  final ProductRepository _productRepo = ProductRepository();

  final RxBool _isSeeding = false.obs;
  final RxString _status = ''.obs;
  final RxDouble _progress = 0.0.obs;

  bool get isSeeding => _isSeeding.value;
  String get status => _status.value;
  double get progress => _progress.value;

  /// Seed all dummy data
  Future<void> seedAllData() async {
    try {
      _isSeeding.value = true;
      _status.value = 'Starting data seeding...';
      _progress.value = 0.0;

      await _seedCategories();
      _progress.value = 0.3;

      await _seedBrands();
      _progress.value = 0.6;

      await _seedProducts();
      _progress.value = 1.0;

      _status.value = 'Data seeding completed successfully!';
      
    } catch (e) {
      _status.value = 'Error seeding data: $e';
    } finally {
      _isSeeding.value = false;
    }
  }

  /// Seed categories
  Future<void> _seedCategories() async {
    _status.value = 'Seeding categories...';

    final categories = [
      CategoryModel(
        id: 'cat_1',
        name: 'Clothes',
        description: 'Fashion apparel and clothing',
        image: 'assets/images/products/clothes/clothes_1.png',
        icon: 'checkroom_rounded',
        sortOrder: 1,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_2',
        name: 'Electronics',
        description: 'Electronic devices and gadgets',
        image: 'assets/images/products/electronics/electronics_1.png',
        icon: 'devices_rounded',
        sortOrder: 2,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_3',
        name: 'Shoes',
        description: 'Footwear and shoes',
        image: 'assets/images/products/shoes/shoes_1.png',
        icon: 'directions_walk_rounded',
        sortOrder: 3,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_4',
        name: 'Beauty',
        description: 'Beauty and personal care products',
        image: 'assets/images/products/Beauty/beauty_1.png',
        icon: 'brush_rounded',
        sortOrder: 4,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_5',
        name: 'Sports',
        description: 'Sports equipment and accessories',
        image: 'assets/images/products/sports/sports_1.png',
        icon: 'sports_soccer_rounded',
        sortOrder: 5,
        createdAt: DateTime.now(),
      ),
      CategoryModel(
        id: 'cat_6',
        name: 'Accessories',
        description: 'Fashion accessories and jewelry',
        image: 'assets/images/products/accessories/accessories_1.png',
        icon: 'watch_rounded',
        sortOrder: 6,
        createdAt: DateTime.now(),
      ),
    ];

    for (final category in categories) {
      await _categoryRepo.createCategory(category);
    }
  }

  /// Seed brands
  Future<void> _seedBrands() async {
    _status.value = 'Seeding brands...';

    final brands = [
      BrandModel(
        id: 'brand_1',
        name: 'Nike',
        description: 'Just Do It - Athletic footwear and apparel',
        logo: 'assets/images/products/shoes/shoes_1.png',
        website: 'https://www.nike.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_2',
        name: 'Zara',
        description: 'Fast fashion for the modern lifestyle',
        logo: 'assets/images/products/clothes/clothes_1.png',
        website: 'https://www.zara.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_3',
        name: 'Apple',
        description: 'Think Different - Premium electronics',
        logo: 'assets/images/products/electronics/electronics_1.png',
        website: 'https://www.apple.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_4',
        name: 'Sephora',
        description: 'Beauty unlimited - Cosmetics and skincare',
        logo: 'assets/images/products/Beauty/beauty_1.png',
        website: 'https://www.sephora.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_5',
        name: 'H&M',
        description: 'Fashion and quality at the best price',
        logo: 'assets/images/products/clothes/clothes_2.png',
        website: 'https://www.hm.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_6',
        name: 'Adidas',
        description: 'Impossible is Nothing - Sportswear giant',
        logo: 'assets/images/products/sports/sports_1.png',
        website: 'https://www.adidas.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_7',
        name: 'Samsung',
        description: 'Innovation for a better tomorrow',
        logo: 'assets/images/products/electronics/electronics_1.png',
        website: 'https://www.samsung.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
      BrandModel(
        id: 'brand_8',
        name: 'L\'Oréal',
        description: 'Because you\'re worth it',
        logo: 'assets/images/products/Beauty/beauty_1.png',
        website: 'https://www.loreal.com',
        isVerified: true,
        isActive: true,
        productCount: 0,
        createdAt: DateTime.now(),
      ),
    ];

    for (final brand in brands) {
      await _brandRepo.createBrand(brand);
    }
  }

  /// Seed products
  Future<void> _seedProducts() async {
    _status.value = 'Seeding products...';

    final products = [
      // Clothes
      ProductModel(
        id: 'prod_1',
        title: 'Blue T-Shirt',
        description: 'Comfortable cotton blue t-shirt perfect for casual wear',
        brand: 'Zara',
        categoryId: 'cat_1',
        images: ['assets/images/products/clothes/clothes_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_1_1',
            size: 'S',
            color: 'Blue',
            price: 25.0,
            stock: 50,
          ),
          const ProductVariation(
            id: 'var_1_2',
            size: 'M',
            color: 'Blue',
            price: 25.0,
            stock: 75,
          ),
          const ProductVariation(
            id: 'var_1_3',
            size: 'L',
            color: 'Blue',
            price: 25.0,
            stock: 60,
          ),
          const ProductVariation(
            id: 'var_1_4',
            size: 'XL',
            color: 'Blue',
            price: 25.0,
            stock: 40,
          ),
        ],
        tags: ['t-shirt', 'cotton', 'casual', 'blue'],
        rating: 4.5,
        reviewCount: 128,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
      ProductModel(
        id: 'prod_2',
        title: 'Red Dress',
        description: 'Elegant red dress for special occasions',
        brand: 'H&M',
        categoryId: 'cat_1',
        images: ['assets/images/products/clothes/clothes_2.png'],
        variations: [
          const ProductVariation(
            id: 'var_2_1',
            size: 'S',
            color: 'Red',
            price: 50.0,
            stock: 30,
          ),
          const ProductVariation(
            id: 'var_2_2',
            size: 'M',
            color: 'Red',
            price: 50.0,
            stock: 45,
          ),
          const ProductVariation(
            id: 'var_2_3',
            size: 'L',
            color: 'Red',
            price: 50.0,
            stock: 35,
          ),
        ],
        tags: ['dress', 'elegant', 'red', 'formal'],
        rating: 4.7,
        reviewCount: 89,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),

      // Shoes
      ProductModel(
        id: 'prod_3',
        title: 'Sneakers',
        description: 'Comfortable running sneakers with excellent cushioning',
        brand: 'Nike',
        categoryId: 'cat_3',
        images: ['assets/images/products/shoes/shoes_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_3_1',
            size: '8',
            color: 'Black',
            price: 80.0,
            stock: 40,
          ),
          const ProductVariation(
            id: 'var_3_2',
            size: '9',
            color: 'Black',
            price: 80.0,
            stock: 55,
          ),
          const ProductVariation(
            id: 'var_3_3',
            size: '10',
            color: 'Black',
            price: 80.0,
            stock: 45,
          ),
          const ProductVariation(
            id: 'var_3_4',
            size: '11',
            color: 'Black',
            price: 80.0,
            stock: 30,
          ),
        ],
        tags: ['sneakers', 'running', 'comfortable', 'black'],
        rating: 4.8,
        reviewCount: 256,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),

      // Electronics
      ProductModel(
        id: 'prod_4',
        title: 'Bluetooth Headset',
        description: 'Wireless bluetooth headset with noise cancellation',
        brand: 'Apple',
        categoryId: 'cat_2',
        images: ['assets/images/products/electronics/electronics_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_4_1',
            size: 'One Size',
            color: 'White',
            price: 95.0,
            stock: 60,
          ),
          const ProductVariation(
            id: 'var_4_2',
            size: 'One Size',
            color: 'Black',
            price: 95.0,
            stock: 80,
          ),
        ],
        tags: ['bluetooth', 'headset', 'wireless', 'apple'],
        rating: 4.6,
        reviewCount: 178,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),

      // Beauty
      ProductModel(
        id: 'prod_5',
        title: 'Skin Care Set',
        description: 'Complete skincare set for daily routine',
        brand: 'Sephora',
        categoryId: 'cat_4',
        images: ['assets/images/products/Beauty/beauty_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_5_1',
            size: 'Full Set',
            color: 'Mixed',
            price: 42.0,
            stock: 35,
          ),
        ],
        tags: ['skincare', 'beauty', 'set', 'daily'],
        rating: 4.4,
        reviewCount: 93,
        isFeatured: false,
        createdAt: DateTime.now(),
      ),

      // Sports
      ProductModel(
        id: 'prod_6',
        title: 'Training Shorts',
        description: 'Athletic training shorts for workout sessions',
        brand: 'Adidas',
        categoryId: 'cat_5',
        images: ['assets/images/products/sports/sports_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_6_1',
            size: 'S',
            color: 'Black',
            price: 35.0,
            stock: 45,
          ),
          const ProductVariation(
            id: 'var_6_2',
            size: 'M',
            color: 'Black',
            price: 35.0,
            stock: 60,
          ),
          const ProductVariation(
            id: 'var_6_3',
            size: 'L',
            color: 'Black',
            price: 35.0,
            stock: 50,
          ),
          const ProductVariation(
            id: 'var_6_4',
            size: 'XL',
            color: 'Black',
            price: 35.0,
            stock: 35,
          ),
        ],
        tags: ['shorts', 'training', 'athletic', 'black'],
        rating: 4.3,
        reviewCount: 67,
        isFeatured: false,
        createdAt: DateTime.now(),
      ),

      // Accessories
      ProductModel(
        id: 'prod_7',
        title: 'Leather Belt',
        description: 'Genuine leather belt with classic buckle',
        brand: 'Zara',
        categoryId: 'cat_6',
        images: ['assets/images/products/accessories/accessories_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_7_1',
            size: 'Medium',
            color: 'Brown',
            price: 30.0,
            stock: 40,
          ),
          const ProductVariation(
            id: 'var_7_2',
            size: 'Large',
            color: 'Brown',
            price: 30.0,
            stock: 35,
          ),
          const ProductVariation(
            id: 'var_7_3',
            size: 'Medium',
            color: 'Black',
            price: 30.0,
            stock: 45,
          ),
          const ProductVariation(
            id: 'var_7_4',
            size: 'Large',
            color: 'Black',
            price: 30.0,
            stock: 40,
          ),
        ],
        tags: ['belt', 'leather', 'accessory', 'classic'],
        rating: 4.2,
        reviewCount: 54,
        isFeatured: false,
        createdAt: DateTime.now(),
      ),

      // Additional products
      ProductModel(
        id: 'prod_8',
        title: 'Wireless Earbuds',
        description: 'True wireless earbuds with charging case',
        brand: 'Samsung',
        categoryId: 'cat_2',
        images: ['assets/images/products/electronics/electronics_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_8_1',
            size: 'One Size',
            color: 'White',
            price: 120.0,
            stock: 55,
          ),
          const ProductVariation(
            id: 'var_8_2',
            size: 'One Size',
            color: 'Black',
            price: 120.0,
            stock: 70,
          ),
        ],
        tags: ['earbuds', 'wireless', 'samsung', 'audio'],
        rating: 4.5,
        reviewCount: 142,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),

      ProductModel(
        id: 'prod_9',
        title: 'Foundation Set',
        description: 'Professional makeup foundation set',
        brand: 'L\'Oréal',
        categoryId: 'cat_4',
        images: ['assets/images/products/Beauty/beauty_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_9_1',
            size: 'Light',
            color: 'Ivory',
            price: 55.0,
            stock: 30,
          ),
          const ProductVariation(
            id: 'var_9_2',
            size: 'Medium',
            color: 'Natural',
            price: 55.0,
            stock: 40,
          ),
          const ProductVariation(
            id: 'var_9_3',
            size: 'Dark',
            color: 'Caramel',
            price: 55.0,
            stock: 25,
          ),
        ],
        tags: ['foundation', 'makeup', 'loreal', 'professional'],
        rating: 4.6,
        reviewCount: 98,
        isFeatured: false,
        createdAt: DateTime.now(),
      ),

      ProductModel(
        id: 'prod_10',
        title: 'Running Shoes',
        description: 'Professional running shoes for athletes',
        brand: 'Nike',
        categoryId: 'cat_5',
        images: ['assets/images/products/shoes/shoes_1.png'],
        variations: [
          const ProductVariation(
            id: 'var_10_1',
            size: '8',
            color: 'Blue',
            price: 110.0,
            stock: 35,
          ),
          const ProductVariation(
            id: 'var_10_2',
            size: '9',
            color: 'Blue',
            price: 110.0,
            stock: 45,
          ),
          const ProductVariation(
            id: 'var_10_3',
            size: '10',
            color: 'Blue',
            price: 110.0,
            stock: 40,
          ),
        ],
        tags: ['running', 'shoes', 'athletic', 'nike'],
        rating: 4.7,
        reviewCount: 203,
        isFeatured: true,
        createdAt: DateTime.now(),
      ),
    ];

    for (final product in products) {
      await _productRepo.createProduct(product);
      
      // Update brand product count
      await _brandRepo.incrementBrandProductCount(
        _getBrandIdByName(product.brand),
      );
    }
  }

  /// Get brand ID by name (helper method)
  String _getBrandIdByName(String brandName) {
    switch (brandName) {
      case 'Nike':
        return 'brand_1';
      case 'Zara':
        return 'brand_2';
      case 'Apple':
        return 'brand_3';
      case 'Sephora':
        return 'brand_4';
      case 'H&M':
        return 'brand_5';
      case 'Adidas':
        return 'brand_6';
      case 'Samsung':
        return 'brand_7';
      case 'L\'Oréal':
        return 'brand_8';
      default:
        return 'brand_unknown';
    }
  }

  /// Clear all data
  Future<void> clearAllData() async {
    try {
      _isSeeding.value = true;
      _status.value = 'Clearing all data...';
      _progress.value = 0.0;

      // Clear products
      final products = await _productRepo.getAllProducts();
      for (final product in products) {
        await _productRepo.deleteProduct(product.id);
      }
      _progress.value = 0.3;

      // Clear brands
      final brands = await _brandRepo.getAllBrands();
      for (final brand in brands) {
        await _brandRepo.deleteBrand(brand.id);
      }
      _progress.value = 0.6;

      // Clear categories
      final categories = await _categoryRepo.getAllCategories();
      for (final category in categories) {
        await _categoryRepo.deleteCategory(category.id);
      }
      _progress.value = 1.0;

      _status.value = 'All data cleared successfully!';
      
    } catch (e) {
      _status.value = 'Error clearing data: $e';
    } finally {
      _isSeeding.value = false;
    }
  }

  }
