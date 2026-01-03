import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sygma_invoice_app/features/profile/models/company_profile.dart';
import 'package:uuid/uuid.dart';

final companyProfileRepositoryProvider = Provider<CompanyProfileRepository>(
  (ref) => CompanyProfileRepository(),
);

final companyProfileProvider = FutureProvider<CompanyProfile?>((ref) async {
  final repo = ref.watch(companyProfileRepositoryProvider);
  return repo.getCompanyProfile();
});

class CompanyProfileRepository {
  final _supabase = Supabase.instance.client;

  Future<CompanyProfile?> getCompanyProfile() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return null;

      final response = await _supabase
          .from('company_profiles')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (response == null) return null;

      return CompanyProfile.fromJson(response);
    } catch (e) {
      throw Exception('Failed to load company profile: $e');
    }
  }

  Future<CompanyProfile> createCompanyProfile(CompanyProfile profile) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Check if profile already exists to avoid duplicates
      final existingResponse = await _supabase
          .from('company_profiles')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (existingResponse != null) {
        // Profile exists, update it instead
        // We preserve the existing ID and created_at
        final existingProfile = CompanyProfile.fromJson(existingResponse);
        final updatedProfile = profile.copyWith(
          id: existingProfile.id,
          createdAt: existingProfile.createdAt,
          updatedAt: DateTime.now(),
        );
        return updateCompanyProfile(updatedProfile);
      }

      final profileData = profile.toJson();
      profileData['id'] = const Uuid().v4();
      profileData['user_id'] = user.id;
      profileData['created_at'] = DateTime.now().toIso8601String();
      profileData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('company_profiles')
          .insert(profileData)
          .select()
          .single();

      return CompanyProfile.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create company profile: $e');
    }
  }

  Future<CompanyProfile> updateCompanyProfile(CompanyProfile profile) async {
    try {
      final profileData = profile.toJson();
      profileData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('company_profiles')
          .update(profileData)
          .eq('id', profile.id)
          .select()
          .single();

      return CompanyProfile.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update company profile: $e');
    }
  }

  Future<void> deleteCompanyProfile(String id) async {
    try {
      await _supabase.from('company_profiles').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete company profile: $e');
    }
  }

  Future<String> incrementInvoiceNumber() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final profile = await getCompanyProfile();
      if (profile == null) {
        throw Exception('Company profile not found');
      }

      final newNumber = (profile.lastInvoiceNumber ?? 0) + 1;
      final prefix = profile.invoicePrefix ?? 'FACT';

      // Update the last invoice number
      await _supabase
          .from('company_profiles')
          .update({
            'last_invoice_number': newNumber,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', profile.id);

      // Return formatted invoice number
      return '$prefix-${newNumber.toString().padLeft(5, '0')}';
    } catch (e) {
      throw Exception('Failed to generate invoice number: $e');
    }
  }

  Future<String?> uploadLogo(String filePath, Uint8List fileBytes) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final fileName =
          'logo_${user.id}_${DateTime.now().millisecondsSinceEpoch}.png';

      await _supabase.storage
          .from('company-logos')
          .uploadBinary(
            fileName,
            fileBytes,
            fileOptions: const FileOptions(
              contentType: 'image/png',
              upsert: true,
            ),
          );

      final url = _supabase.storage
          .from('company-logos')
          .getPublicUrl(fileName);

      return url;
    } catch (e) {
      throw Exception('Failed to upload logo: $e');
    }
  }
}
