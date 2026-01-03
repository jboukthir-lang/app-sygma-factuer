import 'package:supabase_flutter/supabase_flutter.dart';

class SubscriptionRepository {
  final SupabaseClient _supabase;

  SubscriptionRepository(this._supabase);

  Future<Map<String, dynamic>?> getSubscription(String userId) async {
    try {
      final response = await _supabase
          .from('subscriptions')
          .select('*, subscription_plans(*)')
          .eq('user_id', userId)
          .eq('status', 'active')
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getPlans() async {
    final response = await _supabase
        .from('subscription_plans')
        .select()
        .order('price_monthly');
    return List<Map<String, dynamic>>.from(response);
  }
}
