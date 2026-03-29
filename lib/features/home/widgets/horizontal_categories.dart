import 'package:flutter/material.dart';

import '../../../common/widgets/images/t_vertical_image_text.dart';

class THorizontalCategories extends StatelessWidget {
  const THorizontalCategories({
    super.key,
    required this.items,
  });

  final List<CategoryItem> items;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final item = items[index];
          return TVerticalImageText(
            label: item.label,
            image: item.image,
            icon: item.icon,
            onTap: item.onTap,
          );
        },
      ),
    );
  }
}

class CategoryItem {
  const CategoryItem({
    required this.label,
    this.image,
    this.icon,
    this.onTap,
  });

  final String label;
  final String? image;
  final IconData? icon;
  final VoidCallback? onTap;
}

