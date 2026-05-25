import 'package:flutter/material.dart';

import 't_detail_section_title.dart';

/// Color, size, or other attribute row built with [ChoiceChip]s.
class TVariationChoiceChipsSection extends StatelessWidget {
  const TVariationChoiceChipsSection({
    super.key,
    required this.label,
    required this.options,
    required this.selectedIndex,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (options.isEmpty) return const SizedBox.shrink();

    final isColorSection = label == 'Color';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TDetailSectionTitle(title: label),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: List.generate(options.length, (i) {
            final selected = i == selectedIndex;
            final chipLabel = isColorSection
                ? _capitalizeColorLabel(options[i])
                : options[i];
            return ChoiceChip(
              label: Text(chipLabel),
              selected: selected,
              onSelected: (value) {
                if (value) onSelected(i);
              },
              showCheckmark: false,
              selectedColor: colorScheme.primaryContainer,
              backgroundColor: colorScheme.surfaceContainerHighest,
              side: BorderSide(
                color: selected ? colorScheme.primary : colorScheme.outlineVariant,
                width: selected ? 1.6 : 1,
              ),
              labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurface,
                  ),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
            );
          }),
        ),
      ],
    );
  }
}

String _capitalizeColorLabel(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1).toLowerCase();
}
