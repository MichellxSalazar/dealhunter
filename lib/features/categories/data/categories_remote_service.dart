import 'package:supabase_flutter/supabase_flutter.dart';

class CategoriesRemoteService {
  const CategoriesRemoteService(this.client);

  final SupabaseClient client;

  Future<List<Map<String, dynamic>>> fetchCategories() async {
    return client.from('categories').select().order('name', ascending: true);
  }
}
