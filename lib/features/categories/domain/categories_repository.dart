import 'package:dealhunter/features/categories/domain/category.dart';

abstract class CategoriesRepository {
  Future<List<Category>> getCategories();
}
