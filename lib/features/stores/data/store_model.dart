import 'package:dealhunter/features/stores/domain/store.dart';

class StoreModel extends Store {
  const StoreModel({
    required super.id,
    required super.name,
    required super.type,
    super.addressOrUrl,
    super.logoUrl,
  });

  factory StoreModel.fromJson(Map<String, dynamic> json) {
    return StoreModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      addressOrUrl: json['address_or_url'] as String?,
      logoUrl: json['logo_url'] as String?,
    );
  }
}
