class Deal {
  const Deal({
    required this.id,
    required this.title,
    this.description,
    this.dealUrl,
    required this.originalPrice,
    required this.dealPrice,
    required this.discountPercent,
    required this.expiresAt,
    required this.createdAt,
    required this.status,
    required this.storeId,
    required this.categoryId,
    required this.userId,
    this.storeName,
    this.categoryName,
  });

  final String id;
  final String title;
  final String? description;
  final String? dealUrl;
  final double originalPrice;
  final double dealPrice;
  final double discountPercent;
  final DateTime expiresAt;
  final DateTime createdAt;

  /// 'active' o 'expired'
  final String status;
  final String storeId;
  final String categoryId;
  final String userId;

  /// Vienen del join con stores y categories.
  final String? storeName;
  final String? categoryName;
}
