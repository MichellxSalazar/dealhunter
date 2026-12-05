import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';

/// Ofertas publicadas por el usuario actual (seccion "Mis ofertas" del
/// perfil). Maneja los 4 estados: loading, data, empty y error.
class MyDealsViewModel extends ChangeNotifier {
  MyDealsViewModel(this.repository);

  final DealsRepository repository;

  ViewState state = ViewState.loading;
  List<Deal> deals = [];
  String? errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Sirve para la primera carga, para Reintentar y para actualizar.
  Future<void> load(String userId) async {
    if (_isLoading) return;

    _isLoading = true;
    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      deals = await repository.getMyDeals(userId);
      state = deals.isEmpty ? ViewState.empty : ViewState.data;
    } catch (error) {
      deals = [];
      errorMessage = mapError(error).message;
      state = ViewState.error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
