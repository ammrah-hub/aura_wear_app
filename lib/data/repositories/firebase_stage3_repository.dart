import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/bag_item.dart';
import '../models/custom_request.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'local_stage2_repository.dart';

class FirebaseStage3Repository extends LocalStage2Repository {
  FirebaseStage3Repository() {
    _listenToFirestore();
  }

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  VoidCallback? onDataChanged;

  void _listenToFirestore() {
    try {
      // 1. Live stream of Admin uploaded products
      _db
          .collection('products')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((prodSnap) {
        for (final doc in prodSnap.docs) {
          final d = doc.data();
          final now = DateTime.now();
          final loadedProduct = Product(
            id: doc.id,
            name: d['name'] ?? '',
            category: d['category'] ?? 'Unstitched',
            pricePkr: (d['pricePkr'] ?? 0).toDouble(),
            fabric: d['fabric'] ?? 'Pure Silk',
            embroidery: d['embroidery'] ?? '',
            description: d['description'] ?? '',
            imageUrls: List<String>.from(d['imageUrls'] ?? []),
            sizes: List<String>.from(
              d['sizes'] ?? const ['Unstitched', 'Custom Stitching'],
            ),
            colors: (List<String>.from(d['colorNames'] ?? ['Signature']))
                .map((c) => ProductColorOption(name: c, hexValue: 0xFF9E111E))
                .toList(),
            stock: (d['stock'] ?? 10) as int,
            createdAt: now,
            updatedAt: now,
          );

          final idx = products.indexWhere((p) => p.id == doc.id);
          if (idx != -1) {
            products[idx] = loadedProduct;
          } else {
            products.insert(0, loadedProduct);
          }
        }
        onDataChanged?.call();
      });

      // 2. Live stream of ALL customer & guest orders
      _db
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen((orderSnap) {
        for (final doc in orderSnap.docs) {
          final d = doc.data();
          final statusIdx = ((d['statusIndex'] ?? 0) as int)
              .clamp(0, OrderStatus.values.length - 1);
          final status = OrderStatus.values[statusIdx];
          final now = DateTime.now();

          final loadedOrder = AuraOrder(
            id: doc.id,
            orderNumber: d['orderNumber'] ?? doc.id.toUpperCase(),
            customerId: d['customerEmail'] ?? 'guest',
            customerName: d['customerName'] ?? 'Guest Customer',
            customerPhone: d['customerPhone'] ?? '',
            customerEmail: d['customerEmail'] ?? '',
            deliveryAddress: d['deliveryAddress'] ?? '',
            city: d['city'] ?? 'Islamabad',
            postalCode: d['postalCode'] ?? '44000',
            deliveryMethod: DeliveryMethod.standard,
            deliveryFee: 0,
            items: const <OrderItem>[],
            totalPkr: (d['totalPkr'] ?? 0).toDouble(),
            status: status,
            createdAt: now,
            updatedAt: now,
          );

          final idx = orders.indexWhere((o) => o.id == doc.id);
          if (idx != -1) {
            orders[idx] = loadedOrder;
          } else {
            orders.insert(0, loadedOrder);
          }
        }
        onDataChanged?.call();
      });
    } catch (_) {}
  }

  @override
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final user = await super.signUpCustomer(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
    await _db.collection('users').doc(email.toLowerCase()).set({
      'uid': user.uid,
      'name': name,
      'email': email.toLowerCase(),
      'phone': phone,
      'password': password,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    });
    return user;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await super.signIn(email: email, password: password);
    } catch (_) {
      final snap = await _db.collection('users').doc(email.toLowerCase()).get();
      if (snap.exists && snap.data()?['password'] == password) {
        final d = snap.data()!;
        return await super.signUpCustomer(
          name: d['name'] ?? 'Customer',
          email: email,
          phone: d['phone'] ?? '',
          password: password,
        );
      }
      rethrow;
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
      'colorNames': product.colors.map((c) => c.name).toList(),
      'stock': product.stock,
      'createdAt': FieldValue.serverTimestamp(),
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
      'orderNumber': order.orderNumber,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'customerEmail': customerEmail,
      'deliveryAddress': deliveryAddress,
      'city': city,
      'postalCode': postalCode,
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

  @override
  Future<CustomRequest> submitCustomRequest({
    required String outfitType,
    required String fabric,
    required String neckline,
    required String sleeveStyle,
    required String embroidery,
    required String colorName,
    required int colorHex,
    required BodyMeasurements measurements,
    required String referenceImageUrl,
    required String instructions,
  }) async {
    final req = await super.submitCustomRequest(
      outfitType: outfitType,
      fabric: fabric,
      neckline: neckline,
      sleeveStyle: sleeveStyle,
      embroidery: embroidery,
      colorName: colorName,
      colorHex: colorHex,
      measurements: measurements,
      referenceImageUrl: referenceImageUrl,
      instructions: instructions,
    );
    await _db.collection('custom_stitching_requests').doc(req.id).set({
      'id': req.id,
      'customerName': currentUser?.name ?? 'Guest Customer',
      'outfitType': outfitType,
      'fabric': fabric,
      'colorName': colorName,
      'instructions': instructions,
      'stage': req.stage.name,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return req;
  }

  @override
  Future<void> adjustProductStock(String productId, int delta) async {
    await super.adjustProductStock(productId, delta);
    final idx = products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      await _db.collection('products').doc(productId).set({
        'stock': products[idx].stock,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
  }



}
