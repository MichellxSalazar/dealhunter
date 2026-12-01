import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';

class GetActiveDealsUseCase {
  const GetActiveDealsUseCase(this.repository);

  final DealsRepository repository;

  /// Todo(Ronnie): filtrar status == 'active' y expiresAt posterior a ahora.
  Future<List<Deal>> call() async {
    return repository.getDeals();
  }
}
