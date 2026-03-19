import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/presentation/catalog_providers.dart';
import '../../orders/presentation/orders_controller.dart';
import '../../payments/presentation/payment_sheet.dart';
import '../domain/cart_item.dart';
import 'cart_controller.dart';

class CartPage extends ConsumerWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartControllerProvider);
    final productsAsync = ref.watch(productListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (products) {
          final productById = {for (final p in products) p.id: p};
          final resolved = cart.where((c) => productById.containsKey(c.productId)).toList();
          final total = resolved.fold<double>(
            0,
            (sum, c) => sum + productById[c.productId]!.price * c.quantity,
          );

          if (resolved.isEmpty) {
            return const Center(child: Text('Your cart is empty.'));
          }

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: resolved.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final item = resolved[i];
                    final p = productById[item.productId]!;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.title, style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 4),
                                  Text('₹${p.price.toStringAsFixed(0)}'),
                                ],
                              ),
                            ),
                            _QtyStepper(
                              item: item,
                              onChanged: (qty) =>
                                  ref.read(cartControllerProvider.notifier).setQty(item.productId, qty),
                            ),
                            IconButton(
                              tooltip: 'Remove',
                              onPressed: () => ref.read(cartControllerProvider.notifier).remove(item.productId),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const Text('Total', style: TextStyle(fontWeight: FontWeight.w600)),
                              const Spacer(),
                              Text('₹${total.toStringAsFixed(0)}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: () async {
                              final ok = await showModalBottomSheet<bool>(
                                context: context,
                                showDragHandle: true,
                                isScrollControlled: true,
                                builder: (_) => PaymentSheet(amount: total),
                              );
                              if (ok != true) return;
                              ref.read(ordersControllerProvider.notifier).addOrder(
                                    cart: resolved,
                                    products: products,
                                    total: total,
                                  );
                              ref.read(cartControllerProvider.notifier).clear();
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Order placed successfully')),
                                );
                              }
                            },
                            child: const Text('Checkout'),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Coupon/discount + real payment gateway wiring lives in `features/payments/` (pluggable).',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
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

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.item, required this.onChanged});
  final CartItem item;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: () => onChanged(item.quantity - 1),
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '${item.quantity}',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          onPressed: () => onChanged(item.quantity + 1),
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

