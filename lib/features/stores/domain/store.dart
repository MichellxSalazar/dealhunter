class Store {
  const Store({
    required this.id,
    required this.name,
    required this.type,
    this.addressOrUrl,
    this.logoUrl,
  });

  final String id;
  final String name;

  /// 'fisica' o 'digital'
  final String type;
  final String? addressOrUrl;
  final String? logoUrl;
}
