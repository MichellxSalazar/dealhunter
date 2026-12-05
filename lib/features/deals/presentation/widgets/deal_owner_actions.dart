import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/presentation/deal_detail_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deal_manage_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';

/// Botones Editar y Eliminar. Solo aparecen si la oferta es del usuario
/// actual; para cualquier otra persona no se muestra nada.
class DealOwnerActions extends StatelessWidget {
  const DealOwnerActions({super.key, required this.deal});

  final Deal deal;

  Future<void> _edit(BuildContext context) async {
    final changed = await context.push<bool>('/deals/${deal.id}/edit');
    if (changed != true || !context.mounted) return;

    context.read<DealDetailViewModel>().load(deal.id);
    context.read<DealsViewModel>().loadDeals();
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar oferta'),
        content: Text(
          '¿Seguro que quieres eliminar "${deal.title}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final manage = context.read<DealManageViewModel>();
    final deals = context.read<DealsViewModel>();
    final ok = await manage.deleteDeal(deal.id);
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            manage.errorMessage ?? 'No se pudo eliminar la oferta.',
          ),
        ),
      );
      return;
    }

    deals.loadDeals();
    messenger.showSnackBar(const SnackBar(content: Text('Oferta eliminada')));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthViewModel>().user?.id;
    if (userId == null || deal.userId != userId) {
      return const SizedBox.shrink();
    }

    final isSaving = context.watch<DealManageViewModel>().isSaving;
    final errorColor = Theme.of(context).colorScheme.error;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isSaving ? null : () => _edit(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: isSaving ? null : () => _delete(context),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: errorColor,
                side: BorderSide(color: errorColor),
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Eliminar'),
            ),
          ),
        ],
      ),
    );
  }
}
