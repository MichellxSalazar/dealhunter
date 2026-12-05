import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/stores/domain/store.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';

class StoresViewModel extends ChangeNotifier {
  StoresViewModel(this.repository);

  final StoresRepository repository;

  ViewState state = ViewState.loading;
  List<Store> stores = [];
  String? errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadStores() async {
    if (isLoading) return;

    _isLoading = true;
    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      stores = await repository.getStores();
      state = stores.isEmpty ? ViewState.empty : ViewState.data;
    } catch (error) {
      stores = [];
      errorMessage = mapError(error).message;
      state = ViewState.error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
