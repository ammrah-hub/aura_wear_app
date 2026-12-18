import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/bag_item.dart';
import '../models/custom_request.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'local_stage2_repository.dart';

/// Connects your existing Aura Wear app to Cloud Firestore so all
/// Admin uploads, deletes, customer orders, and stitching statuses persist live.
class FirebaseStage3Repository extends LocalStage2Repository {
  FirebaseStage3Repository() {
    _syncFromFirestore();
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> _syncFromFirestore() async {
    try {
      // Load saved products from Firestore
      final prodSnap = await _db.collection('products').get();
      if (prodSnap.docs.isNotEmpty) {
        products.clear();
        for (final doc in prodSnap.docs) {
          final d = doc.data();
          final now = DateTime.now();
          products.add(
            Product(
              id: doc.id,
              name: d['name'] ?? '',
              category: d['category'] ?? 'Unstitched',
              pricePkr: (d['pricePkr'] ?? 0).toDouble(),
              fabric: d['fabric'] ?? 'Pure Silk',
              embroidery: d['embroidery'] ?? '',
              description: d['description'] ?? '',
              imageUrls: List<String>.from(d['imageUrls'] ?? []),
              sizes: List<String>.from(d['sizes'] ?? ['Unstitched']),
              colors: const [
                ProductColorOption(name: 'Royal Crimson', hexValue: 0xFFB11226),
              ],
              stock: d['stock'] ?? 10,
              createdAt: now,
              updatedAt: now,
            ),
          );
        }
      }

      // Load saved order statuses from Firestore
      final orderSnap = await _db.collection('orders').get();
      for (final doc in orderSnap.docs) {
        final d = doc.data();
        final idx = orders.indexWhere((o) => o.id == doc.id);
        if (idx != -1 && d['statusIndex'] != null) {
          final statusIdx =
              (d['statusIndex'] as int).clamp(0, OrderStatus.values.length - 1);
          await super.updateOrderStatus(doc.id, OrderStatus.values[statusIdx]);
        }
      }
    } catch (_) {
      // Falls back smoothly to local seeded data if offline
    }
  }

  @override
  Future<void> saveProduct(Product product, {bool isNew = false}) async {
    await super.saveProduct(product, isNew: isNew);
    await _db.collection('products').doc(product.id).set({
      'name': product.name,
      'category': product.category,
      'pricePkr': product.pricePkr,
      'fabric': product.fabric,
      'embroidery': product.embroidery,
      'description': product.description,
      'imageUrls': product.imageUrls,
      'sizes': product.sizes,
      'stock': product.stock,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await super.deleteProduct(productId);
    await _db.collection('products').doc(productId).delete();
  }

  @override
  Future<AuraOrder> placeOrder({
    required List<BagItem> items,
    required String customerName,
    required String customerPhone,
    required String customerEmail,
    required String deliveryAddress,
    required String city,
    required String postalCode,
    required DeliveryMethod deliveryMethod,
    required double discountAmount,
  }) async {
    final order = await super.placeOrder(
      items: items,
      customerName: customerName,
      customerPhone: customerPhone,
      customerEmail: customerEmail,
      deliveryAddress: deliveryAddress,
      city: city,
      postalCode: postalCode,
      deliveryMethod: deliveryMethod,
      discountAmount: discountAmount,
    );

    await _db.collection('orders').doc(order.id).set({
      'orderId': order.id,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'deliveryAddress': '$deliveryAddress, $city',
      'totalPkr': order.totalPkr,
      'status': order.status.name,
      'statusIndex': order.status.index,
      'items': items
          .map((i) => {
                'productName': i.product.name,
                'selectionAndMeasurements': i.size,
                'color': i.colorName,
                'qty': i.quantity,
                'price': i.product.pricePkr,
              })
          .toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    return order;
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await super.updateOrderStatus(orderId, status);
    await _db.collection('orders').doc(orderId).set({
      'status': status.name,
      'statusIndex': status.index,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> updateCustomRequestStage({
    required String requestId,
    required StitchingStage stage,
    String? tailorNotes,
  }) async {
    await super.updateCustomRequestStage(
      requestId: requestId,
      stage: stage,
      tailorNotes: tailorNotes,
    );
    await _db.collection('custom_stitching_requests').doc(requestId).set({
      'stage': stage.name,
      'tailorNotes': tailorNotes ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
