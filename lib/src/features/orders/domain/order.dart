enum OrderStatus { placed, paid, shipped, delivered, cancelled }

class Order {
  final String id;
  final DateTime createdAt;
  final double total;
  final OrderStatus status;
  final List<OrderLine> lines;

  const Order({
    required this.id,
    required this.createdAt,
    required this.total,
    required this.status,
    required this.lines,
  });
}

class OrderLine {
  final String productId;
  final int quantity;
  final double unitPrice;

  const OrderLine({
    required this.productId,
    required this.quantity,
    required this.unitPrice,
  });
}

