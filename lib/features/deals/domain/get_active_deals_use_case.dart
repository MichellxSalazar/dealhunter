import 'package:dealhunter/features/deals/domain/deal.dart';
import 'package:dealhunter/features/deals/domain/deals_repository.dart';

class GetActiveDealsUseCase {
  const GetActiveDealsUseCase(this.repository);

  final DealsRepository repository;

  static const String activeStatus = 'active';

  /// Devuelve solo las ofertas activas cuya fecha de expiracion aun no paso.
  Future<List<Deal>> call() async {
    final deals = await repository.getDeals();
    final now = DateTime.now();
    return deals
        .where(
          (deal) => deal.status == activeStatus && deal.expiresAt.isAfter(now),
        )
        .toList();
  }
}
