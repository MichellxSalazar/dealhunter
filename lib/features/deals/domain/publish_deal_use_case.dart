import 'package:dealhunter/features/deals/domain/new_deal.dart';

class PublishDealUseCase {
  const PublishDealUseCase();

  /// Todo(Jandry): validar y calcular el descuento. Lanza AppFailure si algo
  /// no cumple (titulo >= 5, precios, fecha futura, URL http/https opcional).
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
    throw UnimplementedError('PublishDealUseCase.build');
  }
}
