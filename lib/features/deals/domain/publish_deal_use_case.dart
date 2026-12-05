import 'package:dealhunter/core/error/app_failure.dart';
import 'package:dealhunter/features/deals/domain/new_deal.dart';

/// Regla de negocio para publicar o editar una oferta.
///
/// Valida los datos en orden y lanza [AppFailure] con un mensaje claro en
/// cuanto algo no cumple. El porcentaje de descuento se calcula aqui: nunca
/// lo escribe el usuario.
class PublishDealUseCase {
  const PublishDealUseCase();

  /// Mismo minimo que el CHECK de la tabla deals en el SQL.
  static const int minTitleLength = 5;

  NewDeal build({
    required String title,
    String? description,
    required double originalPrice,
    required double dealPrice,
    String? dealUrl,
    required DateTime expiresAt,
    required String storeId,
    required String categoryId,
  }) {
    final cleanTitle = title.trim();
    if (cleanTitle.length < minTitleLength) {
      throw const AppFailure(
        'El título debe tener al menos $minTitleLength caracteres.',
      );
    }

    // "!(x > 0)" tambien rechaza NaN; isFinite rechaza Infinity.
    if (!originalPrice.isFinite || !(originalPrice > 0)) {
      throw const AppFailure('El precio original debe ser mayor que 0.');
    }

    if (!dealPrice.isFinite || !(dealPrice >= 0)) {
      throw const AppFailure('El precio de oferta no puede ser negativo.');
    }

    if (dealPrice >= originalPrice) {
      throw const AppFailure(
        'El precio de oferta debe ser menor que el precio original.',
      );
    }

    if (!expiresAt.isAfter(DateTime.now())) {
      throw const AppFailure('La fecha de expiración debe ser futura.');
    }

    final cleanUrl = _emptyToNull(dealUrl);
    if (cleanUrl != null && !_isValidWebUrl(cleanUrl)) {
      throw const AppFailure(
        'El enlace debe empezar con http:// o https:// y tener un dominio.',
      );
    }

    return NewDeal(
      title: cleanTitle,
      description: _emptyToNull(description),
      originalPrice: originalPrice,
      dealPrice: dealPrice,
      discountPercent: _discountPercent(originalPrice, dealPrice),
      dealUrl: cleanUrl,
      expiresAt: expiresAt,
      storeId: storeId,
      categoryId: categoryId,
    );
  }

  /// (1 - oferta / original) * 100, redondeado a 2 decimales.
  double _discountPercent(double originalPrice, double dealPrice) {
    final percent = (1 - dealPrice / originalPrice) * 100;
    return (percent * 100).round() / 100;
  }

  bool _isValidWebUrl(String text) {
    final uri = Uri.tryParse(text);
    if (uri == null) return false;
    final hasWebScheme = uri.scheme == 'http' || uri.scheme == 'https';
    return hasWebScheme && uri.host.isNotEmpty;
  }

  String? _emptyToNull(String? text) {
    final clean = text?.trim();
    if (clean == null || clean.isEmpty) return null;
    return clean;
  }
}
