import 'package:dealhunter/features/deals/data/deals_remote_service.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';

/// Todo(Ronnie): implementar usando mapError de core/error.
class DealsRepositoryImpl implements DealsRepository {
  const DealsRepositoryImpl(this.service);

  final DealsRemoteService service;

  @override
  Future<List<Deal>> getDeals() => throw UnimplementedError();

  @override
  Future<Deal?> getDealById(String id) => throw UnimplementedError();

  @override
  Future<List<Deal>> getMyDeals(String userId) => throw UnimplementedError();

  @override
  Future<Deal> createDeal(NewDeal deal) => throw UnimplementedError();

  @override
  Future<Deal> updateDeal(String id, NewDeal deal) =>
      throw UnimplementedError();

  @override
  Future<void> deleteDeal(String id) => throw UnimplementedError();

  @override
  Future<void> reportExpired(String id) => throw UnimplementedError();
}
