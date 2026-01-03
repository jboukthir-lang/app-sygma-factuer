import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sygma_invoice_app/features/products/models/product.dart';
import 'package:uuid/uuid.dart';

final productRepositoryProvider = Provider<ProductRepository>(
  (ref) => ProductRepository(),
);

final productsProvider = StreamProvider<List<Product>>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getProductsStream();
});

class ProductRepository {
  final _supabase = Supabase.instance.client;

  Stream<List<Product>> getProductsStream() {
    final user = _supabase.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _supabase
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('name')
        .map((data) => data.map((json) => Product.fromJson(json)).toList());
  }

  Future<List<Product>> getProducts({bool activeOnly = true}) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      var query = _supabase.from('products').select().eq('user_id', user.id);

      if (activeOnly) {
        query = query.eq('is_active', true);
      }

      final response = await query.order('name');
      return (response as List).map((json) => Product.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Failed to load products: $e');
    }
  }

  Future<Product> createProduct(Product product) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('User not authenticated');

      final productData = product.toJson();
      productData['id'] = const Uuid().v4();
      productData['user_id'] = user.id;
      productData['created_at'] = DateTime.now().toIso8601String();
      productData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('products')
          .insert(productData)
          .select()
          .single();

      return Product.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create product: $e');
    }
  }

  Future<Product> updateProduct(Product product) async {
    try {
      final productData = product.toJson();
      productData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('products')
          .update(productData)
          .eq('id', product.id)
          .select()
          .single();

      return Product.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _supabase.from('products').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete product: $e');
    }
  }

  Future<void> toggleProductStatus(String id, bool isActive) async {
    try {
      await _supabase
          .from('products')
          .update({
            'is_active': isActive,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to toggle product status: $e');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return [];

      final response = await _supabase
          .from('products')
          .select('category')
          .eq('user_id', user.id)
          .not('category', 'is', null);

      final categories = <String>{};
      for (var item in response as List) {
        if (item['category'] != null) {
          categories.add(item['category'] as String);
        }
      }

      return categories.toList()..sort();
    } catch (e) {
      return [];
    }
  }
}
