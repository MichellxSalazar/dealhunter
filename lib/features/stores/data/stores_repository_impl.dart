import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/features/stores/data/store_model.dart';
import 'package:dealhunter/features/stores/data/stores_remote_service.dart';
import 'package:dealhunter/features/stores/domain/store.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';

class StoresRepositoryImpl implements StoresRepository {
  const StoresRepositoryImpl(this.service);

  final StoresRemoteService service;

  @override
  Future<List<Store>> getStores() async {
    try {
      final rows = await service.fetchStores();
      return rows.map(StoreModel.fromJson).toList();
    } catch (error) {
      throw mapError(error);
    }
  }
}
