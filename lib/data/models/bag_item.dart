import 'product.dart';

class BagItem {
  const BagItem({
    required this.product,
    required this.size,
    required this.colorName,
    required this.colorHex,
    this.quantity = 1,
  });

  final Product product;
  final String size;
  final String colorName;
  final int colorHex;
  final int quantity;

  double get lineTotal => product.pricePkr * quantity;

  String get key => '${product.id}_${size}_$colorName';

  BagItem copyWith({int? quantity}) {
    return BagItem(
      product: product,
      size: size,
      colorName: colorName,
      colorHex: colorHex,
      quantity: quantity ?? this.quantity,
    );
  }
}
