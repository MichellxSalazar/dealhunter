import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';

/// Crea, edita y elimina ofertas.
///
/// Patron de la sesion 11: el ViewModel atrapa el error, guarda el mensaje en
/// [errorMessage] y devuelve false. La pantalla solo mira el resultado.
/// [isSaving] se activa al empezar y se desactiva en finally para evitar
/// envios duplicados.
class DealManageViewModel extends ChangeNotifier {
  DealManageViewModel(this.repository, this.publishUseCase);

  final DealsRepository repository;
  final PublishDealUseCase publishUseCase;

  bool isSaving = false;
  String? errorMessage;

  /// true si salio bien. false si fallo (revisa [errorMessage]) o si ya habia
  /// otra operacion en curso.
  Future<bool> createDeal({
    required String title,
    String? description,
    required double originalPrice,
    required double dealPrice,
    String? dealUrl,
    required DateTime expiresAt,
    required String storeId,
    required String categoryId,
  }) {
    return _run(() async {
      final deal = publishUseCase.build(
        title: title,
        description: description,
        originalPrice: originalPrice,
        dealPrice: dealPrice,
        dealUrl: dealUrl,
        expiresAt: expiresAt,
        storeId: storeId,
        categoryId: categoryId,
      );
      await repository.createDeal(deal);
    });
  }

  Future<bool> updateDeal({
    required String id,
    required String title,
    String? description,
    required double originalPrice,
    required double dealPrice,
    String? dealUrl,
    required DateTime expiresAt,
    required String storeId,
    required String categoryId,
  }) {
    return _run(() async {
      final deal = publishUseCase.build(
        title: title,
        description: description,
        originalPrice: originalPrice,
        dealPrice: dealPrice,
        dealUrl: dealUrl,
        expiresAt: expiresAt,
        storeId: storeId,
        categoryId: categoryId,
      );
      await repository.updateDeal(id, deal);
    });
  }

  Future<bool> deleteDeal(String id) {
    return _run(() => repository.deleteDeal(id));
  }

  void clearError() {
    if (errorMessage == null) return;
    errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (isSaving) return false;
    isSaving = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppFailure catch (failure) {
      errorMessage = failure.message;
      return false;
    } catch (error) {
      debugPrint('Error inesperado: $error');
      errorMessage = mapError(error).message;
      return false;
    } finally {
      isSaving = false;
      notifyListeners();
    }
  }
}
