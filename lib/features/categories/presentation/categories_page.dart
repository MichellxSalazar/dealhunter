import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/core/widgets/empty_view.dart';
import 'package:dealhunter/core/widgets/error_view.dart';
import 'package:dealhunter/core/widgets/loading_view.dart';
import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';
import 'package:dealhunter/features/categories/presentation/widgets/category_card.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<CategoriesViewModel>().loadCategories();
      }
    });
  }

  void _showDealsOf(String categoryId) {
    final deals = context.read<DealsViewModel>();
    deals.clearFilters();
    deals.setCategoryFilter(categoryId);
    context.go('/deals');
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CategoriesViewModel>();
    final deals = context.watch<DealsViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorías'),
        actions: [
          IconButton(
            tooltip: 'Actualizar categorías',
            onPressed: viewModel.isLoading ? null : viewModel.loadCategories,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (viewModel.state) {
        ViewState.loading when viewModel.categories.isEmpty =>
          const LoadingView(),
        ViewState.loading || ViewState.data => RefreshIndicator(
          onRefresh: viewModel.loadCategories,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            itemCount: viewModel.categories.length,
            itemBuilder: (context, index) {
              final category = viewModel.categories[index];
              return CategoryCard(
                category: category,
                onTap: () => _showDealsOf(category.id),
                dealCount: deals.dealCountForCategory(category.id),
              );
            },
          ),
        ),
        ViewState.empty => const EmptyView(
          message: 'No hay categorías disponibles.',
        ),
        ViewState.error => ErrorView(
          message:
              viewModel.errorMessage ?? 'No pudimos cargar las categorías.',
          onRetry: viewModel.loadCategories,
        ),
      },
    );
  }
}
