class Product {
  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final List<String> imageUrls;
  final double rating;
  final int ratingCount;
  final int stock;
  final String sellerId;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.imageUrls,
    required this.rating,
    required this.ratingCount,
    required this.stock,
    required this.sellerId,
  });
}

