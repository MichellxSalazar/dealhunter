import 'package:dealhunter/features/categories/domain/category.dart';

class CategoryModel extends Category {
  const CategoryModel({required super.id, required super.name, super.icon});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      icon: json['icon'] as String?,
    );
  }
}
