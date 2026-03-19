import 'product.dart';

abstract interface class ProductRepository {
  Future<List<Product>> listProducts({
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
  });

  Future<Product?> getById(String id);

  // Seller / admin
  Future<void> upsert(Product product);
  Future<void> delete(String id);
}

