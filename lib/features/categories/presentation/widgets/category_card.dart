import 'package:flutter/material.dart';

import 'package:dealhunter/features/categories/domain/category.dart' as domain;

class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.category,
    this.dealCount,
    this.onTap,
  });

  final int? dealCount;
  final domain.Category category;
  final VoidCallback? onTap;

  static const _icons = <String, IconData>{
    'devices': Icons.devices,
    'home': Icons.home,
    'checkroom': Icons.checkroom,
    'restaurant': Icons.restaurant,
    'sports_soccer': Icons.sports_soccer,
    'sports_esports': Icons.sports_esports,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(_icons[category.icon] ?? Icons.category_outlined),
        title: Text(category.name),
        subtitle: dealCount == null
            ? null
            : Text(
                dealCount == 1
                    ? '1 oferta activa'
                    : '$dealCount ofertas activas',
              ),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
