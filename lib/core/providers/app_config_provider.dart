import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/app_config_service.dart';

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final appConfigServiceProvider = Provider<AppConfigService>((ref) {
  return AppConfigService(ref.watch(supabaseClientProvider));
});

final logoUrlProvider = FutureProvider<String?>((ref) async {
  final service = ref.watch(appConfigServiceProvider);
  return service.getLogoUrl();
});

final companyNameProvider = FutureProvider<String>((ref) async {
  final service = ref.watch(appConfigServiceProvider);
  return service.getCompanyName();
});
