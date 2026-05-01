import 'package:flutter/material.dart';

/// Example usage of the Dummy Data Seeder
/// 
/// IMPORTANT: This file is for demonstration purposes only.
/// Do NOT include this in production builds.
/// 
/// NOTE: This class is DISABLED to prevent automatic seeder execution.
/// Use DummyDataSeeder directly if needed for testing.
class SeederUsageExample {
  /// Run the seeder manually (development only)
  /// DISABLED: Use DummyDataSeeder directly instead
  static Future<void> runSeederManually() async {
    debugPrint('SeederUsageExample.runSeederManually() is DISABLED');
    debugPrint('Use DummyDataSeeder directly if needed for testing');
    return;
    
    // Original implementation commented out:
    /*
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
    */
  }

  /// Clear all data (for testing)
  /// DISABLED: Use DummyDataSeeder directly instead
  static Future<void> clearAllData() async {
    debugPrint('SeederUsageExample.clearAllData() is DISABLED');
    debugPrint('Use DummyDataSeeder directly if needed for testing');
    return;
    
    // Original implementation commented out:
    /*
    // Firebase should already be initialized by main.dart
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please ensure main.dart initializes Firebase first.');
    }
    
    final seeder = DummyDataSeeder();
    await seeder.clearAllData();
    */
  }

  /// Re-seed data (clear and re-add)
  /// DISABLED: Use DummyDataSeeder directly instead
  static Future<void> reseedData() async {
    debugPrint('SeederUsageExample.reseedData() is DISABLED');
    debugPrint('Use DummyDataSeeder directly if needed for testing');
    return;
    
    // Original implementation commented out:
    /*
    // Firebase should already be initialized by main.dart
    if (Firebase.apps.isEmpty) {
      throw Exception('Firebase not initialized. Please ensure main.dart initializes Firebase first.');
    }
    
    final seeder = DummyDataSeeder();
    await seeder.clearAllData();
    await seeder.seedAllData();
    */
  }
}

/// Debug button widget for running the seeder
/// DISABLED: This widget is disabled to prevent accidental seeder execution
class SeederDebugButton extends StatelessWidget {
  const SeederDebugButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Seeder Debug - DISABLED'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.block,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Seeder Debug Button is DISABLED',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Use seeder classes directly if needed',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 32),
            Text(
              'To run seeders manually:\n'
              '- ProductSeeder.runSeederManually()\n'
              '- DummyDataSeeder() (if needed)',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.blueGrey,
                fontFamily: 'monospace',
              ),
            ),
          ],
        ),
      ),
    );
    
    // Original functionality commented out:
    /*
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
                        content: Text('Seeder completed successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Run Seeder'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  await SeederUsageExample.clearAllData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data cleared successfully'),
                        backgroundColor: Colors.orange,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: const Text('Clear All Data'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                try {
                  await SeederUsageExample.reseedData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Data re-seeded successfully'),
                        backgroundColor: Colors.blue,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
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
    */
  }
}
