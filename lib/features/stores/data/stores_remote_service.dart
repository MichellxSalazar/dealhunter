import 'package:supabase_flutter/supabase_flutter.dart';

class StoresRemoteService {
  const StoresRemoteService(this.client);

  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> fetchStores() async {
    return client.from('stores').select().order('name', ascending: true);
  }
}
