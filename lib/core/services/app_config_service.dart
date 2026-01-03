import 'package:supabase_flutter/supabase_flutter.dart';

class AppConfigService {
  final SupabaseClient _supabase;

  AppConfigService(this._supabase);

  Future<Map<String, dynamic>> getBrandingConfig() async {
    try {
      final response = await _supabase
          .from('app_config')
          .select()
          .inFilter('key', [
            'logo_url',
            'company_name',
            'primary_color',
            'secondary_color',
          ])
          .withConverter((data) {
            final Map<String, dynamic> config = {};
            for (var item in data) {
              config[item['key'] as String] = item['value'];
            }
            return config;
          });

      return response;
    } catch (e) {
      // Fallback or rethrow
      return {};
    }
  }

  Future<String?> getLogoUrl() async {
    try {
      final response = await _supabase
          .from('app_config')
          .select('value')
          .eq('key', 'logo_url')
          .maybeSingle();

      return response?['value'] as String?;
    } catch (e) {
      return null;
    }
  }

  Future<String> getCompanyName() async {
    try {
      final response = await _supabase
          .from('app_config')
          .select('value')
          .eq('key', 'company_name')
          .maybeSingle();

      return response?['value'] as String? ?? 'Sygma Facture';
    } catch (e) {
      return 'Sygma Facture';
    }
  }
}
