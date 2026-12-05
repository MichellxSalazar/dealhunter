import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/core/widgets/error_view.dart';
import 'package:dealhunter/core/widgets/loading_view.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/presentation/deal_detail_view_model.dart';
import 'package:dealhunter/features/deals/presentation/widgets/deal_owner_actions.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';

class DealDetailPage extends StatefulWidget {
  const DealDetailPage({super.key, required this.dealId});
  final String dealId;

  @override
  State<DealDetailPage> createState() => _DealDetailPageState();
}

class _DealDetailPageState extends State<DealDetailPage> {
  static final NumberFormat _money = NumberFormat.currency(symbol: '\$');
  static final DateFormat _date = DateFormat('dd/MM/yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DealDetailViewModel>().load(widget.dealId);
    });
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/deals');
    }
  }

  Future<void> _copyLink(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Enlace copiado')));
  }

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url.contains('://') ? url : 'https://$url');
    final opened =
        uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el enlace')),
      );
    }
  }

  Future<void> _reportExpired() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reportar oferta vencida'),
        content: const Text(
          '¿Esta oferta ya no está disponible? '
          'Dejará de mostrarse en la lista.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reportar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final viewModel = context.read<DealDetailViewModel>();
    final ok = await viewModel.reportExpired();
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    if (!ok) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            viewModel.reportError ?? 'No se pudo reportar la oferta.',
          ),
        ),
      );
      return;
    }
    context.read<DealsViewModel>().loadDeals();
    messenger.showSnackBar(
      const SnackBar(content: Text('Gracias, la oferta se marcó como vencida')),
    );
    _goBack();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DealDetailViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de oferta')),
      body: _buildBody(viewModel),
    );
  }

  Widget _buildBody(DealDetailViewModel viewModel) {
    final deal = viewModel.deal;
    final isOtherDeal = deal != null && deal.id != widget.dealId;

    if (viewModel.state == ViewState.loading || isOtherDeal) {
      return const LoadingView();
    }
    if (viewModel.state == ViewState.error) {
      return ErrorView(
        message: viewModel.errorMessage ?? 'Ocurrió un problema inesperado.',
        onRetry: () => context.read<DealDetailViewModel>().load(widget.dealId),
      );
    }
    if (deal == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Esa oferta ya no existe.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _goBack,
                child: const Text('Volver a ofertas'),
              ),
            ],
          ),
        ),
      );
    }
    return _buildDetail(deal);
  }

  Widget _buildDetail(Deal deal) {
    final theme = Theme.of(context);
    final description = deal.description?.trim() ?? '';
    final userId = context.watch<AuthViewModel>().user?.id;
    final isReporting = context.watch<DealDetailViewModel>().isReporting;
    final canReport =
        deal.status == 'active' && userId != null && deal.userId != userId;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Semantics(
          header: true,
          child: Text(deal.title, style: theme.textTheme.headlineSmall),
        ),
        const SizedBox(height: 16),
        Text(
          'Precio de oferta: ${_money.format(deal.dealPrice)}',
          style: theme.textTheme.titleLarge,
        ),
        Text(
          'Precio original: ${_money.format(deal.originalPrice)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            decoration: TextDecoration.lineThrough,
          ),
        ),
        Text('Descuento: ${deal.discountPercent.toStringAsFixed(0)}%'),
        const SizedBox(height: 16),
        Text('Tienda: ${deal.storeName ?? 'Sin tienda'}'),
        Text('Categoría: ${deal.categoryName ?? 'Sin categoría'}'),
        Text('Estado: ${deal.status == 'active' ? 'Activa' : 'Expirada'}'),
        Text('Vence: ${_date.format(deal.expiresAt)}'),
        Text('Publicada: ${_date.format(deal.createdAt)}'),
        const SizedBox(height: 16),
        Text(description.isEmpty ? 'Sin descripción.' : description),
        if (deal.dealUrl != null && deal.dealUrl!.trim().isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Enlace de la oferta', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          SelectableText(deal.dealUrl!),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _copyLink(deal.dealUrl!),
            icon: const Icon(Icons.copy),
            label: const Text('Copiar enlace'),
          ),
        ],
        const SizedBox(height: 24),
        DealOwnerActions(deal: deal),
        if (canReport) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: () => _openLink(deal.dealUrl!),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Ir a la oferta'),
          ),
          OutlinedButton.icon(
            onPressed: isReporting ? null : _reportExpired,
            icon: const Icon(Icons.flag_outlined),
            label: const Text('Reportar como vencida'),
          ),
        ],
      ],
    );
  }
}
