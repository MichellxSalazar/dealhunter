import 'package:flutter/foundation.dart';

import 'package:dealhunter/core/state/view_state.dart';
import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';

/// Todo(Ronnie): implementar los 4 estados.
class DealDetailViewModel extends ChangeNotifier {
  DealDetailViewModel(this.repository);

  final DealsRepository repository;

  ViewState state = ViewState.loading;
  Deal? deal;
  String? errorMessage;

  Future<void> load(String id) async {
    state = ViewState.empty;
    notifyListeners();
  }
}
