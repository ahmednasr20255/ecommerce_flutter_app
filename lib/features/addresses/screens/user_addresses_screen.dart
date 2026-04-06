import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/user_address.dart';
import '../widgets/single_address.dart';
import 'add_new_address_screen.dart';

class UserAddressesScreen extends StatefulWidget {
  const UserAddressesScreen({super.key});

  @override
  State<UserAddressesScreen> createState() => _UserAddressesScreenState();
}

class _UserAddressesScreenState extends State<UserAddressesScreen> {
  late List<UserAddress> _addresses;
  late String _selectedId;

  static List<UserAddress> _initialDemo() => [
        const UserAddress(
          id: '1',
          name: 'Ahmed Nasr',
          phone: '01123852152',
          street: 'cairo msakn el zobat madent nasr',
          postalCode: '',
          city: '',
          state: '',
          country: '',
        ),
        const UserAddress(
          id: '2',
          name: 'Ahmed Nasr',
          phone: '01123852152',
          street: 'alex gamal abd el nasr el montaza',
          postalCode: '',
          city: '',
          state: '',
          country: '',
        ),
      ];

  @override
  void initState() {
    super.initState();
    _addresses = List<UserAddress>.from(_initialDemo());
    _selectedId = _addresses.first.id;
  }

  Future<void> _openAddAddress() async {
    final result = await Get.to<UserAddress>(() => const AddNewAddressScreen());
    if (!mounted || result == null) return;
    setState(() {
      _addresses = [..._addresses, result];
      _selectedId = result.id;
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Address saved'),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _AddressesAppBar(onBack: () => Get.back()),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 12 + bottomInset),
              itemCount: _addresses.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final a = _addresses[index];
                return SingleAddress(
                  address: a,
                  selected: a.id == _selectedId,
                  onTap: () => setState(() => _selectedId = a.id),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + bottomInset),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonal(
                onPressed: _openAddAddress,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: colorScheme.primaryContainer.withValues(alpha: 0.55),
                  foregroundColor: colorScheme.onPrimaryContainer,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_location_alt_rounded, color: colorScheme.primary, size: 22),
                    const SizedBox(width: 10),
                    Text(
                      'Add New Address',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressesAppBar extends StatelessWidget {
  const _AddressesAppBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final top = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(8, top + 4, 20, 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primaryContainer.withValues(alpha: 0.55),
            colorScheme.surface,
          ],
        ),
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.4),
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            color: colorScheme.onSurface,
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6, right: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'My addresses',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Choose a default delivery address',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(
              Icons.location_on_rounded,
              size: 36,
              color: colorScheme.primary.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
