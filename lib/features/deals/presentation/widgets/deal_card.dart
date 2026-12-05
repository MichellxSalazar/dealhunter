import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:dealhunter/features/deals/domain/deal.dart';

/// Tarjeta reutilizable de una oferta. Al tocarla abre el detalle.
class DealCard extends StatelessWidget {
  const DealCard({super.key, required this.deal});

  final Deal deal;

  static final NumberFormat _money = NumberFormat.currency(symbol: '\$');
  static final DateFormat _date = DateFormat('dd/MM/yyyy HH:mm');

  void _open(BuildContext context) => context.push('/deals/${deal.id}');

  /// Texto de urgencia si la oferta vence pronto; null si aún falta mucho.
  static String? urgencyLabel(DateTime expiresAt, [DateTime? now]) {
    final left = expiresAt.difference(now ?? DateTime.now());
    if (left.isNegative) return 'Vencida';
    if (left.inHours < 24) return 'Vence hoy';
    if (left.inDays <= 3) return 'Vence en ${left.inDays} días';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final store = deal.storeName ?? 'Tienda sin nombre';
    final discount = '-${deal.discountPercent.toStringAsFixed(0)}%';
    final price = _money.format(deal.dealPrice);
    final original = _money.format(deal.originalPrice);
    final expires = _date.format(deal.expiresAt);
    final urgency = urgencyLabel(deal.expiresAt);

    return Semantics(
      button: true,
      label:
          '${deal.title}, $store, precio $price, antes $original, '
          'descuento $discount, vence $expires${urgency == null ? '' : ', $urgency'}',
      onTap: () => _open(context),
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(deal.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(store, style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(price, style: theme.textTheme.titleLarge),
                    Text(
                      original,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Chip(
                      label: Text(discount),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Vence: $expires',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                    if (urgency != null)
                      Text(
                        urgency,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
