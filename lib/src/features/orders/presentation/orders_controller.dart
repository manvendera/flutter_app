import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../cart/domain/cart_item.dart';
import '../../catalog/domain/product.dart';
import '../domain/order.dart';

final ordersControllerProvider =
    NotifierProvider<OrdersController, List<Order>>(OrdersController.new);

class OrdersController extends Notifier<List<Order>> {
  final _uuid = const Uuid();

  @override
  List<Order> build() => const [];

  void addOrder({
    required List<CartItem> cart,
    required List<Product> products,
    required double total,
    OrderStatus status = OrderStatus.placed,
  }) {
    final productById = {for (final p in products) p.id: p};
    final lines = cart
        .map((c) {
          final p = productById[c.productId]!;
          return OrderLine(productId: p.id, quantity: c.quantity, unitPrice: p.price);
        })
        .toList(growable: false);

    final order = Order(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
      total: total,
      status: status,
      lines: lines,
    );
    state = [order, ...state];
  }
}

