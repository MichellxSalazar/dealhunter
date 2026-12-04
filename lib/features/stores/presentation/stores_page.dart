import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/core/widgets/empty_view.dart';
import 'package:dealhunter/core/widgets/error_view.dart';
import 'package:dealhunter/core/widgets/loading_view.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';
import 'package:dealhunter/features/stores/presentation/widgets/store_card.dart';

class StoresPage extends StatefulWidget {
  const StoresPage({super.key});

  @override
  State<StoresPage> createState() => _StoresPageState();
}

class _StoresPageState extends State<StoresPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<StoresViewModel>().loadStores();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<StoresViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiendas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar tiendas',
            onPressed: viewModel.isLoading ? null : viewModel.loadStores,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (viewModel.state) {
        ViewState.loading when viewModel.stores.isEmpty => const LoadingView(),
        ViewState.loading || ViewState.data => RefreshIndicator(
          onRefresh: viewModel.loadStores,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.stores.length,
            itemBuilder: (context, index) =>
                StoreCard(store: viewModel.stores[index]),
          ),
        ),
        ViewState.empty => const EmptyView(
          message: 'No hay tiendas disponibles.',
        ),
        ViewState.error => ErrorView(
          message: viewModel.errorMessage ?? 'No pudimos cargar las tiendas.',
          onRetry: viewModel.loadStores,
        ),
      },
    );
  }
}
