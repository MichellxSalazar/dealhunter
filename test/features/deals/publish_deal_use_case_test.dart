import 'package:flutter_test/flutter_test.dart';

import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';
import 'package:dealhunter/features/deals/domain/publish_deal_use_case.dart';

void main() {
  const useCase = PublishDealUseCase();

  /// Arma una oferta valida; cada prueba cambia solo el dato que le interesa.
  NewDeal buildDeal({
    String title = 'Audifonos inalambricos',
    String? description,
    double originalPrice = 100,
    double dealPrice = 75,
    String? dealUrl,
    DateTime? expiresAt,
  }) {
    return useCase.build(
      title: title,
      description: description,
      originalPrice: originalPrice,
      dealPrice: dealPrice,
      dealUrl: dealUrl,
      expiresAt: expiresAt ?? DateTime.now().add(const Duration(days: 1)),
      storeId: 'store-1',
      categoryId: 'category-1',
    );
  }

  final throwsAppFailure = throwsA(isA<AppFailure>());

  group('PublishDealUseCase', () {
    test('una oferta valida devuelve NewDeal con descuento calculado', () {
      final deal = buildDeal();

      expect(deal.title, 'Audifonos inalambricos');
      expect(deal.discountPercent, 25.0);
      expect(deal.storeId, 'store-1');
      expect(deal.categoryId, 'category-1');
    });

    test('el descuento se redondea a 2 decimales', () {
      final deal = buildDeal(originalPrice: 30, dealPrice: 19.99);

      expect(deal.discountPercent, 33.37);
    });

    test('quita espacios del titulo', () {
      final deal = buildDeal(title: '   Laptop gamer   ');

      expect(deal.title, 'Laptop gamer');
    });

    test('titulo con menos de 5 caracteres lanza AppFailure', () {
      expect(() => buildDeal(title: 'abc'), throwsAppFailure);
    });

    test('titulo de 5 caracteres solo con espacios alrededor falla', () {
      expect(() => buildDeal(title: '  abcd  '), throwsAppFailure);
    });

    test('precio original cero lanza AppFailure', () {
      expect(() => buildDeal(originalPrice: 0, dealPrice: 0), throwsAppFailure);
    });

    test('precio de oferta negativo lanza AppFailure', () {
      expect(() => buildDeal(dealPrice: -1), throwsAppFailure);
    });

    test('precio de oferta igual al original lanza AppFailure', () {
      expect(() => buildDeal(dealPrice: 100), throwsAppFailure);
    });

    test('precio de oferta mayor al original lanza AppFailure', () {
      expect(() => buildDeal(dealPrice: 120), throwsAppFailure);
    });

    test('precio de oferta 0 es valido (100 % de descuento)', () {
      final deal = buildDeal(dealPrice: 0);

      expect(deal.discountPercent, 100.0);
    });

    test('fecha pasada lanza AppFailure', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      expect(() => buildDeal(expiresAt: yesterday), throwsAppFailure);
    });

    test('URL sin http ni https lanza AppFailure', () {
      expect(() => buildDeal(dealUrl: 'ftp://tienda.com'), throwsAppFailure);
    });

    test('texto que no es URL lanza AppFailure', () {
      expect(() => buildDeal(dealUrl: 'esto no es un link'), throwsAppFailure);
    });

    test('URL https valida se acepta', () {
      final deal = buildDeal(dealUrl: 'https://www.amazon.com/oferta');

      expect(deal.dealUrl, 'https://www.amazon.com/oferta');
    });

    test('URL vacia se acepta y viaja como null', () {
      final deal = buildDeal(dealUrl: '   ');

      expect(deal.dealUrl, isNull);
    });

    test('descripcion vacia viaja como null', () {
      final deal = buildDeal(description: '');

      expect(deal.description, isNull);
    });
  });
}
