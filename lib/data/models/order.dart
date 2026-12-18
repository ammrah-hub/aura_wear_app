enum OrderStatus {
  newOrder('New Order'),
  pending('Pending'),
  confirmed('Confirmed'),
  preparing('Preparing'),
  inStitching('In Stitching'),
  ready('Ready'),
  dispatched('Dispatched'),
  delivered('Delivered'),
  cancelled('Cancelled');

  const OrderStatus(this.label);
  final String label;

  static OrderStatus fromLabel(String? raw) {
    return OrderStatus.values.firstWhere(
      (s) => s.label.toLowerCase() == raw?.toLowerCase().trim(),
      orElse: () => OrderStatus.pending,
    );
  }
}

enum DeliveryMethod {
  standard('Standard Delivery', 'Insured courier • 4–6 business days', 1500),
  express('Express Delivery', 'Priority air dispatch • 1–2 business days', 3200);

  const DeliveryMethod(this.title, this.subtitle, this.feePkr);
  final String title;
  final String subtitle;
  final double feePkr;
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.productName,
    this.imageUrl = '',
    required this.size,
    required this.colorName,
    required this.quantity,
    required this.unitPricePkr,
  });

  final String productId;
  final String productName;
  final String imageUrl;
  final String size;
  final String colorName;
  final int quantity;
  final double unitPricePkr;

  double get lineTotal => unitPricePkr * quantity;

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'productName': productName,
        'imageUrl': imageUrl,
        'size': size,
        'colorName': colorName,
        'quantity': quantity,
        'unitPricePkr': unitPricePkr,
      };

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      productId: map['productId'] as String? ?? '',
      productName: map['productName'] as String? ?? '',
      imageUrl: map['imageUrl'] as String? ?? '',
      size: map['size'] as String? ?? 'M',
      colorName: map['colorName'] as String? ?? 'Deep Burgundy',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      unitPricePkr: (map['unitPricePkr'] as num?)?.toDouble() ?? 0,
    );
  }
}

class OrderTimelineEvent {
  const OrderTimelineEvent({
    required this.title,
    required this.subtitle,
    required this.timestamp,
  });

  final String title;
  final String subtitle;
  final DateTime timestamp;

  Map<String, dynamic> toMap() => {
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toIso8601String(),
      };

  factory OrderTimelineEvent.fromMap(Map<String, dynamic> map) {
    return OrderTimelineEvent(
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class AuraOrder {
  const AuraOrder({
    required this.id,
    required this.orderNumber,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.customerEmail,
    required this.deliveryAddress,
    required this.city,
    required this.postalCode,
    required this.deliveryMethod,
    required this.deliveryFee,
    this.discountAmount = 0,
    required this.totalPkr,
    this.paymentMethod = 'Cash on Delivery',
    required this.items,
    required this.status,
    this.assignedTailorId,
    this.assignedTailorName,
    this.tailorNotes = '',
    this.timeline = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderNumber;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String customerEmail;
  final String deliveryAddress;
  final String city;
  final String postalCode;
  final DeliveryMethod deliveryMethod;
  final double deliveryFee;
  final double discountAmount;
  final double totalPkr;
  final String paymentMethod;
  final List<OrderItem> items;
  final OrderStatus status;
  final String? assignedTailorId;
  final String? assignedTailorName;
  final String tailorNotes;
  final List<OrderTimelineEvent> timeline;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get subtotalPkr => items.fold(0, (s, item) => s + item.lineTotal);
  int get totalPieces => items.fold(0, (s, item) => s + item.quantity);

  AuraOrder copyWith({
    OrderStatus? status,
    String? assignedTailorId,
    String? assignedTailorName,
    String? tailorNotes,
    List<OrderTimelineEvent>? timeline,
    DateTime? updatedAt,
  }) {
    return AuraOrder(
      id: id,
      orderNumber: orderNumber,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      deliveryAddress: deliveryAddress,
      city: city,
      postalCode: postalCode,
      deliveryMethod: deliveryMethod,
      deliveryFee: deliveryFee,
      discountAmount: discountAmount,
      totalPkr: totalPkr,
      paymentMethod: paymentMethod,
      items: items,
      status: status ?? this.status,
      assignedTailorId: assignedTailorId ?? this.assignedTailorId,
      assignedTailorName: assignedTailorName ?? this.assignedTailorName,
      tailorNotes: tailorNotes ?? this.tailorNotes,
      timeline: timeline ?? this.timeline,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
