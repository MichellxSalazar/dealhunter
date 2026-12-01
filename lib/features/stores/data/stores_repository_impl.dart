import 'package:dealhunter/features/stores/data/stores_remote_service.dart';
import 'package:dealhunter/features/stores/domain/store.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';

/// Todo(Manuel): implementar usando mapError de core/error.
class StoresRepositoryImpl implements StoresRepository {
  const StoresRepositoryImpl(this.service);

  final StoresRemoteService service;

  @override
  Future<List<Store>> getStores() => throw UnimplementedError();
}
