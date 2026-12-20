import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/app_user.dart';
import '../models/bag_item.dart';
import '../models/custom_request.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'local_stage2_repository.dart';

/// Firestore-backed repository. Everything the app creates (products, orders,
/// custom requests, tailor assignments, stock) is written to Firestore and
/// streamed back, so data survives app restarts and is shared by every role.
class FirebaseStage3Repository extends LocalStage2Repository {
  FirebaseStage3Repository({this.keepSampleProducts = true}) {
    // Built-in sample orders / requests are removed so admin only sees real
    // data. Set keepSampleProducts: false to also hide the 5 sample dresses.
    clearSampleActivity();
    if (!keepSampleProducts) productsStore.clear();
    _listenToFirestore();
  }

  final bool keepSampleProducts;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  VoidCallback? onDataChanged;

  /// Last Firestore error (permission denied, etc.) - handy while debugging.
  String? lastSyncError;

  final Set<String> _remoteProducts = {};
  final Set<String> _remoteOrders = {};
  final Set<String> _remoteRequests = {};

  // ---------------------------------------------------------------- helpers

  T _enum<T extends Enum>(List<T> values, Object? name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  DateTime _date(Object? v, DateTime fallback) {
    if (v is Timestamp) return v.toDate();
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return fallback;
  }

  double _num(Object? v) => v is num ? v.toDouble() : 0.0;

  /// Awaits a Firestore write but never hangs the UI when offline.
  Future<void> _write(Future<void> f) async {
    try {
      await f.timeout(const Duration(seconds: 6));
    } on TimeoutException {
      // Offline: Firestore keeps the write queued and syncs it later.
    } catch (e) {
      lastSyncError = e.toString();
      debugPrint('Firestore write failed: $e');
    }
  }

  void _onStreamError(Object e) {
    lastSyncError = e.toString();
    debugPrint('Firestore listen error: $e');
  }

  // --------------------------------------------------------------- listeners

  void _listenToFirestore() {
    // 1. Products (admin uploads)
    _db.collection('products').snapshots().listen((snap) {
      try {
        final ids = <String>{};
        for (final doc in snap.docs) {
          ids.add(doc.id);
          _applyProduct(doc.id, doc.data());
        }
        productsStore.removeWhere(
          (p) => _remoteProducts.contains(p.id) && !ids.contains(p.id),
        );
        _remoteProducts
          ..clear()
          ..addAll(ids);
        productsStore.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        onDataChanged?.call();
      } catch (e) {
        _onStreamError(e);
      }
    }, onError: _onStreamError);

    // 2. Orders (every customer / guest order)
    _db.collection('orders').snapshots().listen((snap) {
      try {
        final ids = <String>{};
        for (final doc in snap.docs) {
          ids.add(doc.id);
          _applyOrder(doc.id, doc.data());
        }
        ordersStore.removeWhere(
          (o) => _remoteOrders.contains(o.id) && !ids.contains(o.id),
        );
        _remoteOrders
          ..clear()
          ..addAll(ids);
        ordersStore.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        resyncAssignments();
        onDataChanged?.call();
      } catch (e) {
        _onStreamError(e);
      }
    }, onError: _onStreamError);

    // 3. Custom stitching requests
    _db.collection('custom_stitching_requests').snapshots().listen((snap) {
      try {
        final ids = <String>{};
        for (final doc in snap.docs) {
          ids.add(doc.id);
          _applyRequest(doc.id, doc.data());
        }
        requestsStore.removeWhere(
          (r) => _remoteRequests.contains(r.id) && !ids.contains(r.id),
        );
        _remoteRequests
          ..clear()
          ..addAll(ids);
        requestsStore.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        resyncAssignments();
        onDataChanged?.call();
      } catch (e) {
        _onStreamError(e);
      }
    }, onError: _onStreamError);
  }

  // ------------------------------------------------------------- PRODUCTS

  void _applyProduct(String id, Map<String, dynamic> d) {
    final now = DateTime.now();
    final idx = productsStore.indexWhere((p) => p.id == id);
    final old = idx == -1 ? null : productsStore[idx];

    final colorsRaw = d['colors'];
    List<ProductColorOption> colors;
    if (colorsRaw is List && colorsRaw.isNotEmpty) {
      colors = colorsRaw
          .map((c) => ProductColorOption(
                name: (c['name'] ?? 'Signature').toString(),
                hexValue: (c['hex'] ?? 0xFF9E111E) as int,
              ))
          .toList();
    } else {
      colors = List<String>.from(d['colorNames'] ?? ['Signature'])
          .map((c) => ProductColorOption(name: c, hexValue: 0xFF9E111E))
          .toList();
    }

    final loaded = Product(
      id: id,
      name: d['name'] ?? '',
      category: d['category'] ?? 'Unstitched',
      pricePkr: _num(d['pricePkr']),
      fabric: d['fabric'] ?? 'Pure Silk',
      embroidery: d['embroidery'] ?? '',
      description: d['description'] ?? '',
      imageUrls: List<String>.from(d['imageUrls'] ?? const []),
      sizes: List<String>.from(
        d['sizes'] ?? const ['Unstitched', 'Custom Stitching'],
      ),
      colors: colors,
      stock: (d['stock'] is num) ? (d['stock'] as num).toInt() : 10,
      isFeatured: d['isFeatured'] == true,
      status: _enum(ProductStatus.values, d['status'], ProductStatus.published),
      availability: _enum(
        ProductAvailability.values,
        d['availability'],
        ProductAvailability.inStock,
      ),
      soldCount: (d['soldCount'] is num) ? (d['soldCount'] as num).toInt() : 0,
      createdAt: _date(d['createdAt'], old?.createdAt ?? now),
      updatedAt: _date(d['updatedAt'], old?.updatedAt ?? now),
    );

    if (idx != -1) {
      productsStore[idx] = loaded;
    } else {
      productsStore.insert(0, loaded);
    }
  }

  Map<String, dynamic> _productMap(Product p) => {
        'name': p.name,
        'category': p.category,
        'pricePkr': p.pricePkr,
        'fabric': p.fabric,
        'embroidery': p.embroidery,
        'description': p.description,
        'imageUrls': p.imageUrls,
        'sizes': p.sizes,
        'colorNames': p.colors.map((c) => c.name).toList(),
        'colors':
            p.colors.map((c) => {'name': c.name, 'hex': c.hexValue}).toList(),
        'stock': p.stock,
        'isFeatured': p.isFeatured,
        'status': p.status.name,
        'availability': p.availability.name,
        'soldCount': p.soldCount,
        'createdAt': Timestamp.fromDate(p.createdAt),
        'updatedAt': Timestamp.fromDate(p.updatedAt),
      };

  Future<void> _pushProduct(String id) async {
    final idx = productsStore.indexWhere((p) => p.id == id);
    if (idx == -1) return;
    await _write(_db.collection('products').doc(id).set(
          _productMap(productsStore[idx]),
          SetOptions(merge: true),
        ));
  }

  @override
  Future<void> saveProduct(Product product, {bool isNew = false}) async {
    await super.saveProduct(product, isNew: isNew);
    await _pushProduct(product.id);
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await super.deleteProduct(productId);
    await _write(_db.collection('products').doc(productId).delete());
  }

  @override
  Future<void> adjustProductStock(String productId, int delta) async {
    await super.adjustProductStock(productId, delta);
    await _pushProduct(productId);
  }

  @override
  Future<void> toggleProductStatus(String productId) async {
    await super.toggleProductStatus(productId);
    await _pushProduct(productId);
  }

  // --------------------------------------------------------------- ORDERS

  void _applyOrder(String id, Map<String, dynamic> d) {
    final now = DateTime.now();
    final idx = ordersStore.indexWhere((o) => o.id == id);
    final old = idx == -1 ? null : ordersStore[idx];

    final statusIdx = ((d['statusIndex'] ?? 0) as num)
        .toInt()
        .clamp(0, OrderStatus.values.length - 1);

    final items = <OrderItem>[];
    final rawItems = d['items'];
    if (rawItems is List) {
      for (final m in rawItems) {
        items.add(OrderItem(
          productId: (m['productId'] ?? '').toString(),
          productName: (m['productName'] ?? '').toString(),
          imageUrl: (m['imageUrl'] ?? '').toString(),
          size: (m['selectionAndMeasurements'] ?? m['size'] ?? '').toString(),
          colorName: (m['color'] ?? '').toString(),
          quantity: (m['qty'] is num) ? (m['qty'] as num).toInt() : 1,
          unitPricePkr: _num(m['price']),
        ));
      }
    }

    final timeline = <OrderTimelineEvent>[];
    final rawTl = d['timeline'];
    if (rawTl is List) {
      for (final t in rawTl) {
        timeline.add(OrderTimelineEvent(
          title: (t['title'] ?? '').toString(),
          subtitle: (t['subtitle'] ?? '').toString(),
          timestamp: _date(t['ts'], now),
        ));
      }
    }
    final created = _date(d['createdAt'], old?.createdAt ?? now);
    if (timeline.isEmpty) {
      timeline.add(OrderTimelineEvent(
        title: 'Order Placed',
        subtitle: 'Cash on Delivery order received by Atelier.',
        timestamp: created,
      ));
    }

    final email = (d['customerEmail'] ?? '').toString();
    final tailorId = d['assignedTailorId'];
    final tailorName = d['assignedTailorName'];

    final loaded = AuraOrder(
      id: id,
      orderNumber: (d['orderNumber'] ?? id.toUpperCase()).toString(),
      customerId: (d['customerId'] ?? (email.isEmpty ? 'guest' : email))
          .toString(),
      customerName: (d['customerName'] ?? 'Guest Customer').toString(),
      customerPhone: (d['customerPhone'] ?? '').toString(),
      customerEmail: email,
      deliveryAddress: (d['deliveryAddress'] ?? '').toString(),
      city: (d['city'] ?? 'Islamabad').toString(),
      postalCode: (d['postalCode'] ?? '44000').toString(),
      deliveryMethod: _enum(
        DeliveryMethod.values,
        d['deliveryMethod'],
        DeliveryMethod.standard,
      ),
      deliveryFee: _num(d['deliveryFee']),
      items: items,
      totalPkr: _num(d['totalPkr']),
      status: OrderStatus.values[statusIdx],
      assignedTailorId: (tailorId is String && tailorId.isNotEmpty)
          ? tailorId
          : null,
      assignedTailorName: (tailorName is String && tailorName.isNotEmpty)
          ? tailorName
          : null,
      tailorNotes: (d['tailorNotes'] ?? '').toString(),
      timeline: timeline,
      createdAt: created,
      updatedAt: _date(d['updatedAt'], old?.updatedAt ?? now),
    );

    if (idx != -1) {
      ordersStore[idx] = loaded;
    } else {
      ordersStore.insert(0, loaded);
    }
  }

  Map<String, dynamic> _orderMap(AuraOrder o) => {
        'orderId': o.id,
        'orderNumber': o.orderNumber,
        'customerId': o.customerId,
        'customerName': o.customerName,
        'customerPhone': o.customerPhone,
        'customerEmail': o.customerEmail,
        'deliveryAddress': o.deliveryAddress,
        'city': o.city,
        'postalCode': o.postalCode,
        'deliveryMethod': o.deliveryMethod.name,
        'deliveryFee': o.deliveryFee,
        'totalPkr': o.totalPkr,
        'status': o.status.name,
        'statusIndex': o.status.index,
        'items': o.items
            .map((i) => {
                  'productId': i.productId,
                  'productName': i.productName,
                  'imageUrl': i.imageUrl,
                  'selectionAndMeasurements': i.size,
                  'color': i.colorName,
                  'qty': i.quantity,
                  'price': i.unitPricePkr,
                })
            .toList(),
        'timeline': o.timeline
            .map((t) => {
                  'title': t.title,
                  'subtitle': t.subtitle,
                  'ts': t.timestamp.millisecondsSinceEpoch,
                })
            .toList(),
        'assignedTailorId': o.assignedTailorId ?? '',
        'assignedTailorName': o.assignedTailorName ?? '',
        'tailorNotes': o.tailorNotes,
        'createdAt': Timestamp.fromDate(o.createdAt),
        'updatedAt': Timestamp.fromDate(o.updatedAt),
      };

  Future<void> _pushOrder(String id) async {
    final idx = ordersStore.indexWhere((o) => o.id == id);
    if (idx == -1) return;
    await _write(_db.collection('orders').doc(id).set(
          _orderMap(ordersStore[idx]),
          SetOptions(merge: true),
        ));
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

    await _pushOrder(order.id);
    // Stock / sold count changed locally - persist it too.
    for (final i in items) {
      await _pushProduct(i.product.id);
    }
    return order;
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await super.updateOrderStatus(orderId, status);
    await _pushOrder(orderId);
  }

  @override
  Future<void> assignTailorToOrder({
    required String orderId,
    required String tailorId,
    required String tailorName,
  }) async {
    await super.assignTailorToOrder(
      orderId: orderId,
      tailorId: tailorId,
      tailorName: tailorName,
    );
    await _pushOrder(orderId);
  }

  @override
  Future<void> updateOrderTailorProgress({
    required String orderId,
    required OrderStatus status,
    required String workNotes,
  }) async {
    await super.updateOrderTailorProgress(
      orderId: orderId,
      status: status,
      workNotes: workNotes,
    );
    await _pushOrder(orderId);
  }

  // ------------------------------------------------------ CUSTOM REQUESTS

  void _applyRequest(String id, Map<String, dynamic> d) {
    final now = DateTime.now();
    final idx = requestsStore.indexWhere((r) => r.id == id);
    final old = idx == -1 ? null : requestsStore[idx];
    final m = (d['measurements'] is Map)
        ? Map<String, dynamic>.from(d['measurements'] as Map)
        : <String, dynamic>{};

    final tailorId = d['assignedTailorId'];
    final tailorName = d['assignedTailorName'];

    final loaded = CustomRequest(
      id: id,
      requestCode: (d['requestCode'] ?? '#BS-${id.hashCode.abs() % 1000}')
          .toString(),
      customerId: (d['customerId'] ?? '').toString(),
      customerName: (d['customerName'] ?? 'Guest Customer').toString(),
      customerPhone: (d['customerPhone'] ?? '').toString(),
      outfitType: (d['outfitType'] ?? '').toString(),
      fabric: (d['fabric'] ?? '').toString(),
      neckline: (d['neckline'] ?? '').toString(),
      sleeveStyle: (d['sleeveStyle'] ?? '').toString(),
      embroidery: (d['embroidery'] ?? '').toString(),
      colorName: (d['colorName'] ?? '').toString(),
      colorHex: (d['colorHex'] is num) ? (d['colorHex'] as num).toInt() : 0xFF633C40,
      measurements: BodyMeasurements(
        bust: _num(m['bust']),
        waist: _num(m['waist']),
        hips: _num(m['hips']),
        shoulder: _num(m['shoulder']),
        sleeveLength: _num(m['sleeveLength']),
        shirtLength: _num(m['shirtLength']),
        trouserLength: _num(m['trouserLength']),
      ),
      referenceImageUrl: (d['referenceImageUrl'] ?? '').toString(),
      instructions: (d['instructions'] ?? '').toString(),
      stage: _enum(StitchingStage.values, d['stage'], StitchingStage.newRequest),
      assignedTailorId: (tailorId is String && tailorId.isNotEmpty)
          ? tailorId
          : null,
      assignedTailorName: (tailorName is String && tailorName.isNotEmpty)
          ? tailorName
          : null,
      tailorNotes: (d['tailorNotes'] ?? '').toString(),
      dueDate: _date(d['dueDate'], now.add(const Duration(days: 7))),
      createdAt: _date(d['createdAt'], old?.createdAt ?? now),
      updatedAt: _date(d['updatedAt'], old?.updatedAt ?? now),
    );

    if (idx != -1) {
      requestsStore[idx] = loaded;
    } else {
      requestsStore.insert(0, loaded);
    }
  }

  Map<String, dynamic> _requestMap(CustomRequest r) {
    final due = r.dueDate as DateTime?;
    final ref = r.referenceImageUrl as String?;
    return {
      'id': r.id,
      'requestCode': r.requestCode,
      'customerId': r.customerId,
      'customerName': r.customerName,
      'customerPhone': r.customerPhone,
      'outfitType': r.outfitType,
      'fabric': r.fabric,
      'neckline': r.neckline,
      'sleeveStyle': r.sleeveStyle,
      'embroidery': r.embroidery,
      'colorName': r.colorName,
      'colorHex': r.colorHex,
      'measurements': {
        'bust': r.measurements.bust,
        'waist': r.measurements.waist,
        'hips': r.measurements.hips,
        'shoulder': r.measurements.shoulder,
        'sleeveLength': r.measurements.sleeveLength,
        'shirtLength': r.measurements.shirtLength,
        'trouserLength': r.measurements.trouserLength,
      },
      'referenceImageUrl': ref ?? '',
      'instructions': r.instructions,
      'stage': r.stage.name,
      'assignedTailorId': r.assignedTailorId ?? '',
      'assignedTailorName': r.assignedTailorName ?? '',
      'tailorNotes': r.tailorNotes,
      if (due != null) 'dueDate': Timestamp.fromDate(due),
      'createdAt': Timestamp.fromDate(r.createdAt),
      'updatedAt': Timestamp.fromDate(r.updatedAt),
    };
  }

  Future<void> _pushRequest(String id) async {
    final idx = requestsStore.indexWhere((r) => r.id == id);
    if (idx == -1) return;
    await _write(_db.collection('custom_stitching_requests').doc(id).set(
          _requestMap(requestsStore[idx]),
          SetOptions(merge: true),
        ));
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
    await _pushRequest(req.id);
    return req;
  }

  @override
  Future<void> assignTailorToCustomRequest({
    required String requestId,
    required String tailorId,
    required String tailorName,
  }) async {
    await super.assignTailorToCustomRequest(
      requestId: requestId,
      tailorId: tailorId,
      tailorName: tailorName,
    );
    await _pushRequest(requestId);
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
    await _pushRequest(requestId);
  }

  // ----------------------------------------------------------------- USERS

  @override
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? uid,
  }) async {
    final key = email.trim().toLowerCase();
    try {
      final existing = await _db
          .collection('users')
          .doc(key)
          .get()
          .timeout(const Duration(seconds: 6));
      if (existing.exists) {
        throw Exception('An account with this email already exists.');
      }
    } on TimeoutException {
      // offline - continue
    } on FirebaseException {
      // rules / network - continue
    }

    final user = await super.signUpCustomer(
      name: name,
      email: email,
      phone: phone,
      password: password,
      uid: uid,
    );
    await _write(_db.collection('users').doc(key).set({
      'uid': user.uid,
      'name': name,
      'email': key,
      'phone': phone,
      'password': password,
      'role': 'customer',
      'createdAt': FieldValue.serverTimestamp(),
    }));
    return user;
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      return await super.signIn(email: email, password: password);
    } catch (e) {
      try {
        final snap = await _db
            .collection('users')
            .doc(email.trim().toLowerCase())
            .get()
            .timeout(const Duration(seconds: 8));
        if (snap.exists && snap.data()?['password'] == password) {
          final d = snap.data()!;
          // Re-create the session with the SAME uid so old orders/requests
          // still belong to this customer.
          return await super.signUpCustomer(
            name: d['name'] ?? 'Customer',
            email: email,
            phone: d['phone'] ?? '',
            password: password,
            uid: d['uid'] as String?,
          );
        }
      } catch (_) {}
      rethrow;
    }
  }
}