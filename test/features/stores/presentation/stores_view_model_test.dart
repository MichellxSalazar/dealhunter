import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/stores/domain/store.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';

class FakeStoresRepository implements StoresRepository {
  FakeStoresRepository(this.load);

  final Future<List<Store>> Function() load;

  @override
  Future<List<Store>> getStores() => load();
}

void main() {
  test('pasa a data cuando recibe tiendas', () async {
    const store = Store(id: '1', name: 'Amazon', type: 'digital');
    final viewModel = StoresViewModel(
      FakeStoresRepository(() async => [store]),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadStores();

    expect(viewModel.state, ViewState.data);
    expect(viewModel.stores, [store]);
  });

  test('pasa a empty cuando la lista está vacía', () async {
    final viewModel = StoresViewModel(FakeStoresRepository(() async => []));
    addTearDown(viewModel.dispose);

    await viewModel.loadStores();

    expect(viewModel.state, ViewState.empty);
    expect(viewModel.stores, isEmpty);
  });

  test('pasa a error y conserva el mensaje del fallo', () async {
    const message = 'No se pudieron cargar las tiendas.';
    final viewModel = StoresViewModel(
      FakeStoresRepository(() async => throw const AppFailure(message)),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadStores();

    expect(viewModel.state, ViewState.error);
    expect(viewModel.errorMessage, message);
    expect(viewModel.stores, isEmpty);
  });
}
