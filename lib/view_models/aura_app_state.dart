import 'package:flutter/foundation.dart';
import '../data/models/app_user.dart';
import '../data/models/bag_item.dart';
import '../data/models/custom_request.dart';
import '../data/models/order.dart';
import '../data/models/product.dart';
import '../data/repositories/aura_repository.dart';
import '../data/repositories/firebase_stage3_repository.dart';

/// Central reactive state controller coordinating Session, Customer, Admin,
/// and Tailor workflows via [AuraRepository].
class AuraAppState extends ChangeNotifier {
  AuraAppState({required AuraRepository repository}) : _repo = repository {
    if (_repo is FirebaseStage3Repository) {
      (_repo as FirebaseStage3Repository).onDataChanged = notifyListeners;
    }
  }

  final AuraRepository _repo;

  bool _isBusy = false;
  String? _errorMessage;
  bool _isGuest = false;

  // Customer Shopping Bag state
  final List<BagItem> _bag = [];
  String _appliedPromoCode = '';
  double _discountRate = 0.0;

  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;
  AppUser? get currentUser => _repo.currentUser;
  bool get isGuest => _isGuest;
  bool get isAuthenticated => _repo.currentUser != null || _isGuest;
  UserRole? get currentRole =>
      _repo.currentUser?.role ?? (_isGuest ? UserRole.customer : null);

  // Catalog & Categories
  List<Product> get allProducts => _repo.products;
  List<Product> get customerProducts =>
      _repo.products.where((p) => p.isVisibleToCustomers).toList();
  List<Product> get featuredProducts =>
      customerProducts.where((p) => p.isFeatured).toList();
  List<Product> get lowStockProducts =>
      _repo.products.where((p) => p.stock <= 3).toList();
  List<CategoryModel> get categories => _repo.categories;

  // Bag
  List<BagItem> get bagItems => List.unmodifiable(_bag);
  int get bagItemCount => _bag.fold(0, (s, item) => s + item.quantity);
  double get bagSubtotal => _bag.fold(0, (s, item) => s + item.lineTotal);
  String get appliedPromoCode => _appliedPromoCode;
  double get bagDiscountAmount => bagSubtotal * _discountRate;

  // Orders & Custom Requests
  List<AuraOrder> get allOrders => _repo.orders;
    List<AuraOrder> get customerOrders {
    final user = currentUser;
    if (user == null) return const [];
    final email = user.email.toLowerCase();
    return _repo.orders
        .where((o) =>
            o.customerId == user.uid ||
            o.customerEmail.toLowerCase() == email)
        .toList();
  }


  List<CustomRequest> get allCustomRequests => _repo.customRequests;
  List<CustomRequest> get customerCustomRequests {
    final uid = currentUser?.uid;
    if (uid == null) return const [];
    return _repo.customRequests.where((r) => r.customerId == uid).toList();
  }

  // Tailor scoped items (Tailor only sees work assigned to them)
  List<CustomRequest> get tailorAssignedRequests {
    final uid = currentUser?.uid;
    if (uid == null) return const [];
    return _repo.customRequests
        .where((r) => r.assignedTailorId == uid)
        .toList();
  }

  List<AuraOrder> get tailorAssignedOrders {
    final uid = currentUser?.uid;
    if (uid == null) return const [];
    return _repo.orders.where((o) => o.assignedTailorId == uid).toList();
  }

  // Users & Tailors (Admin only)
  List<AppUser> get allUsers => _repo.users;
  List<AppUser> get tailors =>
      _repo.users.where((u) => u.role == UserRole.tailor).toList();

  // Notifications for current user
  List<NotificationItem> get userNotifications {
    final uid = currentUser?.uid;
    if (uid == null) return const [];
    return _repo.notifications.where((n) => n.recipientUid == uid).toList();
  }

