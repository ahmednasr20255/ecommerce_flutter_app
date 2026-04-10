import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../common/widgets/inputs/t_promo_code_row.dart';
import '../../../common/widgets/summary/t_billing_summary.dart';
import '../../addresses/models/user_address.dart';
import '../../addresses/screens/user_addresses_screen.dart';
import '../../cart/controllers/cart_controller.dart';
import '../../cart/models/cart_line_item.dart';
import '../../orders/controllers/orders_controller.dart';
import '../models/checkout_payment_option.dart';
import '../widgets/checkout_payment_method_section.dart';
import '../widgets/checkout_section_card.dart';
import '../widgets/checkout_shipping_address_card.dart';
import '../widgets/order_review_section.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  static const double _shippingEstimate = 5.99;

  /// Default shipping address (aligns with profile demo data).
  static const UserAddress defaultShippingAddress = UserAddress(
    id: 'checkout-default',
    name: 'Ahmed Nasr',
    phone: '01123852152',
    street: 'cairo msakn el zobat madent nasr',
    postalCode: '',
    city: '',
    state: '',
    country: '',
  );

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentId = 'paypal';
  late final TextEditingController _promoController;

  @override
  void initState() {
    super.initState();
    _promoController = TextEditingController();
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _applyPromoCode() {
    final code = _promoController.text.trim();
    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enter a promo code'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Promo "$code" applied (demo)'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final cart = Get.find<CartController>();
    final orders = Get.find<OrdersController>();

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Checkout',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        final lines = cart.items.toList();
        if (lines.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 56,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.55),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nothing to checkout',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Add items to your cart first.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }

        final subtotal = _subtotalFor(lines);
        const tax = 0.0;
        final total = subtotal + CheckoutScreen._shippingEstimate + tax;

        return Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        CheckoutSectionCard(
                          title: 'Order review',
                          subtitle: '${lines.length} product${lines.length == 1 ? '' : 's'}',
                          child: OrderReviewSection(items: lines),
                        ),
                        const SizedBox(height: 20),
                        CheckoutSectionCard(
                          title: 'Promo Code',
                          child: TPromoCodeRow(
                            controller: _promoController,
                            onApply: _applyPromoCode,
                          ),
                        ),
                        const SizedBox(height: 20),
                        CheckoutSectionCard(
                          title: 'Shipping address',
                          subtitle: 'Deliver to',
                          child: CheckoutShippingAddressCard(
                            address: CheckoutScreen.defaultShippingAddress,
                            onChange: () => Get.to(() => const UserAddressesScreen()),
                          ),
                        ),
                        const SizedBox(height: 20),
                        CheckoutSectionCard(
                          title: 'Payment method',
                          subtitle: 'Choose how you want to pay',
                          child: CheckoutPaymentMethodSection(
                            options: CheckoutPaymentOption.defaults,
                            selectedId: _selectedPaymentId,
                            onSelected: (id) => setState(() => _selectedPaymentId = id),
                          ),
                        ),
                        const SizedBox(height: 20),
                        CheckoutSectionCard(
                          title: 'Order summary',
                          child: TBillingSummary(
                            subtotal: subtotal,
                            shippingFee: CheckoutScreen._shippingEstimate,
                            tax: tax,
                            total: total,
                          ),
                        ),
                        SizedBox(height: 24 + bottomInset),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Material(
              elevation: 8,
              shadowColor: colorScheme.shadow.withValues(alpha: 0.14),
              color: colorScheme.surfaceContainerLow,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final lines = cart.items.toList();
                        final paymentLabel = CheckoutPaymentOption.defaults
                            .firstWhere(
                              (o) => o.id == _selectedPaymentId,
                              orElse: () => CheckoutPaymentOption.defaults.first,
                            )
                            .label;
                        orders.addOrderFromCartLines(
                          lines,
                          shippingAddress: CheckoutScreen.defaultShippingAddress,
                          paymentMethodLabel: paymentLabel,
                          shippingFee: CheckoutScreen._shippingEstimate,
                          tax: 0,
                        );
                        cart.items.clear();
                        Get.offNamed('/checkout-success');
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: Text(
                        'Place order',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }

  static double _subtotalFor(List<CartLineItem> lines) =>
      lines.fold<double>(0, (s, e) => s + e.lineTotal);
}
