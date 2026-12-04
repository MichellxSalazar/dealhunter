import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:dealhunter/features/categories/domain/categories_repository.dart';
import 'package:dealhunter/features/categories/domain/category.dart' as domain;
import 'package:dealhunter/features/categories/presentation/categories_view_model.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';
import 'package:dealhunter/features/deals/presentation/deal_detail_view_model.dart';
import 'package:dealhunter/features/deals/presentation/deal_manage_view_model.dart';
import 'package:dealhunter/features/deals/presentation/new_deal_page.dart';
import 'package:dealhunter/features/stores/domain/store.dart';
import 'package:dealhunter/features/stores/domain/stores_repository.dart';
import 'package:dealhunter/features/stores/presentation/stores_view_model.dart';

class _FakeStoresRepository implements StoresRepository {
  @override
  Future<List<Store>> getStores() async => const [
    Store(id: 'store-1', name: 'Amazon', type: 'digital'),
  ];
}

class _FakeCategoriesRepository implements CategoriesRepository {
  @override
  Future<List<domain.Category>> getCategories() async => const [
    domain.Category(id: 'category-1', name: 'Tecnología', icon: 'devices'),
  ];
}

/// Solo guarda lo que se intenta crear; el formulario vacio no debe llegar aqui.
class _FakeDealsRepository implements DealsRepository {
  final List<NewDeal> created = [];

  @override
  Future<Deal> createDeal(NewDeal deal) async {
    created.add(deal);
    throw UnimplementedError();
  }

  @override
  Future<List<Deal>> getDeals() async => [];

  @override
  Future<Deal?> getDealById(String id) async => null;

  @override
  Future<List<Deal>> getMyDeals(String userId) async => [];

  @override
  Future<Deal> updateDeal(String id, NewDeal deal) =>
      throw UnimplementedError();

  @override
  Future<void> deleteDeal(String id) async {}

  @override
  Future<void> reportExpired(String id) async {}
}

void main() {
  late _FakeDealsRepository dealsRepository;

  Future<void> pumpPage(WidgetTester tester) async {
    dealsRepository = _FakeDealsRepository();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => StoresViewModel(_FakeStoresRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => CategoriesViewModel(_FakeCategoriesRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => DealDetailViewModel(dealsRepository),
          ),
          ChangeNotifierProvider(
            create: (_) => DealManageViewModel(
              dealsRepository,
              const PublishDealUseCase(),
            ),
          ),
        ],
        child: const MaterialApp(home: NewDealPage()),
      ),
    );
    // Primer frame + carga de tiendas y categorias.
    await tester.pumpAndSettle();
  }

  Future<void> tapSave(WidgetTester tester) async {
    final saveButton = find.text('Guardar');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pump();
  }

  testWidgets('al guardar con el formulario vacio aparece Escribe un título', (
    tester,
  ) async {
    await pumpPage(tester);

    await tapSave(tester);

    expect(find.text('Escribe un título'), findsOneWidget);
    expect(find.text('Elige la fecha de expiración'), findsOneWidget);
    expect(find.text('Elige una tienda'), findsOneWidget);
    expect(find.text('Elige una categoría'), findsOneWidget);
    expect(dealsRepository.created, isEmpty);
  });

  testWidgets('un precio que no es numero muestra Escribe un número válido', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio original'),
      'abc',
    );
    await tapSave(tester);

    expect(find.text('Escribe un número válido'), findsWidgets);
  });

  testWidgets('el precio de oferta debe ser menor al original', (tester) async {
    await pumpPage(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio original'),
      '50',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Precio de oferta'),
      '80,5',
    );
    await tapSave(tester);

    expect(find.text('Debe ser menor que el precio original'), findsOneWidget);
  });

  testWidgets('las tiendas y categorias se cargan en los dropdowns', (
    tester,
  ) async {
    await pumpPage(tester);

    expect(find.text('Tienda'), findsOneWidget);
    expect(find.text('Categoría'), findsOneWidget);
    expect(find.text('Cargando tiendas...'), findsNothing);
    expect(find.text('Cargando categorías...'), findsNothing);
  });
}
