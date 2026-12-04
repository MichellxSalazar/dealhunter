import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';
import 'package:dealhunter/features/deals/presentation/my_deals_view_model.dart';

class _FakeDealsRepository implements DealsRepository {
  _FakeDealsRepository(this.loadMyDeals);

  final Future<List<Deal>> Function(String userId) loadMyDeals;
  String? requestedUserId;

  @override
  Future<List<Deal>> getMyDeals(String userId) {
    requestedUserId = userId;
    return loadMyDeals(userId);
  }

  @override
  Future<List<Deal>> getDeals() async => [];

  @override
  Future<Deal?> getDealById(String id) async => null;

  @override
  Future<Deal> createDeal(NewDeal deal) => throw UnimplementedError();

  @override
  Future<Deal> updateDeal(String id, NewDeal deal) =>
      throw UnimplementedError();

  @override
  Future<void> deleteDeal(String id) async {}

  @override
  Future<void> reportExpired(String id) async {}
}

Deal _deal(String id) => Deal(
  id: id,
  title: 'Oferta $id',
  originalPrice: 100,
  dealPrice: 80,
  discountPercent: 20,
  expiresAt: DateTime.now().add(const Duration(days: 1)),
  createdAt: DateTime.now(),
  status: 'active',
  storeId: 'store-1',
  categoryId: 'category-1',
  userId: 'user-1',
);

void main() {
  test('pasa a data con las ofertas del usuario', () async {
    final repository = _FakeDealsRepository(
      (_) async => [_deal('1'), _deal('2')],
    );
    final viewModel = MyDealsViewModel(repository);
    addTearDown(viewModel.dispose);

    await viewModel.load('user-1');

    expect(viewModel.state, ViewState.data);
    expect(viewModel.deals.length, 2);
    expect(repository.requestedUserId, 'user-1');
    expect(viewModel.isLoading, isFalse);
  });

  test('pasa a empty si el usuario no tiene ofertas', () async {
    final viewModel = MyDealsViewModel(_FakeDealsRepository((_) async => []));
    addTearDown(viewModel.dispose);

    await viewModel.load('user-1');

    expect(viewModel.state, ViewState.empty);
    expect(viewModel.deals, isEmpty);
  });

  test('pasa a error y guarda el mensaje', () async {
    const message = 'Revisa tu conexión a internet.';
    final viewModel = MyDealsViewModel(
      _FakeDealsRepository((_) async => throw const AppFailure(message)),
    );
    addTearDown(viewModel.dispose);

    await viewModel.load('user-1');

    expect(viewModel.state, ViewState.error);
    expect(viewModel.errorMessage, message);
    expect(viewModel.deals, isEmpty);
  });
}
