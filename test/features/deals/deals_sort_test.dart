import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/get_active_deals_use_case.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';
import 'package:dealhunter/features/deals/presentation/deals_view_model.dart';

class _FakeDealsRepository implements DealsRepository {
  _FakeDealsRepository(this.items);

  final List<Deal> items;

  @override
  Future<List<Deal>> getDeals() async => List.of(items);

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

Deal _deal(
  String id, {
  required double dealPrice,
  required double discount,
  required DateTime createdAt,
}) => Deal(
  id: id,
  title: 'Oferta $id',
  originalPrice: 100,
  dealPrice: dealPrice,
  discountPercent: discount,
  expiresAt: DateTime.now().add(const Duration(days: 1)),
  createdAt: createdAt,
  status: 'active',
  storeId: 'store-1',
  categoryId: 'category-1',
  userId: 'user-1',
);

void main() {
  late DealsViewModel viewModel;

  List<String> ids() => viewModel.visibleDeals.map((deal) => deal.id).toList();

  setUp(() async {
    final now = DateTime.now();
    final repository = _FakeDealsRepository([
      _deal(
        'a',
        dealPrice: 70,
        discount: 50,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      _deal(
        'b',
        dealPrice: 20,
        discount: 80,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      _deal('c', dealPrice: 30, discount: 10, createdAt: now),
    ]);
    viewModel = DealsViewModel(GetActiveDealsUseCase(repository));
    await viewModel.loadDeals();
  });

  test('por defecto ordena por mas recientes', () {
    expect(ids(), ['c', 'a', 'b']);
  });

  test('ordena por mayor descuento', () {
    viewModel.setSort(DealSort.discount);
    expect(ids(), ['b', 'a', 'c']);
  });

  test('ordena por menor precio', () {
    viewModel.setSort(DealSort.price);
    expect(ids(), ['b', 'c', 'a']);
  });

  test('cambiar el orden avisa a la vista y respeta los filtros', () {
    var notified = 0;
    viewModel.addListener(() => notified++);
    viewModel.setQuery('Oferta a');
    viewModel.setSort(DealSort.price);
    expect(notified, 2);
    expect(ids(), ['a']);
  });
}
