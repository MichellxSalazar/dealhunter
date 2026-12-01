import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/stores/domain/store.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';

/// Todo(Manuel): implementar los 4 estados (loading, data, empty, error).
class StoresViewModel extends ChangeNotifier {
  StoresViewModel(this.repository);

  final StoresRepository repository;

  ViewState state = ViewState.loading;
  List<Store> stores = [];
  String? errorMessage;

  /// STUB: sirve tambien para Reintentar.
  Future<void> loadStores() async {
    state = ViewState.empty;
    notifyListeners();
  }
}
