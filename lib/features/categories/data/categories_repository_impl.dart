import 'package:dealhunter/features/categories/data/categories_remote_service.dart';
import 'package:dealhunter/features/categories/domain/categories_repository.dart';
import 'package:dealhunter/features/categories/domain/category.dart';

/// Todo(Manuel): implementar usando mapError de core/error.
class CategoriesRepositoryImpl implements CategoriesRepository {
  const CategoriesRepositoryImpl(this.service);

  final CategoriesRemoteService service;

  @override
  Future<List<Category>> getCategories() => throw UnimplementedError();
}
