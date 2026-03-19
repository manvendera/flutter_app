import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../catalog/presentation/catalog_providers.dart';
import 'wishlist_controller.dart';

class WishlistPage extends ConsumerWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wishlist = ref.watch(wishlistControllerProvider);
    final productsAsync = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (products) {
          final items = products.where((p) => wishlist.contains(p.id)).toList(growable: false);
          if (items.isEmpty) return const Center(child: Text('No items yet.'));
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final p = items[i];
              return ListTile(
                leading: CircleAvatar(child: Text(p.title.characters.first)),
                title: Text(p.title),
                subtitle: Text('₹${p.price.toStringAsFixed(0)} • ${p.category}'),
                trailing: IconButton(
                  tooltip: 'Remove',
                  onPressed: () => ref.read(wishlistControllerProvider.notifier).toggle(p.id),
                  icon: const Icon(Icons.favorite),
                ),
                onTap: () => context.go('/c/p/${p.id}'),
              );
            },
          );
        },
      ),
    );
  }
}

