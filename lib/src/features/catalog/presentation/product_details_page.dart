import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../cart/presentation/cart_controller.dart';
import '../../wishlist/presentation/wishlist_controller.dart';
import 'catalog_providers.dart';

class ProductDetailsPage extends ConsumerWidget {
  const ProductDetailsPage({super.key, required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productByIdProvider(productId));
    final wishlist = ref.watch(wishlistControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Product')),
      body: product.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (p) {
          if (p == null) return const Center(child: Text('Not found'));
          final isWishlisted = wishlist.contains(p.id);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(imageUrl: p.imageUrls.first, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title, style: Theme.of(context).textTheme.headlineSmall),
                        const SizedBox(height: 6),
                        Text(p.category),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.star, size: 18, color: Colors.amber.shade700),
                            const SizedBox(width: 6),
                            Text('${p.rating} (${p.ratingCount})'),
                            const Spacer(),
                            Text(
                              '₹${p.price.toStringAsFixed(0)}',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: isWishlisted ? 'Remove from wishlist' : 'Add to wishlist',
                    onPressed: () => ref.read(wishlistControllerProvider.notifier).toggle(p.id),
                    icon: Icon(isWishlisted ? Icons.favorite : Icons.favorite_border),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(p.description),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: p.stock <= 0
                          ? null
                          : () {
                              ref.read(cartControllerProvider.notifier).add(p.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Added "${p.title}" to cart')),
                              );
                            },
                      child: const Text('Add to cart'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Reviews', style: TextStyle(fontWeight: FontWeight.w600)),
                      SizedBox(height: 8),
                      Text('Demo: plug reviews/ratings into the repository layer.'),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

