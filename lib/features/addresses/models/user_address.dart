/// Shipping / billing address for checkout and profile.
class UserAddress {
  const UserAddress({
    required this.id,
    required this.name,
    required this.phone,
    required this.street,
    required this.postalCode,
    required this.city,
    required this.state,
    required this.country,
  });

  final String id;
  final String name;
  final String phone;
  final String street;
  final String postalCode;
  final String city;
  final String state;
  final String country;

  String get fullAddress {
    final parts = <String>[
      street,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (postalCode.isNotEmpty) postalCode,
      if (country.isNotEmpty) country,
    ];
    return parts.where((p) => p.trim().isNotEmpty).join(', ');
  }
}
