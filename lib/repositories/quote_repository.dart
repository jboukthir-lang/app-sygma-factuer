import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sygma_invoice_app/features/quotes/models/quote.dart';
import 'package:uuid/uuid.dart';

final quoteRepositoryProvider = Provider<QuoteRepository>(
  (ref) => QuoteRepository(),
);

final quotesProvider = StreamProvider<List<Quote>>((ref) {
  final repo = ref.watch(quoteRepositoryProvider);
  return repo.getQuotesStream();
});

class QuoteRepository {
  final _supabase = Supabase.instance.client;

  Stream<List<Quote>> getQuotesStream() {
    final user = _supabase.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _supabase
        .from('quotes')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => Quote.fromJson(json)).toList());
  }

  Future<List<Quote>> getQuotes() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('quotes')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return (response as List).map((json) => Quote.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load quotes: $e');
    }
  }

  Future<Quote> createQuote(Quote quote) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final quoteData = quote.toJson();
      quoteData['id'] = const Uuid().v4();
      quoteData['user_id'] = user.id;
      quoteData['created_at'] = DateTime.now().toIso8601String();
      quoteData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('quotes')
          .insert(quoteData)
          .select()
          .single();

      return Quote.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create quote: $e');
    }
  }

  Future<Quote> updateQuote(Quote quote) async {
    try {
      final quoteData = quote.toJson();
      quoteData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('quotes')
          .update(quoteData)
          .eq('id', quote.id)
          .select()
          .single();

      return Quote.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update quote: $e');
    }
  }

  Future<void> deleteQuote(String id) async {
    try {
      await _supabase.from('quotes').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete quote: $e');
    }
  }

  Future<String> generateQuoteNumber() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      // Get the latest quote number
      final response = await _supabase
          .from('quotes')
          .select('quote_number')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(1);

      int nextNumber = 1;
      if (response.isNotEmpty) {
        final lastNumber = response[0]['quote_number'] as String;
        // Extract number from format "DEV-00001"
        final parts = lastNumber.split('-');
        if (parts.length == 2) {
          nextNumber = (int.tryParse(parts[1]) ?? 0) + 1;
        }
      }

      return 'DEV-${nextNumber.toString().padLeft(5, '0')}';
    } catch (e) {
      // Fallback to timestamp-based number
      return 'DEV-${DateTime.now().millisecondsSinceEpoch}';
    }
  }

  Future<void> markAsExpired(String id) async {
    try {
      await _supabase
          .from('quotes')
          .update({
            'status': 'expired',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to mark quote as expired: $e');
    }
  }

  Future<void> markAsAccepted(String id) async {
    try {
      await _supabase
          .from('quotes')
          .update({
            'status': 'accepted',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to mark quote as accepted: $e');
    }
  }

  Future<void> markAsRejected(String id) async {
    try {
      await _supabase
          .from('quotes')
          .update({
            'status': 'rejected',
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to mark quote as rejected: $e');
    }
  }

  Future<void> linkToInvoice(String quoteId, String invoiceId) async {
    try {
      await _supabase
          .from('quotes')
          .update({
            'converted_to_invoice_id': invoiceId,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', quoteId);
    } catch (e) {
      throw Exception('Failed to link quote to invoice: $e');
    }
  }
}
