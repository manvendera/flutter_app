import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/cart_item.dart';

final cartControllerProvider =
    NotifierProvider<CartController, List<CartItem>>(CartController.new);

class CartController extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => const [];

  void add(String productId) {
    final idx = state.indexWhere((e) => e.productId == productId);
    if (idx == -1) {
      state = [...state, CartItem(productId: productId, quantity: 1)];
    } else {
      final item = state[idx];
      state = [
        ...state.sublist(0, idx),
        item.copyWith(quantity: item.quantity + 1),
        ...state.sublist(idx + 1),
      ];
    }
  }

  void remove(String productId) {
    state = state.where((e) => e.productId != productId).toList(growable: false);
  }

  void setQty(String productId, int qty) {
    if (qty <= 0) return remove(productId);
    final idx = state.indexWhere((e) => e.productId == productId);
    if (idx == -1) return;
    final item = state[idx];
    state = [
      ...state.sublist(0, idx),
      item.copyWith(quantity: qty),
      ...state.sublist(idx + 1),
    ];
  }

  void clear() => state = const [];
}

