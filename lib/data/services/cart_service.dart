import 'dart:async';
import 'package:get/get.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../repositories/product_repository.dart';
import 'local_storage_service.dart';

/// Cart service for managing shopping cart with product variations
class CartService extends GetxService {
  final LocalStorageService _storage = LocalStorageService.instance;
  final ProductRepository _productRepo = ProductRepository();
  
  final RxList<CartItemModel> _cartItems = <CartItemModel>[].obs;
  final RxBool _isLoading = false.obs;
  final RxString _error = ''.obs;

  /// Getters
  List<CartItemModel> get cartItems => _cartItems;
  bool get isLoading => _isLoading.value;
  String get error => _error.value;
  bool get hasError => _error.value.isNotEmpty;
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);
  int get uniqueItemCount => _cartItems.length;
  bool get isEmpty => _cartItems.isEmpty;
  bool get isNotEmpty => _cartItems.isNotEmpty;

  /// Calculate subtotal
  double get subtotal => _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);

  /// Calculate tax (assuming 10% tax rate)
  double get tax => subtotal * 0.1;

  /// Calculate shipping (free shipping for orders over $100)
  double get shipping {
    if (subtotal >= 100.0) return 0.0;
    return 10.0; // Fixed shipping cost
  }

  /// Calculate total
  double get total => subtotal + tax + shipping;

  /// Initialize cart service
  @override
  Future<void> onInit() async {
    super.onInit();
    await loadCart();
  }

  /// Load cart from local storage
  Future<void> loadCart() async {
    try {
      _isLoading.value = true;
      _error.value = '';

      final cartData = _storage.getCart();
      _cartItems.assignAll(cartData.map((item) => CartItemModel.fromMap(item)));
      
      // Validate stock for each item
      await _validateCartStock();
      
    } catch (e) {
      _error.value = 'Failed to load cart: $e';
    } finally {
      _isLoading.value = false;
    }
  }

  /// Add product to cart
  Future<bool> addToCart({
    required ProductModel product,
    required String size,
    required String color,
    int quantity = 1,
  }) async {
    try {
      _isLoading.value = true;
      _error.value = '';

      // Find the specific variation
      final variation = product.variations.firstWhereOrNull(
        (v) => v.size == size && v.color == color,
      );
      
      if (variation == null) {
        _error.value = 'Product variation not found';
        return false;
      }

      if (variation.stock < quantity) {
        _error.value = 'Only ${variation.stock} items available in stock';
        return false;
      }

      // Generate unique cart item ID
      final cartItemId = CartItemModel.generateId(product.id, size, color);
      
      // Check if item already exists in cart
      final existingItemIndex = _cartItems.indexWhere((item) => item.id == cartItemId);
      
      if (existingItemIndex != -1) {
        // Update existing item
        final existingItem = _cartItems[existingItemIndex];
        final newQuantity = existingItem.quantity + quantity;
        
        if (variation.stock < newQuantity) {
          _error.value = 'Only ${variation.stock} items available in stock';
          return false;
        }
        
        final updatedItem = existingItem.withUpdatedQuantity(newQuantity);
        _cartItems[existingItemIndex] = updatedItem;
      } else {
        // Add new item
        final cartItem = CartItemModel(
          id: cartItemId,
          productId: product.id,
          title: product.title,
          brand: product.brand,
          image: product.images.isNotEmpty ? product.images.first : '',
          size: size,
          color: color,
          unitPrice: variation.price,
          quantity: quantity,
          totalPrice: variation.price * quantity,
          stock: variation.stock,
          addedAt: DateTime.now(),
        );
        _cartItems.add(cartItem);
      }

      // Save to local storage
      await _saveCart();
      
      // Add to recently viewed
      await _storage.addToRecentlyViewed(product.id);
      
      return true;
      
    } catch (e) {
      _error.value = 'Failed to add to cart: $e';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Update cart item quantity
  Future<bool> updateQuantity(String cartItemId, int newQuantity) async {
    try {
      _isLoading.value = true;
      _error.value = '';

      if (newQuantity <= 0) {
        return await removeFromCart(cartItemId);
      }

      final itemIndex = _cartItems.indexWhere((item) => item.id == cartItemId);
      if (itemIndex == -1) {
        _error.value = 'Cart item not found';
        return false;
      }

      final item = _cartItems[itemIndex];
      
      // Check stock availability
      if (item.stock < newQuantity) {
        _error.value = 'Only ${item.stock} items available in stock';
        return false;
      }

      final updatedItem = item.withUpdatedQuantity(newQuantity);
      _cartItems[itemIndex] = updatedItem;
      
      await _saveCart();
      return true;
      
    } catch (e) {
      _error.value = 'Failed to update quantity: $e';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Remove item from cart
  Future<bool> removeFromCart(String cartItemId) async {
    try {
      _isLoading.value = true;
      _error.value = '';

      _cartItems.removeWhere((item) => item.id == cartItemId);
      await _saveCart();
      
      return true;
      
    } catch (e) {
      _error.value = 'Failed to remove from cart: $e';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Clear entire cart
  Future<bool> clearCart() async {
    try {
      _isLoading.value = true;
      _error.value = '';

      _cartItems.clear();
      await _storage.clearCart();
      
      return true;
      
    } catch (e) {
      _error.value = 'Failed to clear cart: $e';
      return false;
    } finally {
      _isLoading.value = false;
    }
  }

  /// Get cart item by ID
  CartItemModel? getCartItem(String cartItemId) {
    try {
      return _cartItems.firstWhereOrNull((item) => item.id == cartItemId);
    } catch (e) {
      return null;
    }
  }

  /// Check if product variation is in cart
  bool isProductInCart(String productId, String size, String color) {
    final cartItemId = CartItemModel.generateId(productId, size, color);
    return _cartItems.any((item) => item.id == cartItemId);
  }

  /// Get quantity of product variation in cart
  int getProductQuantity(String productId, String size, String color) {
    final cartItemId = CartItemModel.generateId(productId, size, color);
    final item = _cartItems.firstWhereOrNull((item) => item.id == cartItemId);
    return item?.quantity ?? 0;
  }

  /// Validate cart stock against current product data
  Future<void> _validateCartStock() async {
    for (int i = 0; i < _cartItems.length; i++) {
      final item = _cartItems[i];
      
      try {
        final product = await _productRepo.getProductById(item.productId);
        if (product != null) {
          final variation = product.variations.firstWhereOrNull(
            (v) => v.size == item.size && v.color == item.color,
          );
          
          if (variation != null) {
            // Update stock information
            final updatedItem = item.copyWith(stock: variation.stock);
            _cartItems[i] = updatedItem;
            
            // Adjust quantity if it exceeds stock
            if (item.quantity > variation.stock) {
              final adjustedItem = updatedItem.withUpdatedQuantity(variation.stock);
              _cartItems[i] = adjustedItem;
            }
          }
        }
      } catch (e) {
        // Product might not exist anymore, remove from cart
        _cartItems.removeAt(i);
        i--; // Adjust index after removal
      }
    }
    
    await _saveCart();
  }

  /// Save cart to local storage
  Future<void> _saveCart() async {
    final cartData = _cartItems.map((item) => item.toMap()).toList();
    await _storage.saveCart(cartData);
  }

  /// Clear error
  void clearError() {
    _error.value = '';
  }

  /// Refresh cart data (validate stock, update prices)
  Future<void> refreshCart() async {
    await _validateCartStock();
  }

  /// Get cart summary for checkout
  Map<String, dynamic> getCartSummary() {
    return {
      'itemCount': itemCount,
      'uniqueItemCount': uniqueItemCount,
      'subtotal': subtotal,
      'tax': tax,
      'shipping': shipping,
      'total': total,
      'items': _cartItems.map((item) => item.toMap()).toList(),
    };
  }

  /// Apply discount code (basic implementation)
  double applyDiscount(String discountCode) {
    // Basic discount logic - can be expanded later
    switch (discountCode.toLowerCase()) {
      case 'welcome10':
        return subtotal * 0.1; // 10% discount
      case 'save20':
        return subtotal * 0.2; // 20% discount
      case 'first25':
        return subtotal * 0.25; // 25% discount
      default:
        return 0.0; // No discount
    }
  }

  /// Get estimated delivery date
  DateTime getEstimatedDeliveryDate() {
    return DateTime.now().add(const Duration(days: 3));
  }

  /// Check if cart is ready for checkout
  bool get isReadyForCheckout {
    return _cartItems.isNotEmpty && 
           _cartItems.every((item) => item.isQuantityValid && item.isInStock);
  }

  /// Get out of stock items
  List<CartItemModel> get outOfStockItems {
    return _cartItems.where((item) => !item.isInStock).toList();
  }

  /// Get items with invalid quantities
  List<CartItemModel> get invalidQuantityItems {
    return _cartItems.where((item) => !item.isQuantityValid).toList();
  }

  /// Remove out of stock items
  Future<void> removeOutOfStockItems() async {
    final outOfStockItems = this.outOfStockItems;
    for (final item in outOfStockItems) {
      await removeFromCart(item.id);
    }
  }

  /// Update invalid quantities to available stock
  Future<void> updateInvalidQuantities() async {
    for (final item in invalidQuantityItems) {
      if (item.stock > 0) {
        await updateQuantity(item.id, item.stock);
      } else {
        await removeFromCart(item.id);
      }
    }
  }
}
