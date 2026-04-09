import 'package:flutter/material.dart';

import '../models/checkout_payment_option.dart';

/// Selectable payment methods as [ListTile]s inside rounded tiles (Material 3).
class CheckoutPaymentMethodSection extends StatelessWidget {
  const CheckoutPaymentMethodSection({
    super.key,
    required this.options,
    required this.selectedId,
    required this.onSelected,
  });

  final List<CheckoutPaymentOption> options;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _PaymentOptionTile(
            option: options[i],
            selectedId: selectedId,
            onSelected: onSelected,
            colorScheme: colorScheme,
          ),
        ],
      ],
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.option,
    required this.selectedId,
    required this.onSelected,
    required this.colorScheme,
  });

  final CheckoutPaymentOption option;
  final String selectedId;
  final ValueChanged<String> onSelected;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = option.id == selectedId;

    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.45)
          : colorScheme.surface.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: () => onSelected(option.id),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant.withValues(alpha: 0.55),
              width: selected ? 2 : 1,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            leading: Icon(
              option.icon,
              color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
              size: 26,
            ),
            title: Text(
              option.label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: option.subtitle != null
                ? Text(
                    option.subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      height: 1.3,
                    ),
                  )
                : null,
            trailing: Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: selected
                  ? colorScheme.primary
                  : colorScheme.outlineVariant,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
