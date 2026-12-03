import 'package:flutter/material.dart';

import 'package:dealhunter/features/stores/domain/store.dart';

class StoreCard extends StatelessWidget {
  const StoreCard({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final isDigital = store.type == 'digital';
    final type = isDigital ? 'Digital' : 'Física';
    final addressOrUrl = store.addressOrUrl?.trim();
    final subtitle = addressOrUrl == null || addressOrUrl.isEmpty
        ? type
        : '$type\n$addressOrUrl';

    return Card(
      child: ListTile(
        leading: Icon(isDigital ? Icons.language : Icons.storefront_outlined),
        title: Text(store.name),
        subtitle: Text(subtitle),
      ),
    );
  }
}