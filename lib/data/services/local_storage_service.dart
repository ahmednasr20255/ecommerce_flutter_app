import 'package:flutter/foundation.dart';
import 'package:get_storage/get_storage.dart';

/// Local storage service using GetStorage
class LocalStorageService {
  static LocalStorageService? _instance;
  static LocalStorageService get instance => _instance ??= LocalStorageService._();
  
  LocalStorageService._();

  late final GetStorage _storage;

  /// Initialize storage
  Future<void> init() async {
    await GetStorage.init();
    _storage = GetStorage();
  }

  /// Generic methods
  Future<void> write(String key, dynamic value) async {
    await _storage.write(key, value);
  }

  T? read<T>(String key) {
    return _storage.read<T>(key);
  }

  Future<void> remove(String key) async {
    await _storage.remove(key);
  }

  Future<void> clear() async {
    await _storage.erase();
  }

  bool hasKey(String key) {
    return _storage.hasData(key);
  }

  /// Cart operations
  Future<void> saveCart(List<Map<String, dynamic>> cartItems) async {
    await write('cart', cartItems);
  }

  List<Map<String, dynamic>> getCart() {
    return read<List<Map<String, dynamic>>>('cart')?.cast<Map<String, dynamic>>() ?? [];
  }

  Future<void> addToCart(Map<String, dynamic> cartItem) async {
    final cart = getCart();
    cart.add(cartItem);
    await saveCart(cart);
  }

  Future<void> removeFromCart(String cartItemId) async {
    final cart = getCart();
    cart.removeWhere((item) => item['id'] == cartItemId);
    await saveCart(cart);
  }

  Future<void> updateCartItem(String cartItemId, Map<String, dynamic> updatedItem) async {
    final cart = getCart();
    final index = cart.indexWhere((item) => item['id'] == cartItemId);
    if (index != -1) {
      cart[index] = {...cart[index], ...updatedItem};
      await saveCart(cart);
    }
  }

  Future<void> clearCart() async {
    await remove('cart');
  }

  /// Wishlist operations
  Future<void> saveWishlist(List<String> productIds) async {
    await write('wishlist', productIds);
  }

  List<String> getWishlist() {
    return read<List<String>>('wishlist')?.cast<String>() ?? [];
  }

  Future<void> addToWishlist(String productId) async {
    final wishlist = getWishlist();
    if (!wishlist.contains(productId)) {
      wishlist.add(productId);
      await saveWishlist(wishlist);
    }
  }

  Future<void> removeFromWishlist(String productId) async {
    final wishlist = getWishlist();
    wishlist.remove(productId);
    await saveWishlist(wishlist);
  }

  Future<void> toggleWishlist(String productId) async {
    final wishlist = getWishlist();
    if (wishlist.contains(productId)) {
      wishlist.remove(productId);
    } else {
      wishlist.add(productId);
    }
    await saveWishlist(wishlist);
  }

  bool isProductInWishlist(String productId) {
    return getWishlist().contains(productId);
  }

  Future<void> clearWishlist() async {
    await remove('wishlist');
  }

  /// User preferences
  Future<void> saveUserPreferences(Map<String, dynamic> preferences) async {
    await write('user_preferences', preferences);
  }

  Map<String, dynamic> getUserPreferences() {
    return read<Map<String, dynamic>>('user_preferences') ?? {};
  }

  Future<void> updateUserPreference(String key, dynamic value) async {
    final preferences = getUserPreferences();
    preferences[key] = value;
    await saveUserPreferences(preferences);
  }

