enum ProductStatus {
  published('published', 'Published'),
  draft('draft', 'Draft'),
  soldOut('sold_out', 'Sold Out');

  const ProductStatus(this.value, this.label);
  final String value;
  final String label;

  static ProductStatus fromValue(String? raw) {
    switch (raw) {
      case 'draft':
        return ProductStatus.draft;
      case 'sold_out':
        return ProductStatus.soldOut;
      default:
        return ProductStatus.published;
    }
  }
}

enum ProductAvailability {
  inStock('In Stock'),
  madeToOrder('Made to Order'),
  preOrder('Pre-Order');

  const ProductAvailability(this.label);
  final String label;

  static ProductAvailability fromLabel(String? raw) {
    return ProductAvailability.values.firstWhere(
      (e) => e.label == raw,
      orElse: () => ProductAvailability.inStock,
    );
  }
}

class ProductColorOption {
  const ProductColorOption({required this.name, required this.hexValue});

  final String name;
  final int hexValue;

  Map<String, dynamic> toMap() => {'name': name, 'hexValue': hexValue};

  factory ProductColorOption.fromMap(Map<String, dynamic> map) {
    return ProductColorOption(
      name: map['name'] as String? ?? 'Deep Burgundy',
      hexValue: (map['hexValue'] as num?)?.toInt() ?? 0xFF633C40,
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePkr,
    required this.category,
    required this.fabric,
    required this.embroidery,
    required this.sizes,
    required this.colors,
    required this.stock,
    required this.imageUrls,
    this.isFeatured = false,
    this.status = ProductStatus.published,
    this.availability = ProductAvailability.inStock,
    this.soldCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final double pricePkr;
  final String category;
  final String fabric;
  final String embroidery;
  final List<String> sizes;
  final List<ProductColorOption> colors;
  final int stock;
  final List<String> imageUrls;
  final bool isFeatured;
  final ProductStatus status;
  final ProductAvailability availability;
  final int soldCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isLowStock => stock > 0 && stock <= 3;
  bool get isVisibleToCustomers =>
      status == ProductStatus.published && stock > 0;

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? pricePkr,
    String? category,
    String? fabric,
    String? embroidery,
    List<String>? sizes,
    List<ProductColorOption>? colors,
    int? stock,
    List<String>? imageUrls,
    bool? isFeatured,
    ProductStatus? status,
    ProductAvailability? availability,
    int? soldCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      pricePkr: pricePkr ?? this.pricePkr,
      category: category ?? this.category,
      fabric: fabric ?? this.fabric,
      embroidery: embroidery ?? this.embroidery,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      stock: stock ?? this.stock,
      imageUrls: imageUrls ?? this.imageUrls,
      isFeatured: isFeatured ?? this.isFeatured,
      status: status ?? this.status,
      availability: availability ?? this.availability,
      soldCount: soldCount ?? this.soldCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'pricePkr': pricePkr,
        'category': category,
        'fabric': fabric,
        'embroidery': embroidery,
        'sizes': sizes,
        'colors': colors.map((c) => c.toMap()).toList(),
        'stock': stock,
        'imageUrls': imageUrls,
        'isFeatured': isFeatured,
        'status': status.value,
        'availability': availability.label,
        'soldCount': soldCount,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    final colorsRaw = map['colors'] as List<dynamic>? ?? const [];
    return Product(
      id: id,
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      pricePkr: (map['pricePkr'] as num?)?.toDouble() ?? 0,
      category: map['category'] as String? ?? 'Luxury Formal',
      fabric: map['fabric'] as String? ?? 'Pure Raw Silk',
      embroidery: map['embroidery'] as String? ?? '',
      sizes: List<String>.from(map['sizes'] ?? const ['S', 'M', 'L']),
      colors: colorsRaw
          .whereType<Map<String, dynamic>>()
          .map(ProductColorOption.fromMap)
          .toList(),
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      imageUrls: List<String>.from(map['imageUrls'] ?? const []),
      isFeatured: map['isFeatured'] as bool? ?? false,
      status: ProductStatus.fromValue(map['status'] as String?),
      availability: ProductAvailability.fromLabel(map['availability'] as String?),
      soldCount: (map['soldCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.subtitle,
    this.sortOrder = 0,
  });

  final String id;
  final String name;
  final String subtitle;
  final int sortOrder;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'sortOrder': sortOrder,
      };
}
