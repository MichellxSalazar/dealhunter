import 'package:flutter/foundation.dart' hide Category;

import 'package:dealhunter/core/error/error_mapper.dart';
import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/categories/domain/categories_repository.dart';
import 'package:dealhunter/features/categories/domain/category.dart';

class CategoriesViewModel extends ChangeNotifier {
  CategoriesViewModel(this.repository);

  final CategoriesRepository repository;

  ViewState state = ViewState.loading;
  List<Category> categories = [];
  String? errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  Future<void> loadCategories() async {
    if (isLoading) return;

    _isLoading = true;
    state = ViewState.loading;
    errorMessage = null;
    notifyListeners();

    try {
      categories = await repository.getCategories();
      state = categories.isEmpty ? ViewState.empty : ViewState.data;
    } catch (error) {
      categories = [];
      errorMessage = mapError(error).message;
      state = ViewState.error;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
