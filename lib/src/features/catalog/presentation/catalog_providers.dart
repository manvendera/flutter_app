import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dummy_product_repository.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  // Swap with SupabaseProductRepository later.
  return DummyProductRepository();
});

final catalogQueryProvider = StateProvider<String>((ref) => '');
final catalogCategoryProvider = StateProvider<String?>((ref) => null);

final productListProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  final q = ref.watch(catalogQueryProvider);
  final category = ref.watch(catalogCategoryProvider);
  return repo.listProducts(query: q, category: category);
});

final productByIdProvider = FutureProvider.family<Product?, String>((ref, id) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getById(id);
});

