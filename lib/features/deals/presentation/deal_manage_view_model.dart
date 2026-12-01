import 'package:flutter/foundation.dart';

import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';

/// Todo(Jandry): implementar. isSaving se activa al empezar y se desactiva
/// en finally para evitar envios duplicados.
class DealManageViewModel extends ChangeNotifier {
  DealManageViewModel(this.repository, this.publishUseCase);

  final DealsRepository repository;
  final PublishDealUseCase publishUseCase;

  bool isSaving = false;

  Future<void> createDeal({
    required String title,
    String? description,
    required double originalPrice,
    required double dealPrice,
    String? dealUrl,
    required DateTime expiresAt,
    required String storeId,
    required String categoryId,
  }) async {
    throw UnimplementedError();
  }

  Future<void> updateDeal({
    required String id,
    required String title,
    String? description,
    required double originalPrice,
    required double dealPrice,
    String? dealUrl,
    required DateTime expiresAt,
    required String storeId,
    required String categoryId,
  }) async {
    throw UnimplementedError();
  }

  Future<void> deleteDeal(String id) async {
    throw UnimplementedError();
  }
}
