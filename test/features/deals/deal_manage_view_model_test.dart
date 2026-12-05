import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';
import 'package:dealhunter/features/deals/presentation/deal_manage_view_model.dart';

/// Fake en memoria solo para estas pruebas (privado para no chocar con el
/// FakeDealsRepository que crea Ronnie).
class _FakeDealsRepository implements DealsRepository {
  /// Si no es null, las operaciones de escritura lanzan este error.
  Object? errorToThrow;

  final List<NewDeal> created = [];
  final Map<String, NewDeal> updated = {};
  final List<String> deleted = [];

  Deal _toDeal(String id, NewDeal deal) => Deal(
    id: id,
    title: deal.title,
    description: deal.description,
    dealUrl: deal.dealUrl,
    originalPrice: deal.originalPrice,
    dealPrice: deal.dealPrice,
    discountPercent: deal.discountPercent,
    expiresAt: deal.expiresAt,
    createdAt: DateTime.now(),
    status: 'active',
    storeId: deal.storeId,
    categoryId: deal.categoryId,
    userId: 'user-1',
  );

  void _throwIfNeeded() {
    final error = errorToThrow;
    if (error != null) throw error;
  }

  @override
  Future<List<Deal>> getDeals() async => [];

  @override
  Future<Deal?> getDealById(String id) async => null;

  @override
  Future<List<Deal>> getMyDeals(String userId) async => [];

  @override
  Future<Deal> createDeal(NewDeal deal) async {
    _throwIfNeeded();
    created.add(deal);
    return _toDeal('deal-${created.length}', deal);
  }

  @override
  Future<Deal> updateDeal(String id, NewDeal deal) async {
    _throwIfNeeded();
    updated[id] = deal;
    return _toDeal(id, deal);
  }

  @override
  Future<void> deleteDeal(String id) async {
    _throwIfNeeded();
    deleted.add(id);
  }

  @override
  Future<void> reportExpired(String id) async {}
}

void main() {
  late _FakeDealsRepository repository;
  late DealManageViewModel viewModel;

  setUp(() {
    repository = _FakeDealsRepository();
    viewModel = DealManageViewModel(repository, const PublishDealUseCase());
  });

  Future<bool> createValidDeal({String title = 'Audifonos inalambricos'}) {
    return viewModel.createDeal(
      title: title,
      originalPrice: 100,
      dealPrice: 75,
      expiresAt: DateTime.now().add(const Duration(days: 1)),
      storeId: 'store-1',
      categoryId: 'category-1',
    );
  }

  group('DealManageViewModel', () {
    test(
      'createDeal valido devuelve true y guarda en el repositorio',
      () async {
        final ok = await createValidDeal();

        expect(ok, isTrue);
        expect(viewModel.errorMessage, isNull);
        expect(viewModel.isSaving, isFalse);
        expect(repository.created.length, 1);
        expect(repository.created.first.discountPercent, 25.0);
      },
    );

    test(
      'createDeal con titulo corto devuelve false y no llama al repositorio',
      () async {
        final ok = await createValidDeal(title: 'abc');

        expect(ok, isFalse);
        expect(viewModel.errorMessage, isNotNull);
        expect(viewModel.isSaving, isFalse);
        expect(repository.created, isEmpty);
      },
    );

    test('si el repositorio lanza AppFailure se guarda su mensaje', () async {
      repository.errorToThrow = const AppFailure(
        'No tienes permiso para esta acción.',
      );

      final ok = await createValidDeal();

      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'No tienes permiso para esta acción.');
      expect(viewModel.isSaving, isFalse);
    });

    test('un error inesperado se traduce a un mensaje generico', () async {
      repository.errorToThrow = Exception('fallo raro');

      final ok = await viewModel.deleteDeal('deal-1');

      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'Ocurrió un problema inesperado.');
      expect(repository.deleted, isEmpty);
    });

    test('updateDeal valido envia los datos con el id correcto', () async {
      final ok = await viewModel.updateDeal(
        id: 'deal-7',
        title: 'Monitor 27 pulgadas',
        originalPrice: 300,
        dealPrice: 240,
        expiresAt: DateTime.now().add(const Duration(days: 2)),
        storeId: 'store-1',
        categoryId: 'category-1',
      );

      expect(ok, isTrue);
      expect(repository.updated['deal-7']?.title, 'Monitor 27 pulgadas');
      expect(repository.updated['deal-7']?.discountPercent, 20.0);
    });

    test('deleteDeal correcto devuelve true', () async {
      final ok = await viewModel.deleteDeal('deal-3');

      expect(ok, isTrue);
      expect(repository.deleted, ['deal-3']);
    });

    test('evita doble envio: la segunda llamada devuelve false', () async {
      final first = createValidDeal();
      final second = createValidDeal();

      expect(await second, isFalse);
      expect(await first, isTrue);
      expect(repository.created.length, 1);
    });

    test('clearError borra el mensaje y avisa a la vista', () async {
      await createValidDeal(title: 'abc');
      var notified = 0;
      viewModel.addListener(() => notified++);

      viewModel.clearError();

      expect(viewModel.errorMessage, isNull);
      expect(notified, 1);
    });
  });
}
