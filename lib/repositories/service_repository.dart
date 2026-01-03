import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/services/models/service.dart';

class ServiceRepository {
  final SupabaseClient _supabase;

  ServiceRepository(this._supabase);

  Future<List<Service>> getServices(String userId) async {
    final response = await _supabase
        .from('products')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Service.fromJson(e)).toList();
  }

  Future<Service> createService(Service service) async {
    final data = service.toJson();
    if (service.id.isEmpty) {
      data.remove('id');
    }
    final response = await _supabase
        .from('products')
        .insert(data)
        .select()
        .single();
    return Service.fromJson(response);
  }

  Future<void> deleteService(String serviceId) async {
    await _supabase.from('products').delete().eq('id', serviceId);
  }
}