  // Admin Metrics
  double get totalRevenuePkr => _repo.orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0, (s, o) => s + o.totalPkr);

  int get pendingOrdersCount => _repo.orders
      .where((o) =>
          o.status == OrderStatus.newOrder ||
          o.status == OrderStatus.pending)
      .length;

  int get completedOrdersCount =>
      _repo.orders.where((o) => o.status == OrderStatus.delivered).length;

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void continueAsGuest() {
    _isGuest = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repo.signIn(email: email, password: password);
      _isGuest = false;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<bool> signUpCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await _repo.signUpCustomer(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      _isGuest = false;
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordReset(String email) =>
      _repo.sendPasswordReset(email);

  Future<void> signOut() async {
    await _repo.signOut();
    _isGuest = false;
    _bag.clear();
    _appliedPromoCode = '';
    _discountRate = 0;
    notifyListeners();
  }

  // Bag actions
  void addToBag(
    Product product, {
    String? size,
    String? colorName,
    int? colorHex,
    int quantity = 1,
  }) {
    if (product.stock <= 0) return;
    final resolvedSize =
        size ?? (product.sizes.isNotEmpty ? product.sizes.first : 'M');
    final resolvedColor = colorName ??
        (product.colors.isNotEmpty ? product.colors.first.name : 'Signature');
    final resolvedHex = colorHex ??
        (product.colors.isNotEmpty ? product.colors.first.hexValue : 0xFF633C40);

    final key = '${product.id}_${resolvedSize}_$resolvedColor';
    final idx = _bag.indexWhere((b) => b.key == key);
    if (idx != -1) {
      final nextQty =
          (_bag[idx].quantity + quantity).clamp(1, product.stock);
      _bag[idx] = _bag[idx].copyWith(quantity: nextQty);
    } else {
      _bag.add(
        BagItem(
          product: product,
          size: resolvedSize,
          colorName: resolvedColor,
          colorHex: resolvedHex,
          quantity: quantity.clamp(1, product.stock),
        ),
      );
    }
    notifyListeners();
  }

  void updateBagQuantity(String key, int delta) {
    final idx = _bag.indexWhere((b) => b.key == key);
    if (idx == -1) return;
    final item = _bag[idx];
    final nextQty = item.quantity + delta;
    if (nextQty <= 0) {
      _bag.removeAt(idx);
    } else {
      _bag[idx] = item.copyWith(quantity: nextQty.clamp(1, item.product.stock));
    }
    notifyListeners();
  }

  void removeFromBag(String key) {
    _bag.removeWhere((b) => b.key == key);
    notifyListeners();
  }

  bool applyPromoCode(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized == 'AURA10' || normalized == 'ATELIER10') {
      _appliedPromoCode = normalized;
      _discountRate = 0.10;
      notifyListeners();
      return true;
    }
    return false;
  }

  void removePromoCode() {
    _appliedPromoCode = '';
    _discountRate = 0.0;
    notifyListeners();
  }

  // Wishlist & Profile
  bool isWishlisted(String productId) =>
      currentUser?.wishlistProductIds.contains(productId) ?? false;

  Future<void> toggleWishlist(String productId) async {
    await _repo.toggleWishlist(productId);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String name,
    required String phone,
    bool? notificationsEnabled,
  }) async {
    await _repo.updateProfile(
      name: name,
      phone: phone,
      notificationsEnabled: notificationsEnabled,
    );
    notifyListeners();
  }

  Future<void> updateMeasurements(BodyMeasurements measurements) async {
    await _repo.updateMeasurements(measurements);
    notifyListeners();
  }

  Future<void> addSavedAddress(SavedAddress address) async {
    await _repo.addSavedAddress(address);
    notifyListeners();
  }

  Future<void> removeSavedAddress(String addressId) async {
    await _repo.removeSavedAddress(addressId);
    notifyListeners();
  }

  // Checkout
  Future<AuraOrder> placeOrder({
    required String customerName,
    required String customerPhone,
    required String customerEmail,
    required String deliveryAddress,
    required String city,
    required String postalCode,
    required DeliveryMethod deliveryMethod,
  }) async {
    _isBusy = true;
    notifyListeners();
    try {
      final order = await _repo.placeOrder(
        items: List<BagItem>.from(_bag),
        customerName: customerName,
        customerPhone: customerPhone,
        customerEmail: customerEmail,
        deliveryAddress: deliveryAddress,
        city: city,
        postalCode: postalCode,
        deliveryMethod: deliveryMethod,
        discountAmount: bagDiscountAmount,
      );
      _bag.clear();
      _appliedPromoCode = '';
      _discountRate = 0.0;
      return order;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  // Custom Stitching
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
    _isBusy = true;
    notifyListeners();
    try {
      final req = await _repo.submitCustomRequest(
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
      return req;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  // Admin actions
  Future<void> saveProduct(Product product, {bool isNew = false}) async {
    await _repo.saveProduct(product, isNew: isNew);
    notifyListeners();
  }

  Future<void> deleteProduct(String productId) async {
    await _repo.deleteProduct(productId);
    notifyListeners();
  }

  Future<void> adjustProductStock(String productId, int delta) async {
    await _repo.adjustProductStock(productId, delta);
    notifyListeners();
  }

  Future<void> toggleProductStatus(String productId) async {
    await _repo.toggleProductStatus(productId);
    notifyListeners();
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _repo.updateOrderStatus(orderId, status);
    notifyListeners();
  }

  Future<void> assignTailorToOrder({
    required String orderId,
    required String tailorId,
    required String tailorName,
  }) async {
    await _repo.assignTailorToOrder(
      orderId: orderId,
      tailorId: tailorId,
      tailorName: tailorName,
    );
    notifyListeners();
  }

  Future<void> assignTailorToCustomRequest({
    required String requestId,
    required String tailorId,
    required String tailorName,
  }) async {
    await _repo.assignTailorToCustomRequest(
      requestId: requestId,
      tailorId: tailorId,
      tailorName: tailorName,
    );
    notifyListeners();
  }

  Future<void> updateUserRole(String uid, UserRole newRole) async {
    await _repo.updateUserRole(uid, newRole);
    notifyListeners();
  }

  // Tailor actions
  Future<void> updateCustomRequestStage({
    required String requestId,
    required StitchingStage stage,
    String? tailorNotes,
  }) async {
    await _repo.updateCustomRequestStage(
      requestId: requestId,
      stage: stage,
      tailorNotes: tailorNotes,
    );
    notifyListeners();
  }

  Future<void> updateOrderTailorProgress({
    required String orderId,
    required OrderStatus status,
    required String workNotes,
  }) async {
    await _repo.updateOrderTailorProgress(
      orderId: orderId,
      status: status,
      workNotes: workNotes,
    );
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    await _repo.markNotificationRead(id);
    notifyListeners();
  }
}