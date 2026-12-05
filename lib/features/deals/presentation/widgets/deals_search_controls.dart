import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';

/// Campo de busqueda y filtros de tienda y categoria.
class DealsSearchControls extends StatefulWidget {
  const DealsSearchControls({super.key});

  @override
  State<DealsSearchControls> createState() => _DealsSearchControlsState();
}

class _DealsSearchControlsState extends State<DealsSearchControls> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: context.read<DealsViewModel>().query,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _controller.clear();
    context.read<DealsViewModel>().clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final deals = context.watch<DealsViewModel>();
    final stores = context.watch<StoresViewModel>().stores;
    final categories = context.watch<CategoriesViewModel>().categories;

    // Si los filtros se limpiaron desde la lista, vacia tambien el campo.
    if (_controller.text != deals.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _controller.text = deals.query;
      });
    }

    final storeValue = stores.any((store) => store.id == deals.storeFilter)
        ? deals.storeFilter
        : null;
    final categoryValue =
        categories.any((category) => category.id == deals.categoryFilter)
        ? deals.categoryFilter
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: 'Buscar oferta',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
            onChanged: (value) =>
                context.read<DealsViewModel>().setQuery(value),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: storeValue,
                  hint: const Text('Tienda'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Tiendas', maxLines: 1),
                    ),
                    for (final store in stores)
                      DropdownMenuItem<String?>(
                        value: store.id,
                        child: Text(
                          store.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      context.read<DealsViewModel>().setStoreFilter(value),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: categoryValue,
                  hint: const Text('Categoría'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Categorías', maxLines: 1),
                    ),
                    for (final category in categories)
                      DropdownMenuItem<String?>(
                        value: category.id,
                        child: Text(
                          category.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      context.read<DealsViewModel>().setCategoryFilter(value),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<DealSort>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: DealSort.recent, label: Text('Recientes')),
                ButtonSegment(
                  value: DealSort.discount,
                  label: Text('Descuento'),
                ),
                ButtonSegment(value: DealSort.price, label: Text('Precio')),
              ],
              selected: {deals.sort},
              onSelectionChanged: (selection) =>
                  context.read<DealsViewModel>().setSort(selection.first),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: deals.hasActiveFilters ? _clearFilters : null,
              icon: const Icon(Icons.filter_alt_off),
              label: const Text('Limpiar filtros'),
            ),
          ),
        ],
      ),
    );
  }
}
