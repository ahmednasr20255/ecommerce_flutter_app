import 'package:flutter/material.dart';
import 'one_time_product_seeder.dart';
import '../repositories/firestore_repository.dart';

/// Debug screen for one-time product seeding
/// 
/// This screen provides tools for:
/// - Viewing seeding status
/// - Force re-seeding (development only)
/// - Resetting seeding flag
/// - Viewing products count
class SeedingDebugScreen extends StatefulWidget {
  const SeedingDebugScreen({super.key});

  @override
  State<SeedingDebugScreen> createState() => _SeedingDebugScreenState();
}

class _SeedingDebugScreenState extends State<SeedingDebugScreen> {
  Map<String, dynamic>? _seedingStatus;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSeedingStatus();
  }

  Future<void> _loadSeedingStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final status = await OneTimeProductSeeder.getSeedingStatus();
      final firestoreRepo = FirestoreRepository();
      
      // Get counts for all collections
      final productsSnapshot = await firestoreRepo.queryDocuments(collectionName: 'products');
      final categoriesSnapshot = await firestoreRepo.queryDocuments(collectionName: 'categories');
      final brandsSnapshot = await firestoreRepo.queryDocuments(collectionName: 'brands');
      
      final completeStatus = {
        ...status,
        'productsCount': productsSnapshot.docs.length,
        'categoriesCount': categoriesSnapshot.docs.length,
        'brandsCount': brandsSnapshot.docs.length,
      };
      
      setState(() {
        _seedingStatus = completeStatus;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _seedingStatus = {'error': e.toString()};
        _isLoading = false;
      });
    }
  }

  Future<void> _forceReseed() async {
    final confirmed = await _showConfirmationDialog(
      title: 'Force Re-seed Complete Dataset',
      content: 'This will:\n1. Clear the seeding flag\n2. Upload fresh products, categories, and brands\n3. Update all collections\n\nAre you sure?',
    );

    if (!confirmed) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await OneTimeProductSeeder.forceReseed();
      await _loadSeedingStatus();
      _showSnackBar('Complete dataset re-seeded successfully', Colors.green);
    } catch (e) {
      _showSnackBar('Re-seeding failed: $e', Colors.red);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _resetFlag() async {
    final confirmed = await _showConfirmationDialog(
      title: 'Reset Seeding Flag',
      content: 'This will reset the seeding flag. Next app run will re-seed products.\n\nAre you sure?',
    );

    if (!confirmed) return;

    try {
      await OneTimeProductSeeder.resetSeedingFlag();
      await _loadSeedingStatus();
      _showSnackBar('Seeding flag reset', Colors.orange);
    } catch (e) {
      _showSnackBar('Failed to reset flag: $e', Colors.red);
    }
  }

  Future<bool> _showConfirmationDialog({
    required String title,
    required String content,
  }) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Seeding Debug'),
        actions: [
          IconButton(
            onPressed: _loadSeedingStatus,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_seedingStatus == null) {
      return const Center(child: Text('No status available'));
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusCard(),
          const SizedBox(height: 24),
          _buildActionsCard(),
          const SizedBox(height: 24),
          _buildInfoCard(),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final isSeeded = _seedingStatus!['isSeeded'] as bool? ?? false;
    final productsCount = _seedingStatus!['productsCount'] as int? ?? 0;
    final error = _seedingStatus!['error'] as String?;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seeding Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (error != null) ...[
              _buildStatusRow('Error', error, Colors.red),
            ] else ...[
              _buildStatusRow(
                'Seeded',
                isSeeded ? 'Yes' : 'No',
                isSeeded ? Colors.green : Colors.orange,
              ),
              _buildStatusRow('Products Count', productsCount.toString(), Colors.blue),
              _buildStatusRow('Categories Count', _seedingStatus!['categoriesCount'].toString(), Colors.purple),
              _buildStatusRow('Brands Count', _seedingStatus!['brandsCount'].toString(), Colors.orange),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Actions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _forceReseed,
                icon: const Icon(Icons.refresh),
                label: const Text('Force Re-seed Products'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _resetFlag,
                icon: const Icon(Icons.flag),
                label: const Text('Reset Seeding Flag'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              '• One-time seeding runs only on first app launch\n'
              '• Uses SharedPreferences flag "products_seeded"\n'
              '• Clears existing products before seeding\n'
              '• App reads products from Firestore only\n'
              '• Force re-seed is for development/testing only',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
