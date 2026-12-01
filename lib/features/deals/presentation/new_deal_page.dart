import 'package:flutter/material.dart';

import 'package:dealhunter/core/widgets/stub_page.dart';

/// Todo(Jandry): reemplazar este stub por la pantalla real.
class NewDealPage extends StatelessWidget {
  const NewDealPage({super.key, this.dealId});

  /// null = publicar; con valor = editar esa oferta.
  final String? dealId;

  @override
  Widget build(BuildContext context) {
    return const StubPage(title: 'Publicar oferta');
  }
}
