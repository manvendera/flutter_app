import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/auth/session_providers.dart';
import '../../catalog/domain/product.dart';
import '../../catalog/presentation/catalog_providers.dart';

class SellerDashboardPage extends ConsumerWidget {
  const SellerDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productListProvider);
    final client = ref.watch(supabaseClientProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Seller Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              if (client == null) {
                await ref.read(demoAuthControllerProvider.notifier).signOut();
              } else {
                await client.auth.signOut();
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await showDialog<Product?>(
            context: context,
            builder: (_) => const _ProductEditorDialog(),
          );
          if (created != null) {
            await ref.read(productRepositoryProvider).upsert(created);
            ref.invalidate(productListProvider);
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final p = items[i];
              return Card(
                child: ListTile(
                  title: Text(p.title),
                  subtitle: Text('₹${p.price.toStringAsFixed(0)} • Stock: ${p.stock} • ${p.category}'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        tooltip: 'Edit',
                        onPressed: () async {
                          final updated = await showDialog<Product?>(
                            context: context,
                            builder: (_) => _ProductEditorDialog(existing: p),
                          );
                          if (updated != null) {
                            await ref.read(productRepositoryProvider).upsert(updated);
                            ref.invalidate(productListProvider);
                          }
                        },
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Delete',
                        onPressed: () async {
                          await ref.read(productRepositoryProvider).delete(p.id);
                          ref.invalidate(productListProvider);
                        },
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProductEditorDialog extends StatefulWidget {
  const _ProductEditorDialog({this.existing});
  final Product? existing;

  @override
  State<_ProductEditorDialog> createState() => _ProductEditorDialogState();
}

class _ProductEditorDialogState extends State<_ProductEditorDialog> {
  final _uuid = const Uuid();
  late final _title = TextEditingController(text: widget.existing?.title ?? '');
  late final _category = TextEditingController(text: widget.existing?.category ?? 'Electronics');
  late final _price = TextEditingController(
    text: widget.existing == null ? '999' : widget.existing!.price.toStringAsFixed(0),
  );
  late final _stock = TextEditingController(
    text: widget.existing == null ? '10' : widget.existing!.stock.toString(),
  );
  late final _desc = TextEditingController(text: widget.existing?.description ?? '');
  late final _image = TextEditingController(
    text: widget.existing?.imageUrls.firstOrNull ?? 'https://picsum.photos/seed/new/800/600',
  );

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _price.dispose();
    _stock.dispose();
    _desc.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add product' : 'Edit product'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 8),
              TextField(controller: _category, decoration: const InputDecoration(labelText: 'Category')),
              const SizedBox(height: 8),
              TextField(
                controller: _price,
                decoration: const InputDecoration(labelText: 'Price (INR)'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _stock,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _image,
                decoration: const InputDecoration(labelText: 'Image URL'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _desc,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 4,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () {
            final price = double.tryParse(_price.text.trim()) ?? 0;
            final stock = int.tryParse(_stock.text.trim()) ?? 0;
            final p = Product(
              id: widget.existing?.id ?? _uuid.v4(),
              title: _title.text.trim(),
              description: _desc.text.trim(),
              category: _category.text.trim(),
              price: price,
              imageUrls: [_image.text.trim()],
              rating: widget.existing?.rating ?? 0,
              ratingCount: widget.existing?.ratingCount ?? 0,
              stock: stock,
              sellerId: widget.existing?.sellerId ?? 'seller-demo',
            );
            Navigator.pop(context, p);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

