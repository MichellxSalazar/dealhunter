/// Datos para crear o editar una oferta. El user_id NO va aqui:
/// la base lo pone con default auth.uid().
class NewDeal {
  const NewDeal({
    required this.title,
    this.description,
    required this.originalPrice,
    required this.dealPrice,
    required this.discountPercent,
    this.dealUrl,
    required this.expiresAt,
    required this.storeId,
    required this.categoryId,
  });

  final String title;
  final String? description;
  final double originalPrice;
  final double dealPrice;
  final double discountPercent;
  final String? dealUrl;
  final DateTime expiresAt;
  final String storeId;
  final String categoryId;

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'original_price': originalPrice,
    'deal_price': dealPrice,
    'discount_percent': discountPercent,
    'deal_url': dealUrl,
    'expires_at': expiresAt.toUtc().toIso8601String(),
    'store_id': storeId,
    'category_id': categoryId,
  };
}
