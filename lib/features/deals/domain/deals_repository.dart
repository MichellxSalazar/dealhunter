import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';

abstract class DealsRepository {
  /// Todas las ofertas; el filtro de activas lo hace GetActiveDealsUseCase.
  Future<List<Deal>> getDeals();
  Future<Deal?> getDealById(String id);
  Future<List<Deal>> getMyDeals(String userId);
  Future<Deal> createDeal(NewDeal deal);
  Future<Deal> updateDeal(String id, NewDeal deal);
  Future<void> deleteDeal(String id);

  /// Opcional (RPC report_expired).
  Future<void> reportExpired(String id);
}
