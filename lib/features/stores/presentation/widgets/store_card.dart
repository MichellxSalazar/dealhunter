import 'package:flutter/material.dart';

import 'package:dealhunter/features/stores/domain/store.dart';

class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.store, this.dealCount, this.onTap});

  final Store store;
  final VoidCallback? onTap;
  final int? dealCount;

  static String _dealsText(int count) =>
      count == 1 ? '1 oferta activa' : '$count ofertas activas';

  @override
  Widget build(BuildContext context) {
    final isDigital = store.type == 'digital';
    final type = isDigital ? 'Digital' : 'Física';
    final addressOrUrl = store.addressOrUrl?.trim();
    final details = addressOrUrl == null || addressOrUrl.isEmpty
        ? type
        : '$type\n$addressOrUrl';
    final subtitle = dealCount == null
        ? details
        : '$details\n${_dealsText(dealCount!)}';

    return Card(
      child: ListTile(
        leading: Icon(isDigital ? Icons.language : Icons.storefront_outlined),
        title: Text(store.name),
        subtitle: Text(subtitle),
        trailing: onTap == null ? null : const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
