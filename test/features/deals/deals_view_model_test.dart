import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/get_active_deals_use_case.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';

class _FakeDealsRepository implements DealsRepository {
  _FakeDealsRepository(this.items, {this.failure});

  final List<Deal> items;
  final AppFailure? failure;

  @override
  Future<List<Deal>> getDeals() async {
    if (failure != null) throw failure!;
    return List.of(items);
  }

  @override
  Future<Deal?> getDealById(String id) async => null;

  @override
  Future<List<Deal>> getMyDeals(String userId) async => [];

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

Deal _deal({
  required String id,
  required String title,
  String status = 'active',
  int daysToExpire = 3,
  String storeId = 'store-1',
  String categoryId = 'cat-1',
}) {
  final now = DateTime.now();
  return Deal(
    id: id,
    title: title,
    originalPrice: 100,
    dealPrice: 80,
    discountPercent: 20,
    expiresAt: now.add(Duration(days: daysToExpire)),
    createdAt: now,
    status: status,
    storeId: storeId,
    categoryId: categoryId,
    userId: 'user-1',
  );
}

void main() {
  test('el caso de uso deja fuera las ofertas vencidas', () async {
    final repository = _FakeDealsRepository([
      _deal(id: '1', title: 'Activa'),
      _deal(id: '2', title: 'Vencida', daysToExpire: -1),
      _deal(id: '3', title: 'Marcada expirada', status: 'expired'),
    ]);

    final result = await GetActiveDealsUseCase(repository).call();

    expect(result.map((deal) => deal.id), ['1']);
  });

  test('queda en estado vacio si no hay ofertas activas', () async {
    final model = DealsViewModel(
      GetActiveDealsUseCase(_FakeDealsRepository([])),
    );

    await model.loadDeals();

    expect(model.state, ViewState.empty);
    expect(model.errorMessage, isNull);
  });

  test('queda en estado de error con el mensaje del fallo', () async {
    final model = DealsViewModel(
      GetActiveDealsUseCase(
        _FakeDealsRepository(
          [],
          failure: const AppFailure('Revisa tu conexión a internet.'),
        ),
      ),
    );

    await model.loadDeals();

    expect(model.state, ViewState.error);
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
  });

  test('combina texto, tienda y categoria sin perder la lista', () async {
    final model = DealsViewModel(
      GetActiveDealsUseCase(
        _FakeDealsRepository([
          _deal(id: '1', title: 'Laptop gamer'),
          _deal(id: '2', title: 'Laptop oficina', storeId: 'store-2'),
          _deal(id: '3', title: 'Mouse', categoryId: 'cat-2'),
          _deal(id: '4', title: 'LAPTOP basica', categoryId: 'cat-2'),
        ]),
      ),
    );
    await model.loadDeals();

    model.setQuery('laptop');
    model.setStoreFilter('store-1');
    model.setCategoryFilter('cat-1');
    expect(model.visibleDeals.map((deal) => deal.id), ['1']);

    model.clearFilters();
    expect(model.visibleDeals.length, 4);
  });
}
