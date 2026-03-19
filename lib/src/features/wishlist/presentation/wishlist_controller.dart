import 'package:flutter_riverpod/flutter_riverpod.dart';

final wishlistControllerProvider =
    NotifierProvider<WishlistController, Set<String>>(WishlistController.new);

class WishlistController extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  void toggle(String productId) {
    final next = Set<String>.from(state);
    if (!next.add(productId)) next.remove(productId);
    state = next;
  }

  void clear() => state = <String>{};
}

