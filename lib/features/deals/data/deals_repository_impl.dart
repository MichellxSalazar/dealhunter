import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/features/deals/data/deal_model.dart';
import 'package:dealhunter/features/deals/data/deals_remote_service.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';

class DealsRepositoryImpl implements DealsRepository {
  const DealsRepositoryImpl(this.service);

  final DealsRemoteService service;

  @override
  Future<List<Deal>> getDeals() async {
    try {
      final rows = await service.getDeals();
      return rows.map(DealModel.fromJson).toList();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<Deal?> getDealById(String id) async {
    try {
      final row = await service.getDealById(id);
      if (row == null) return null;
      return DealModel.fromJson(row);
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<List<Deal>> getMyDeals(String userId) async {
    try {
      final rows = await service.getMyDeals(userId);
      return rows.map(DealModel.fromJson).toList();
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<Deal> createDeal(NewDeal deal) async {
    try {
      final row = await service.createDeal(deal);
      return DealModel.fromJson(row);
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<Deal> updateDeal(String id, NewDeal deal) async {
    try {
      final row = await service.updateDeal(id, deal);
      if (row == null) {
        throw const AppFailure('No tienes permiso para esta acción.');
      }
      return DealModel.fromJson(row);
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> deleteDeal(String id) async {
    try {
      await service.deleteDeal(id);
    } catch (error) {
      throw mapError(error);
    }
  }

  @override
  Future<void> reportExpired(String id) async {
    try {
      await service.reportExpired(id);
    } catch (error) {
      throw mapError(error);
    }
  }
}
