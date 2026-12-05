import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/core/widgets/empty_view.dart';
import 'package:dealhunter/core/widgets/error_view.dart';
import 'package:dealhunter/core/widgets/loading_view.dart';
import 'package:dealhunter/features/auth/presentation/auth_view_model.dart';
import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';
import 'package:dealhunter/features/deals/presentation/widgets/deal_card.dart';
import 'package:dealhunter/features/deals/presentation/widgets/deals_search_controls.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';

class DealsPage extends StatefulWidget {
  const DealsPage({super.key});

  @override
  State<DealsPage> createState() => _DealsPageState();
}

class _DealsPageState extends State<DealsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DealsViewModel>().loadDeals();

      final stores = context.read<StoresViewModel>();
      if (stores.stores.isEmpty) stores.loadStores();

      final categories = context.read<CategoriesViewModel>();
      if (categories.categories.isEmpty) categories.loadCategories();
    });
  }

  Future<void> _publish() async {
    final created = await context.push<bool>('/deals/new');
    if (created != true || !mounted) return;
    context.read<DealsViewModel>().loadDeals();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<DealsViewModel>();
    final isHunter = context.watch<AuthViewModel>().user?.isHunter ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ofertas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar ofertas',
            onPressed: viewModel.state == ViewState.loading
                ? null
                : () => context.read<DealsViewModel>().loadDeals(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          const DealsSearchControls(),
          Expanded(child: _buildBody(viewModel)),
        ],
      ),
      floatingActionButton: isHunter
          ? FloatingActionButton.extended(
              onPressed: _publish,
              tooltip: 'Publicar oferta',
              icon: const Icon(Icons.add),
              label: const Text('Publicar'),
            )
          : null,
    );
  }

  Widget _buildBody(DealsViewModel viewModel) {
    if (viewModel.state == ViewState.loading) {
      return const LoadingView();
    }
    if (viewModel.state == ViewState.error) {
      return ErrorView(
        message: viewModel.errorMessage ?? 'Ocurrió un problema inesperado.',
        onRetry: () => context.read<DealsViewModel>().loadDeals(),
      );
    }
    if (viewModel.state == ViewState.empty) {
      return const EmptyView(message: 'Todavía no hay ofertas publicadas.');
    }

    final deals = viewModel.visibleDeals;
    if (deals.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ninguna oferta coincide con la búsqueda o los filtros.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.read<DealsViewModel>().clearFilters(),
                child: const Text('Limpiar filtros'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<DealsViewModel>().loadDeals(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        itemCount: deals.length,
        itemBuilder: (context, index) => DealCard(deal: deals[index]),
      ),
    );
  }
}
