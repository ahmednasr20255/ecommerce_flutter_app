import 'package:flutter/material.dart';

class CheckoutPaymentOption {
  const CheckoutPaymentOption({
    required this.id,
    required this.label,
    required this.icon,
    this.subtitle,
  });

  final String id;
  final String label;
  final IconData icon;
  final String? subtitle;

  static const List<CheckoutPaymentOption> defaults = [
    CheckoutPaymentOption(
      id: 'paypal',
      label: 'PayPal',
      subtitle: 'Pay with your PayPal balance or linked card',
      icon: Icons.payments_rounded,
    ),
    CheckoutPaymentOption(
      id: 'card',
      label: 'Credit or debit card',
      subtitle: 'Visa, Mastercard, Meeza',
      icon: Icons.credit_card_rounded,
    ),
    CheckoutPaymentOption(
      id: 'cod',
      label: 'Cash on delivery',
      subtitle: 'Pay when your order arrives',
      icon: Icons.local_atm_rounded,
    ),
  ];
}
