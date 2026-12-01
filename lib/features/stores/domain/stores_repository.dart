import 'package:dealhunter/features/stores/domain/store.dart';

abstract class StoresRepository {
  Future<List<Store>> getStores();
}
