import 'package:dealhunter/features/deals/domain/deal.dart';

/// Convierte una fila de la tabla deals (con el join de stores y categories)
/// en la entidad Deal del dominio.
class DealModel extends Deal {
  const DealModel({
    required super.id,
    required super.title,
    super.description,
    super.dealUrl,
    required super.originalPrice,
    required super.dealPrice,
    required super.discountPercent,
    required super.expiresAt,
    required super.createdAt,
    required super.status,
    required super.storeId,
    required super.categoryId,
    required super.userId,
    super.storeName,
    super.categoryName,
  });

  factory DealModel.fromJson(Map<String, dynamic> json) {
    final store = json['stores'] as Map<String, dynamic>?;
    final category = json['categories'] as Map<String, dynamic>?;

    return DealModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      dealUrl: json['deal_url'] as String?,
      originalPrice: (json['original_price'] as num).toDouble(),
      dealPrice: (json['deal_price'] as num).toDouble(),
      discountPercent: (json['discount_percent'] as num).toDouble(),
      expiresAt: DateTime.parse(json['expires_at'] as String).toLocal(),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      status: json['status'] as String,
      storeId: json['store_id'] as String,
      categoryId: json['category_id'] as String,
      userId: json['user_id'] as String,
      storeName: store?['name'] as String?,
      categoryName: category?['name'] as String?,
    );
  }
}
