import 'dummy_products.dart';
import '../domain/product.dart';
import '../domain/product_repository.dart';

class DummyProductRepository implements ProductRepository {
  final List<Product> _products = List<Product>.from(dummyProducts);

  @override
  Future<Product?> getById(String id) async {
    return _products.where((p) => p.id == id).cast<Product?>().firstOrNull;
  }

  @override
  Future<List<Product>> listProducts({
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    Iterable<Product> items = _products;
    if (query != null && query.trim().isNotEmpty) {
      final q = query.toLowerCase();
      items = items.where(
        (p) => p.title.toLowerCase().contains(q) || p.description.toLowerCase().contains(q),
      );
    }
    if (category != null && category.trim().isNotEmpty) {
      items = items.where((p) => p.category.toLowerCase() == category.toLowerCase());
    }
    if (minPrice != null) items = items.where((p) => p.price >= minPrice);
    if (maxPrice != null) items = items.where((p) => p.price <= maxPrice);
    return items.toList(growable: false);
  }

  @override
  Future<void> delete(String id) async {
    _products.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> upsert(Product product) async {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx == -1) {
      _products.add(product);
    } else {
      _products[idx] = product;
    }
  }
}

extension<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

