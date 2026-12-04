import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:dealhunter/features/deals/domain/new_deal.dart';

/// Consultas a la tabla deals con el SDK de Supabase. Sin logica de UI.
class DealsRemoteService {
  const DealsRemoteService(this.client);

  final SupabaseClient client;

  static const String _table = 'deals';
  static const String _columns = '*, stores(name), categories(name)';

  Future<List<Map<String, dynamic>>> getDeals() async {
    return client
        .from(_table)
        .select(_columns)
        .order('created_at', ascending: false);
  }

  Future<Map<String, dynamic>?> getDealById(String id) async {
    return client.from(_table).select(_columns).eq('id', id).maybeSingle();
  }

  Future<List<Map<String, dynamic>>> getMyDeals(String userId) async {
    return client
        .from(_table)
        .select(_columns)
        .eq('user_id', userId)
        .order('created_at', ascending: false);
  }

  /// No envia user_id: la base lo pone con auth.uid().
  Future<Map<String, dynamic>> createDeal(NewDeal deal) async {
    return client.from(_table).insert(deal.toJson()).select(_columns).single();
  }

  /// Si la oferta es ajena, la RLS no devuelve fila y retorna null.
  Future<Map<String, dynamic>?> updateDeal(String id, NewDeal deal) async {
    return client
        .from(_table)
        .update(deal.toJson())
        .eq('id', id)
        .select(_columns)
        .maybeSingle();
  }

  Future<void> deleteDeal(String id) async {
    await client.from(_table).delete().eq('id', id);
  }

  Future<void> reportExpired(String id) async {
    await client.rpc('report_expired', params: {'p_deal_id': id});
  }
}
