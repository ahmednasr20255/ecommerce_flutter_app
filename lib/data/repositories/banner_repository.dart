import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/banner_model.dart';

class BannerRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String _collection = 'banners';

  /// Get all banners
  Future<List<BannerModel>> getAllBanners() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BannerModel.fromFirestore(data, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error fetching banners: $e');
    }
  }

  /// Get active banners only (optional مفيد للـ UI)
  Future<List<BannerModel>> getActiveBanners() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return BannerModel.fromFirestore(data, doc.id);
      }).toList();
    } catch (e) {
      throw Exception('Error fetching active banners: $e');
    }
  }
}
