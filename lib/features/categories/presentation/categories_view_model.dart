import 'package:flutter/foundation.dart' hide Category;

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/categories/domain/category.dart';
import 'package:dealhunter/features/categories/domain/categories_repository.dart';

/// Todo(Manuel): implementar los 4 estados (loading, data, empty, error).
class CategoriesViewModel extends ChangeNotifier {
  CategoriesViewModel(this.repository);

  final CategoriesRepository repository;

  ViewState state = ViewState.loading;
  List<Category> categories = [];
  String? errorMessage;

  /// STUB: sirve tambien para Reintentar.
  Future<void> loadCategories() async {
    state = ViewState.empty;
    notifyListeners();
  }
}
