import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Production-Safe Firebase Dummy Data Seeder
///
/// This seeder is designed to populate Firestore with initial mock data
/// while preventing any data duplication using Firestore flags.
class DummyDataSeeder {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Blue T-Shirt: Blue / Red / Black × S, M, L, XL.
  static const List<Map<String, dynamic>> blueTShirtVariations = [
    {
      'id': 'var_1_1',
      'size': 'S',
      'color': 'Blue',
      'price': 25.0,
      'stock': 50,
      'image': 'assets/images/products/clothes/clothes_1.png',
    },
    {
      'id': 'var_1_2',
      'size': 'M',
      'color': 'Blue',
      'price': 25.0,
      'stock': 75,
      'image': 'assets/images/products/clothes/clothes_1.png',
    },
    {
      'id': 'var_1_3',
      'size': 'L',
      'color': 'Blue',
      'price': 25.0,
      'stock': 60,
      'image': 'assets/images/products/clothes/clothes_1.png',
    },
    {
      'id': 'var_1_4',
      'size': 'XL',
      'color': 'Blue',
      'price': 25.0,
      'stock': 40,
      'image': 'assets/images/products/clothes/clothes_1.png',
    },
    {
      'id': 'var_1_5',
      'size': 'S',
      'color': 'Red',
      'price': 27.0,
      'stock': 30,
      'image': 'assets/images/products/clothes/clothes_4.png',
    },
    {
      'id': 'var_1_6',
      'size': 'M',
      'color': 'Red',
      'price': 27.0,
      'stock': 35,
      'image': 'assets/images/products/clothes/clothes_4.png',
    },
    {
      'id': 'var_1_7',
      'size': 'L',
      'color': 'Red',
      'price': 27.0,
      'stock': 28,
      'image': 'assets/images/products/clothes/clothes_4.png',
    },
    {
      'id': 'var_1_8',
      'size': 'XL',
      'color': 'Red',
      'price': 27.0,
      'stock': 22,
      'image': 'assets/images/products/clothes/clothes_4.png',
    },
    {
      'id': 'var_1_9',
      'size': 'S',
      'color': 'Black',
      'price': 29.0,
      'stock': 20,
      'image': 'assets/images/products/clothes/clothes_5.png',
    },
    {
      'id': 'var_1_10',
      'size': 'M',
      'color': 'Black',
      'price': 29.0,
      'stock': 25,
      'image': 'assets/images/products/clothes/clothes_5.png',
    },
    {
      'id': 'var_1_11',
      'size': 'L',
      'color': 'Black',
      'price': 29.0,
      'stock': 18,
      'image': 'assets/images/products/clothes/clothes_5.png',
    },
    {
      'id': 'var_1_12',
      'size': 'XL',
      'color': 'Black',
      'price': 29.0,
      'stock': 15,
      'image': 'assets/images/products/clothes/clothes_5.png',
    },
  ];

  /// Updates [prod_1] variations in Firestore (sizes + colors).
  Future<void> ensureBlueTShirtHasAllSizes() async {
    try {
      await _firestore.collection('products').doc('prod_1').set(
        {'variations': blueTShirtVariations},
        SetOptions(merge: true),
      );
      debugPrint(
        'Blue T-Shirt variations patched (Blue/Red/Black × S/M/L/XL)',
      );
    } catch (e) {
      debugPrint('Blue T-Shirt patch skipped: $e');
    }
  }

