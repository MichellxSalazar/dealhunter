import 'package:flutter/material.dart';

import 'package:dealhunter/core/widgets/stub_page.dart';

/// Todo(Ronnie): reemplazar este stub por la pantalla real.
class DealDetailPage extends StatelessWidget {
  const DealDetailPage({super.key, required this.dealId});
  final String dealId;

  @override
  Widget build(BuildContext context) {
    return const StubPage(title: 'Detalle de oferta');
  }
}
