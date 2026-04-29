import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dummy_data_seeder.dart';

/// Example usage of the Dummy Data Seeder
/// 
/// IMPORTANT: This file is for demonstration purposes only.
/// Do NOT include this in production builds.
class SeederUsageExample {
  /// Run the seeder manually (development only)
  static Future<void> runSeederManually() async {
    // Firebase should already be initialized by main.dart
    // Check if Firebase is initialized before proceeding
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please ensure main.dart initializes Firebase first.');
    }
    
    final seeder = DummyDataSeeder();
    
    // Check if data already exists
    final isAlreadySeeded = await seeder.checkIfAlreadySeeded();
    if (isAlreadySeeded) {
      debugPrint('Data already exists in Firestore. Skipping seeding.');
      return;
    }
    
    // Seed all data
    await seeder.seedAllData();
  }

  /// Clear all data (for testing)
  static Future<void> clearAllData() async {
    // Firebase should already be initialized by main.dart
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please ensure main.dart initializes Firebase first.');
    }
    
    final seeder = DummyDataSeeder();
    await seeder.clearAllData();
  }

  /// Re-seed data (clear and re-add)
  static Future<void> reseedData() async {
    // Firebase should already be initialized by main.dart
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please ensure main.dart initializes Firebase first.');
    }
    
    final seeder = DummyDataSeeder();
    await seeder.clearAllData();
    await seeder.seedAllData();
  }
}

/// Debug button widget for running the seeder
class SeederDebugButton extends StatelessWidget {
  const SeederDebugButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Seeder Debug'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                try {
                  await SeederUsageExample.runSeederManually();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data seeded successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error seeding data: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Seed Data'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  await SeederUsageExample.clearAllData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('All data cleared!'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                      content: Text('Error clearing data: $e'),
                      backgroundColor: Colors.red,
                    ),
                    );
                  }
                }
              },
              child: const Text('Clear All Data'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                try {
                  await SeederUsageExample.reseedData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data re-seeded successfully!'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error re-seeding data: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Re-seed Data'),
            ),
          ],
        ),
      ),
    );
  }
}
