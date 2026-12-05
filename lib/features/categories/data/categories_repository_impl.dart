import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/features/categories/data/categories_remote_service.dart';
import 'package:dealhunter/features/categories/data/category_model.dart';
import 'package:dealhunter/features/categories/domain/categories_repository.dart';
import 'package:dealhunter/features/categories/domain/category.dart';

class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl(this.service);

  final CategoriesRemoteService service;

  @override
  Future<List<Category>> getCategories() async {
    try {
      final rows = await service.fetchCategories();
      return rows.map(CategoryModel.fromJson).toList();
    } catch (error) {
      throw mapError(error);
    }
  }
}
