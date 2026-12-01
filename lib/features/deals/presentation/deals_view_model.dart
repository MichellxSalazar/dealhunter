import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/get_active_deals_use_case.dart';

/// Todo(Ronnie): implementar. visibleDeals aplica texto + tienda + categoria
/// sin modificar la lista original.
class DealsViewModel extends ChangeNotifier {
  DealsViewModel(this.getActiveDeals);

  final GetActiveDealsUseCase getActiveDeals;

  ViewState state = ViewState.loading;
  String? errorMessage;
  String query = '';
  String? storeFilter;
  String? categoryFilter;

  /// STUB: lista vacia.
  List<Deal> get visibleDeals => const [];

  Future<void> loadDeals() async {
    state = ViewState.empty;
    notifyListeners();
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

  void clearFilters() {
    query = '';
    storeFilter = null;
    categoryFilter = null;
    notifyListeners();
  }
}
