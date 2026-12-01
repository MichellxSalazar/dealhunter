import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';

/// Todo(Jandry): implementar los 4 estados.
class MyDealsViewModel extends ChangeNotifier {
  MyDealsViewModel(this.repository);

  final DealsRepository repository;

  ViewState state = ViewState.loading;
  List<Deal> deals = [];
  String? errorMessage;

  Future<void> load(String userId) async {
    state = ViewState.empty;
    notifyListeners();
  }
}
