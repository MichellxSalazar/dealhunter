import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';

class DealDetailViewModel extends ChangeNotifier {
  DealDetailViewModel(this.repository);

  final DealsRepository repository;

  ViewState state = ViewState.loading;
  Deal? deal;
  String? errorMessage;

  Future<void> load(String id) async {
    state = ViewState.loading;
    deal = null;
    errorMessage = null;
    notifyListeners();

    try {
      final result = await repository.getDealById(id);
      deal = result;
      state = result == null ? ViewState.empty : ViewState.data;
    } on AppFailure catch (failure) {
      errorMessage = failure.message;
      state = ViewState.error;
    } catch (error) {
      errorMessage = 'Ocurrió un problema inesperado.';
      state = ViewState.error;
      debugPrint('Error al cargar la oferta: $error');
    } finally {
      notifyListeners();
    }
  }
}