  /// App settings
  Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    await write('app_settings', settings);
  }

  Map<String, dynamic> getAppSettings() {
    return read<Map<String, dynamic>>('app_settings') ?? {};
  }

  /// Theme settings
  Future<void> saveThemeMode(String themeMode) async {
    await write('theme_mode', themeMode);
  }

  String getThemeMode() {
    return read<String>('theme_mode') ?? 'system';
  }

  /// Language settings
  Future<void> saveLanguage(String languageCode) async {
    await write('language', languageCode);
  }

  String getLanguage() {
    return read<String>('language') ?? 'en';
  }

  /// Authentication tokens
  Future<void> saveAuthToken(String token) async {
    await write('auth_token', token);
  }

  String? getAuthToken() {
    return read<String>('auth_token');
  }

  Future<void> removeAuthToken() async {
    await remove('auth_token');
  }

  /// User session
  Future<void> saveUserSession(Map<String, dynamic> session) async {
    await write('user_session', session);
  }

  Map<String, dynamic> getUserSession() {
    return read<Map<String, dynamic>>('user_session') ?? {};
  }

  Future<void> clearUserSession() async {
    await remove('user_session');
    await remove('auth_token');
  }

  /// Search history
  Future<void> saveSearchHistory(List<String> searches) async {
    await write('search_history', searches);
  }

  List<String> getSearchHistory() {
    return read<List<String>>('search_history')?.cast<String>() ?? [];
  }

  Future<void> addToSearchHistory(String search) async {
    final history = getSearchHistory();
    history.remove(search); // Remove if exists
    history.insert(0, search); // Add to beginning
    if (history.length > 10) {
      history.removeLast(); // Keep only last 10
    }
    await saveSearchHistory(history);
  }

  Future<void> clearSearchHistory() async {
    await remove('search_history');
  }

  /// Recently viewed products
  Future<void> saveRecentlyViewed(List<String> productIds) async {
    await write('recently_viewed', productIds);
  }

  List<String> getRecentlyViewed() {
    return read<List<String>>('recently_viewed')?.cast<String>() ?? [];
  }

  Future<void> addToRecentlyViewed(String productId) async {
    final recentlyViewed = getRecentlyViewed();
    recentlyViewed.remove(productId); // Remove if exists
    recentlyViewed.insert(0, productId); // Add to beginning
    if (recentlyViewed.length > 20) {
      recentlyViewed.removeLast(); // Keep only last 20
    }
    await saveRecentlyViewed(recentlyViewed);
  }

  Future<void> clearRecentlyViewed() async {
    await remove('recently_viewed');
  }

  /// Cache management
  Future<void> saveCacheData(String key, Map<String, dynamic> data, {Duration? expiry}) async {
    final cacheData = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'expiry': expiry?.inMilliseconds,
    };
    await write('cache_$key', cacheData);
  }

  Map<String, dynamic>? getCacheData(String key) {
    final cacheData = read<Map<String, dynamic>>('cache_$key');
    if (cacheData == null) return null;

    final timestamp = cacheData['timestamp'] as int?;
    final expiry = cacheData['expiry'] as int?;

    if (expiry != null && timestamp != null) {
      if (DateTime.now().millisecondsSinceEpoch > expiry) {
        // Cache expired, remove it
        remove('cache_$key');
        return null;
      }
    }

    return cacheData['data'] as Map<String, dynamic>?;
  }

  Future<void> clearCache() async {
    final keys = _storage.getKeys();
    for (final key in keys) {
      if (key.startsWith('cache_')) {
        await remove(key);
      }
    }
  }

  /// Favorites/Bookmarks
  Future<void> saveFavorites(List<String> itemIds) async {
    await write('favorites', itemIds);
  }

  List<String> getFavorites() {
    return read<List<String>>('favorites')?.cast<String>() ?? [];
  }

  Future<void> toggleFavorite(String itemId) async {
    final favorites = getFavorites();
    if (favorites.contains(itemId)) {
      favorites.remove(itemId);
    } else {
      favorites.add(itemId);
    }
    await saveFavorites(favorites);
  }

  bool isFavorite(String itemId) {
    return getFavorites().contains(itemId);
  }

  /// First launch check
  Future<void> setFirstLaunchCompleted() async {
    await write('first_launch', false);
  }

  bool isFirstLaunch() {
    return read<bool>('first_launch') ?? true;
  }

  /// App version tracking
  Future<void> saveAppVersion(String version) async {
    await write('app_version', version);
  }

  String? getAppVersion() {
    return read<String>('app_version');
  }

  /// Debug methods
  void printAllKeys() {
    final keys = _storage.getKeys();
    debugPrint('Storage keys: $keys');
    for (final key in keys) {
      debugPrint('$key: ${read(key)}');
    }
  }
}
