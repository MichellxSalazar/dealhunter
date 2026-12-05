import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/get_active_deals_use_case.dart';

enum DealSort { recent, discount, price }

class DealsViewModel extends ChangeNotifier {
  DealsViewModel(this.getActiveDeals);

  final GetActiveDealsUseCase getActiveDeals;

  ViewState state = ViewState.loading;
  String? errorMessage;
  String query = '';
  String? storeFilter;
  String? categoryFilter;
  DealSort sort = DealSort.recent;

  List<Deal> _allDeals = [];
  bool _isLoading = false;

  /// Lista derivada: aplica texto + tienda + categoria sin modificar
  /// la lista original.
  List<Deal> get visibleDeals {
    final text = query.trim().toLowerCase();
    final result = _allDeals.where((deal) {
      final matchesText =
          text.isEmpty || deal.title.toLowerCase().contains(text);
      final matchesStore = storeFilter == null || deal.storeId == storeFilter;
      final matchesCategory =
          categoryFilter == null || deal.categoryId == categoryFilter;
      return matchesText && matchesStore && matchesCategory;
    }).toList();

    switch (sort) {
      case DealSort.recent:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case DealSort.discount:
        result.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
      case DealSort.price:
        result.sort((a, b) => a.dealPrice.compareTo(b.dealPrice));
    }
    return result;
  }

  /// Ofertas activas de una tienda (para mostrar el contador).
  int dealCountForStore(String storeId) =>
      _allDeals.where((deal) => deal.storeId == storeId).length;

  /// Ofertas activas de una categoría (para mostrar el contador).
  int dealCountForCategory(String categoryId) =>
      _allDeals.where((deal) => deal.categoryId == categoryId).length;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty || storeFilter != null || categoryFilter != null;

  Future<void> loadDeals() async {
    if (_isLoading) return;
    _isLoading = true;
    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      _allDeals = await getActiveDeals();
      state = _allDeals.isEmpty ? ViewState.empty : ViewState.data;
    } on AppFailure catch (failure) {
      _allDeals = [];
      errorMessage = failure.message;
      state = ViewState.error;
    } catch (error) {
      _allDeals = [];
      errorMessage = 'Ocurrió un problema inesperado.';
      state = ViewState.error;
      debugPrint('Error al cargar ofertas: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setStoreFilter(String? storeId) {
    storeFilter = storeId;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    categoryFilter = categoryId;
    notifyListeners();
  }

  void setSort(DealSort value) {
    sort = value;
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    storeFilter = null;
    categoryFilter = null;
    notifyListeners();
  }
}
