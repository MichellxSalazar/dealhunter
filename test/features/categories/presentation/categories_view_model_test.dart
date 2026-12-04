import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/categories/domain/categories_repository.dart';
import 'package:dealhunter/features/categories/domain/category.dart';
import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';

class FakeCategoriesRepository implements CategoriesRepository {
  FakeCategoriesRepository(this.load);

  final Future<List<Category>> Function() load;

  @override
  Future<List<Category>> getCategories() => load();
}

void main() {
  test('pasa a data cuando recibe categorías', () async {
    const category = Category(id: '1', name: 'Tecnología', icon: 'devices');
    final viewModel = CategoriesViewModel(
      FakeCategoriesRepository(() async => [category]),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadCategories();

    expect(viewModel.state, ViewState.data);
    expect(viewModel.categories, [category]);
  });

  test('pasa a empty cuando la lista está vacía', () async {
    final viewModel = CategoriesViewModel(
      FakeCategoriesRepository(() async => []),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadCategories();

    expect(viewModel.state, ViewState.empty);
    expect(viewModel.categories, isEmpty);
  });

  test('pasa a error y conserva el mensaje del fallo', () async {
    const message = 'No se pudieron cargar las categorías.';
    final viewModel = CategoriesViewModel(
      FakeCategoriesRepository(() async => throw const AppFailure(message)),
    );
    addTearDown(viewModel.dispose);

    await viewModel.loadCategories();

    expect(viewModel.state, ViewState.error);
    expect(viewModel.errorMessage, message);
    expect(viewModel.categories, isEmpty);
  });
}