  /// Main method to seed all data to Firestore (production-safe)
  Future<void> seedAllData() async {
    debugPrint('=== Starting Production-Safe Firebase Data Seeding ===');

    try {
      // Check if already seeded
      final isAlreadySeeded = await checkIfAlreadySeeded();
      if (isAlreadySeeded) {
        debugPrint('=== Data Already Seeded - Skipping ===');
        return;
      }

      // Seed data in order
      debugPrint('Seeding categories...');
      await seedCategories();
      debugPrint('Categories seeded successfully');

      debugPrint('Seeding brands...');
      await seedBrands();
      debugPrint('Brands seeded successfully');

      debugPrint('Seeding products...');
      await seedProducts();
      debugPrint('Products seeded successfully');

      // Mark as seeded
      await markAsSeeded();
      debugPrint('Marked as seeded in Firestore');

      debugPrint('=== Production-Safe Data Seeding Completed Successfully ===');
    } catch (e) {
      debugPrint('=== Production-Safe Data Seeding Failed ===');
      debugPrint('Error: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  /// Check if data has already been seeded using Firestore flag
  Future<bool> checkIfAlreadySeeded() async {
    try {
      final doc =
          await _firestore.collection('app_config').doc('seed_status').get();
      return doc.exists && doc.data()?['seeded'] == true;
    } catch (e) {
      debugPrint('Error checking seed status: $e');
      return false;
    }
  }

  /// Mark seeding as completed in Firestore
  Future<void> markAsSeeded() async {
    try {
      await _firestore.collection('app_config').doc('seed_status').set({
        'seeded': true,
        'timestamp': FieldValue.serverTimestamp(),
      });
      debugPrint('Seed status marked as completed in Firestore');
    } catch (e) {
      debugPrint('Error marking seed status: $e');
      rethrow;
    }
  }

  /// Seed categories collection with fixed document IDs
  Future<void> seedCategories() async {
    final categories = [
      {
        'id': 'cat_1',
        'name': 'Clothes',
        'image': 'assets/images/products/clothes/clothes_1.png',
        'description': 'Fashion apparel and clothing items',
        'isActive': true,
        'sortOrder': 1,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'cat_2',
        'name': 'Electronics',
        'image': 'assets/images/products/electronics/electronics_1.png',
        'description': 'Electronic devices and gadgets',
        'isActive': true,
        'sortOrder': 2,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'cat_3',
        'name': 'Shoes',
        'image': 'assets/images/products/shoes/shoes_1.png',
        'description': 'Footwear for all occasions',
        'isActive': true,
        'sortOrder': 3,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'cat_4',
        'name': 'Beauty',
        'image': 'assets/images/products/Beauty/beauty_1.png',
        'description': 'Cosmetics and beauty products',
        'isActive': true,
        'sortOrder': 4,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'cat_5',
        'name': 'Sports',
        'image': 'assets/images/products/sports/sports_1.png',
        'description': 'Sports equipment and accessories',
        'isActive': true,
        'sortOrder': 5,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'cat_6',
        'name': 'Accessories',
        'image': 'assets/images/products/accessories/accessories_1.png',
        'description': 'comfortable belt',
        'isActive': true,
        'sortOrder': 6,
        'createdAt': Timestamp.now(),
      },
    ];

    int successCount = 0;
    int failureCount = 0;

    for (final category in categories) {
      try {
        await _firestore
            .collection('categories')
            .doc(category['id'] as String)
            .set(category);
        debugPrint('  - Added category: ${category['name']}');
        successCount++;
      } catch (e) {
        debugPrint('  - Failed to add category ${category['name']}: $e');
        failureCount++;
      }
    }

    debugPrint(
        'Categories seeding completed: $successCount success, $failureCount failures');
  }

  /// Seed brands collection with fixed document IDs
  Future<void> seedBrands() async {
    final brands = [
      {
        'id': 'brand_1',
        'name': 'Nike',
        'image': 'assets/images/products/shoes/shoes_1.png',
        'description': 'Just Do It - Athletic footwear and apparel',
        'website': 'https://www.nike.com',
        'isVerified': true,
        'productCount': 0, // Will be updated when products are added
        'isFeatured': true,
        'isActive': true,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'brand_2',
        'name': 'Zara',
        'image': 'assets/images/products/clothes/clothes_1.png',
        'description': 'Fast fashion retailer with trendy designs',
        'website': 'https://www.zara.com',
        'isVerified': true,
        'productCount': 0,
        'isFeatured': true,
        'isActive': true,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'brand_3',
        'name': 'Apple',
        'image': 'assets/images/products/electronics/electronics_1.png',
        'description': 'Innovation in consumer electronics',
        'website': 'https://www.apple.com',
        'isVerified': true,
        'productCount': 0,
        'isFeatured': true,
        'isActive': true,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'brand_4',
        'name': 'Sephora',
        'image': 'assets/images/products/Beauty/beauty_1.png',
        'description': 'Beauty and cosmetics retailer',
        'website': 'https://www.sephora.com',
        'isVerified': true,
        'productCount': 0,
        'isFeatured': true,
        'isActive': true,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'brand_5',
        'name': 'H&M',
        'image': 'assets/images/products/clothes/clothes_1.png',
        'description': 'Fashion and quality at the best price',
        'website': 'https://www.hm.com',
        'isVerified': true,
        'productCount': 0,
        'isFeatured': true,
        'isActive': true,
        'createdAt': Timestamp.now(),
      },
      {
        'id': 'brand_6',
        'name': 'Adidas',
        'image': 'assets/images/products/shoes/shoes_1.png',
        'description': 'Impossible is Nothing - Sportswear and athletic gear',
        'website': 'https://www.adidas.com',
        'isVerified': true,
        'productCount': 0,
        'isFeatured': true,
        'isActive': true,
        'createdAt': Timestamp.now(),
      },
    ];

    int successCount = 0;
    int failureCount = 0;

    for (final brand in brands) {
      try {
        await _firestore
            .collection('brands')
            .doc(brand['id'] as String)
            .set(brand);
        debugPrint('  - Added brand: ${brand['name']}');
        successCount++;
      } catch (e) {
        debugPrint('  - Failed to add brand ${brand['name']}: $e');
        failureCount++;
      }
    }

    debugPrint(
        'Brands seeding completed: $successCount success, $failureCount failures');
  }

  /// Seed products collection with fixed document IDs
  Future<void> seedProducts() async {
    try {
      // Get category and brand references for linking
      final categorySnapshot = await _firestore.collection('categories').get();
      final brandSnapshot = await _firestore.collection('brands').get();
      debugPrint(
          'Retrieved ${categorySnapshot.docs.length} categories and ${brandSnapshot.docs.length} brands');

      // Create maps for easy lookup
      final categoryMap = {
        for (var doc in categorySnapshot.docs) doc['name'] as String: doc.id,
      };
      final brandMap = {
        for (var doc in brandSnapshot.docs) doc['name'] as String: doc.id,
      };

      final products = [
        {
          'id': 'prod_1',
          'title': 'Blue T-Shirt',
          'description':
              'Comfortable cotton blue t-shirt perfect for casual wear',
          'brand': 'Zara',
          'brandId': brandMap['Zara'],
          'categoryId': categoryMap['Clothes'],
          'categoryName': 'Clothes',
          'images': [
            'assets/images/products/clothes/clothes_1.png',
            'assets/images/products/clothes/clothes_3.png',
            'assets/images/products/clothes/clothes_4.png',
            'assets/images/products/clothes/clothes_5.png',
          ],
          'variations': blueTShirtVariations,
          'tags': ['t-shirt', 'cotton', 'casual', 'blue'],
          'rating': 4.5,
          'reviewCount': 128,
          'isFeatured': false,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
        {
          'id': 'prod_2',
          'title': 'Bluetooth Headset',
          'description': 'Wireless bluetooth headset with noise cancellation',
          'brand': 'Apple',
          'brandId': brandMap['Apple'],
          'categoryId': categoryMap['Electronics'],
          'categoryName': 'Electronics',
          'images': ['assets/images/products/electronics/electronics_1.png'],
          'variations': [
            {
              'id': 'var_2_1',
              'size': 'One Size',
              'color': 'White',
              'price': 95.0,
              'stock': 60,
            },
            {
              'id': 'var_2_2',
              'size': 'One Size',
              'color': 'Black',
              'price': 95.0,
              'stock': 80,
            },
          ],
          'tags': ['bluetooth', 'headset', 'wireless', 'apple'],
          'rating': 4.6,
          'reviewCount': 178,
          'isFeatured': true,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
        {
          'id': 'prod_3',
          'title': 'Sneakers',
          'description':
              'Comfortable running sneakers with excellent cushioning',
          'brand': 'Nike',
          'brandId': brandMap['Nike'],
          'categoryId': categoryMap['Shoes'],
          'categoryName': 'Shoes',
          'images': ['assets/images/products/shoes/shoes_1.png'],
          'variations': [
            {
              'id': 'var_3_1',
              'size': '8',
              'color': 'Black',
              'price': 80.0,
              'stock': 40,
            },
            {
              'id': 'var_3_2',
              'size': '9',
              'color': 'Black',
              'price': 80.0,
              'stock': 55,
            },
            {
              'id': 'var_3_3',
              'size': '10',
              'color': 'Black',
              'price': 80.0,
              'stock': 45,
            },
            {
              'id': 'var_3_4',
              'size': '11',
              'color': 'Black',
              'price': 80.0,
              'stock': 30,
            },
          ],
          'tags': ['sneakers', 'running', 'comfortable', 'black'],
          'rating': 4.8,
          'reviewCount': 256,
          'isFeatured': true,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
        {
          'id': 'prod_4',
          'title': 'Skin Care Set',
          'description': 'Complete skincare set for daily routine',
          'brand': 'Sephora',
          'brandId': brandMap['Sephora'],
          'categoryId': categoryMap['Beauty'],
          'categoryName': 'Beauty',
          'images': ['assets/images/products/Beauty/beauty_1.png'],
          'variations': [
            {
              'id': 'var_4_1',
              'size': 'Full Set',
              'color': 'Mixed',
              'price': 42.0,
              'stock': 35,
            },
          ],
          'tags': ['skincare', 'beauty', 'set', 'daily'],
          'rating': 4.4,
          'reviewCount': 93,
          'isFeatured': false,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
        {
          'id': 'prod_5',
          'title': 'Training Shorts',
          'description': 'Athletic training shorts for workout sessions',
          'brand': 'Adidas',
          'brandId': brandMap['Adidas'],
          'categoryId': categoryMap['Sports'],
          'categoryName': 'Sports',
          'images': ['assets/images/products/sports/sports_1.png'],
          'variations': [
            {
              'id': 'var_5_1',
              'size': 'S',
              'color': 'Black',
              'price': 35.0,
              'stock': 45,
            },
            {
              'id': 'var_5_2',
              'size': 'M',
              'color': 'Black',
              'price': 35.0,
              'stock': 60,
            },
            {
              'id': 'var_5_3',
              'size': 'L',
              'color': 'Black',
              'price': 35.0,
              'stock': 50,
            },
            {
              'id': 'var_5_4',
              'size': 'XL',
              'color': 'Black',
              'price': 35.0,
              'stock': 35,
            },
          ],
          'tags': ['shorts', 'training', 'athletic', 'black'],
          'rating': 4.3,
          'reviewCount': 67,
          'isFeatured': false,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
        {
          'id': 'prod_6',
          'title': 'Red Dress',
          'description': 'Elegant red dress perfect for special occasions',
          'brand': 'H&M',
          'brandId': brandMap['H&M'],
          'categoryId': categoryMap['Clothes'],
          'categoryName': 'Clothes',
          'images': ['assets/images/products/clothes/clothes_2.png'],
          'variations': [
            {
              'id': 'var_6_1',
              'size': 'S',
              'color': 'Red',
              'price': 50,
              'stock': 30,
            },
            {
              'id': 'var_6_2',
              'size': 'M',
              'color': 'Red',
              'price': 50,
              'stock': 45,
            },
            {
              'id': 'var_6_3',
              'size': 'L',
              'color': 'Red',
              'price': 50,
              'stock': 35,
            },
          ],
          'tags': ['dress', 'red', 'elegant', 'formal'],
          'rating': 4.7,
          'reviewCount': 89,
          'isFeatured': true,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
        {
          'id': 'prod_7',
          'title': 'Leather Belt',
          'description': 'Genuine leather belt with classic buckle design',
          'brand': 'Zara',
          'brandId': brandMap['Zara'],
          'categoryId': categoryMap['Clothes'],
          'categoryName': 'Clothes',
          'images': ['assets/images/products/accessories/accessories_1.png'],
          'variations': [
            {
              'id': 'var_7_1',
              'size': 'One Size',
              'color': 'Black',
              'price': 30,
              'stock': 60,
            },
            {
              'id': 'var_7_2',
              'size': 'One Size',
              'color': 'Brown',
              'price': 30,
              'stock': 55,
            },
          ],
          'tags': ['belt', 'leather', 'accessory', 'classic'],
          'rating': 4.5,
          'reviewCount': 112,
          'isFeatured': false,
          'isActive': true,
          'createdAt': Timestamp.now(),
        },
      ];

      // Track brand product counts
      final brandCountMap = <String, int>{};
      int successCount = 0;
      int failureCount = 0;

      for (final product in products) {
        try {
          await _firestore
              .collection('products')
              .doc(product['id'] as String)
              .set(product);
          debugPrint('  - Added product: ${product['title']}');
          successCount++;

          // Update brand product count
          final brandName = product['brand'] as String?;
          if (brandName != null) {
            brandCountMap[brandName] = (brandCountMap[brandName] ?? 0) + 1;
          }
        } catch (e) {
          debugPrint('  - Failed to add product ${product['title']}: $e');
          failureCount++;
        }
      }

      // Update brand product counts
      await _updateBrandProductCounts(brandCountMap);

      debugPrint(
          'Products seeding completed: $successCount success, $failureCount failures');
    } catch (e) {
      debugPrint('Error in seedProducts: $e');
      rethrow;
    }
  }

  /// Update brand product counts after adding products
  Future<void> _updateBrandProductCounts(Map<String, int> brandCountMap) async {
    debugPrint('Updating brand product counts...');

    try {
      final brandSnapshot = await _firestore.collection('brands').get();

      int successCount = 0;
      int failureCount = 0;

      for (final brandDoc in brandSnapshot.docs) {
        final brandName = brandDoc['name'] as String?;
        final productCount = brandCountMap[brandName] ?? 0;

        try {
          await brandDoc.reference.update({'productCount': productCount});
          debugPrint('  - Updated $brandName product count: $productCount');
          successCount++;
        } catch (e) {
          debugPrint('  - Failed to update $brandName product count: $e');
          failureCount++;
        }
      }

      debugPrint(
          'Brand product count updates completed: $successCount success, $failureCount failures');
    } catch (e) {
      debugPrint('Failed to update brand product counts: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
    }
  }

  /// Clear all data (useful for testing)
  Future<void> clearAllData() async {
    debugPrint('=== Clearing All Data ===');

    try {
      await _clearCollection('products');
      await _clearCollection('brands');
      await _clearCollection('categories');
      await _clearCollection('app_config');

      debugPrint('=== Data Clearing Completed ===');
    } catch (e) {
      debugPrint('=== Data Clearing Failed ===');
      debugPrint('Error: $e');
      rethrow;
    }
  }

  /// Clear a single collection
  Future<void> _clearCollection(String collectionName) async {
    debugPrint('Clearing $collectionName...');

    final snapshot = await _firestore.collection(collectionName).get();

    for (final doc in snapshot.docs) {
      try {
        await doc.reference.delete();
        debugPrint('  - Deleted ${doc.id}');
      } catch (e) {
        debugPrint('  - Failed to delete ${doc.id}: $e');
      }
    }

    debugPrint('$collectionName cleared.');
  }
}
