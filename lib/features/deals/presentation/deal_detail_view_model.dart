import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/core/error/error_mapper.dart';

class DealDetailViewModel extends ChangeNotifier {
  DealDetailViewModel(this.repository);

  final DealsRepository repository;

  ViewState state = ViewState.loading;
  Deal? deal;
  String? errorMessage;
  bool isReporting = false;
  String? reportError;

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

  /// Marca la oferta como vencida. Devuelve true si salió bien.
  Future<bool> reportExpired() async {
    final current = deal;
    if (current == null || isReporting) return false;
    isReporting = true;
    reportError = null;
    notifyListeners();
    try {
      await repository.reportExpired(current.id);
      return true;
    } on AppFailure catch (failure) {
      reportError = failure.message;
      return false;
    } catch (error) {
      debugPrint('Error al reportar la oferta: $error');
      reportError = mapError(error).message;
      return false;
    } finally {
      isReporting = false;
      notifyListeners();
    }
  }
}
