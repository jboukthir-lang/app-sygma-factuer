import 'package:supabase_flutter/supabase_flutter.dart';
import '../features/invoice/models/invoice.dart';

class InvoiceRepository {
  final SupabaseClient _supabase;

  InvoiceRepository(this._supabase);

  Future<List<Invoice>> getInvoices(String userId) async {
    final response = await _supabase
        .from('invoices')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((e) => Invoice.fromJson(e)).toList();
  }

  Future<Invoice> createInvoice(Invoice invoice) async {
    final response = await _supabase
        .from('invoices')
        .insert(invoice.toJson())
        .select()
        .single();
    return Invoice.fromJson(response);
  }

  Future<Invoice> updateInvoice(Invoice invoice) async {
    final response = await _supabase
        .from('invoices')
        .update(invoice.toJson())
        .eq('id', invoice.id)
        .select()
        .single();
    return Invoice.fromJson(response);
  }

  Future<void> deleteInvoice(String invoiceId) async {
    await _supabase.from('invoices').delete().eq('id', invoiceId);
  }
}
