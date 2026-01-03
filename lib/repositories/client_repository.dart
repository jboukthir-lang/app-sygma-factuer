import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/clients/models/client.dart';

class ClientRepository {
  final SupabaseClient _supabase;

  ClientRepository(this._supabase);

  Future<List<Client>> getClients(String userId) async {
    final response = await _supabase
        .from('clients')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Client.fromJson(e)).toList();
  }

  Future<Client> createClient(Client client) async {
    final data = client.toJson();
    if (client.id.isEmpty) {
      data.remove('id');
    }
    final response = await _supabase
        .from('clients')
        .insert(data)
        .select()
        .single();
    return Client.fromJson(response);
  }

  Future<Client> updateClient(Client client) async {
    final response = await _supabase
        .from('clients')
        .update(client.toJson())
        .eq('id', client.id)
        .select()
        .single();
    return Client.fromJson(response);
  }

  Future<void> deleteClient(String clientId) async {
    await _supabase.from('clients').delete().eq('id', clientId);
  }
}
