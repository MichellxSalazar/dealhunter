import 'package:flutter/material.dart';

import 'package:dealhunter/features/deals/domain/deal.dart';

/// Todo(Jandry): mostrar Editar y Eliminar solo si deal.userId es el usuario
/// actual. Ronnie ya lo coloca en deal_detail_page.dart.
class DealOwnerActions extends StatelessWidget {
  const DealOwnerActions({super.key, required this.deal});

  final Deal deal;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
