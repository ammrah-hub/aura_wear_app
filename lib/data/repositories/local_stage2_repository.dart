import '../models/app_user.dart';
import '../models/bag_item.dart';
import '../models/custom_request.dart';
import '../models/order.dart';
import '../models/product.dart';
import 'aura_repository.dart';

/// Stage-2 reactive local repository simulating multi-role persistence across
/// Customer, Admin, and Tailor workflows until Stage 3 connects Firebase.
class LocalStage2Repository implements AuraRepository {
  LocalStage2Repository() {
    _seedInitialData();
  }

  final Map<String, String> _credentials = {
    'zainab@atelier.pk': 'aura1234',
    'admin@aurawear.pk': 'admin1234',
    'imran@aurawear.pk': 'tailor1234',
    'farhan@aurawear.pk': 'tailor1234',
  };

  final List<AppUser> _users = [];
  final List<CategoryModel> _categories = [];
  final List<Product> _products = [];
  final List<AuraOrder> _orders = [];
  final List<CustomRequest> _customRequests = [];
  final List<TailorAssignment> _tailorAssignments = [];
  final List<NotificationItem> _notifications = [];

  AppUser? _currentUser;

  @override
  AppUser? get currentUser => _currentUser;
  @override
  List<Product> get products => List.unmodifiable(_products);
  @override
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  @override
  List<AuraOrder> get orders => List.unmodifiable(_orders);
  @override
  List<CustomRequest> get customRequests => List.unmodifiable(_customRequests);
  @override
  List<TailorAssignment> get tailorAssignments =>
      List.unmodifiable(_tailorAssignments);
  @override
  List<NotificationItem> get notifications => List.unmodifiable(_notifications);
  @override
  List<AppUser> get users => List.unmodifiable(_users);

  // ---- Mutable access for the Firebase subclass (sync layer) ----
  List<Product> get productsStore => _products;
  List<AuraOrder> get ordersStore => _orders;
  List<CustomRequest> get requestsStore => _customRequests;
  void resyncAssignments() => _syncAssignments();

  /// Removes the built-in sample orders/requests so only real data shows.
  void clearSampleActivity() {
    _orders.clear();
    _customRequests.clear();
    _tailorAssignments.clear();
    _notifications.clear();
  }

  void _seedInitialData() {
    final now = DateTime.now();

    _users.addAll([
      AppUser(
        uid: 'cust_zainab',
        name: 'Zainab Tariq',
        email: 'zainab@atelier.pk',
        phone: '+92 300 4128910',
        role: UserRole.customer,
        wishlistProductIds: const ['prod_burgundy', 'prod_zoya'],
        savedAddresses: const [
          SavedAddress(
            id: 'addr_1',
            label: 'Home',
            recipientName: 'Zainab Tariq',
            phone: '+92 300 4128910',
            streetAddress: 'House 14-B, Street 7, Gulberg III',
            city: 'Lahore',
            postalCode: '54660',
            isDefault: true,
          ),
        ],
        measurements: const BodyMeasurements(
          bust: 36.0,
          waist: 29.0,
          hips: 39.5,
          shoulder: 14.5,
          sleeveLength: 22.0,
          shirtLength: 42.0,
          trouserLength: 39.0,
        ),
        createdAt: now.subtract(const Duration(days: 30)),
      ),
      AppUser(
        uid: 'admin_ayesha',
        name: 'Ayesha Khan',
        email: 'admin@aurawear.pk',
        phone: '+92 321 9001122',
        role: UserRole.admin,
        createdAt: now.subtract(const Duration(days: 90)),
      ),
      AppUser(
        uid: 'tailor_imran',
        name: 'Ustad Imran',
        email: 'imran@aurawear.pk',
        phone: '+92 333 5511223',
        role: UserRole.tailor,
        createdAt: now.subtract(const Duration(days: 60)),
      ),
      AppUser(
        uid: 'tailor_farhan',
        name: 'Master Farhan',
        email: 'farhan@aurawear.pk',
        phone: '+92 334 8811990',
        role: UserRole.tailor,
        createdAt: now.subtract(const Duration(days: 45)),
      ),
    ]);

    _categories.addAll(const [
      CategoryModel(
        id: 'cat_bridal',
        name: 'Bridal',
        subtitle: 'Heirloom zardozi & bridal couture',
        sortOrder: 1,
      ),
      CategoryModel(
        id: 'cat_formal',
        name: 'Luxury Formal',
        subtitle: 'Evening pishwas & silk ensembles',
        sortOrder: 2,
      ),
      CategoryModel(
        id: 'cat_pret',
        name: 'Luxury Pret',
        subtitle: 'Refined ready-to-wear tailoring',
        sortOrder: 3,
      ),
      CategoryModel(
        id: 'cat_casual',
        name: 'Casual',
        subtitle: 'Everyday breathable chikankari',
        sortOrder: 4,
      ),
      CategoryModel(
        id: 'cat_unstitched',
        name: 'Unstitched',
        subtitle: 'Curated raw silk & organza yards',
        sortOrder: 5,
      ),
    ]);

    const palette = [
      ProductColorOption(name: 'Deep Burgundy', hexValue: 0xFF633C40),
      ProductColorOption(name: 'Warm Ivory', hexValue: 0xFFF8F4EE),
      ProductColorOption(name: 'Muted Taupe', hexValue: 0xFFA88B78),
      ProductColorOption(name: 'Espresso Charcoal', hexValue: 0xFF282522),
    ];

    _products.addAll([
      Product(
        id: 'prod_burgundy',
        name: 'Royal Burgundy Embroidered Suit',
        description:
            'Tailored in luminous deep burgundy raw silk with hand-knotted champagne zardozi motifs, paired with a sheer scalloped organza dupatta for evening soirées.',
        pricePkr: 62000,
        category: 'Luxury Formal',
        fabric: 'Pure Raw Silk',
        embroidery: 'Hand-knotted Champagne Zardozi, Dabka & Pearl Tilla',
        sizes: const ['XS', 'S', 'M', 'L', 'XL'],
        colors: palette,
        stock: 6,
        imageUrls: const [],
        isFeatured: true,
        status: ProductStatus.published,
        availability: ProductAvailability.inStock,
        soldCount: 68,
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Product(
        id: 'prod_meher',
        name: 'Meher Ivory Silk Kurta',
        description:
            'Fluid ivory raw silk kurta finished with delicate tonal resham borders and pearl-beaded cuff slits.',
        pricePkr: 48500,
        category: 'Luxury Pret',
        fabric: 'Pure Raw Silk',
        embroidery: 'Tonal Resham & Pearl Edgework',
        sizes: const ['S', 'M', 'L', 'XL'],
        colors: const [
          ProductColorOption(name: 'Warm Ivory', hexValue: 0xFFF8F4EE),
          ProductColorOption(name: 'Champagne Beige', hexValue: 0xFFE9DED2),
        ],
        stock: 3,
        imageUrls: const [],
        isFeatured: true,
        status: ProductStatus.published,
        availability: ProductAvailability.inStock,
        soldCount: 41,
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Product(
        id: 'prod_zoya',
        name: 'Zoya Bridal Lehenga',
        description:
            'Heirloom bridal silhouette crafted with 16-panel hand-worked zardozi and antique dabka over pure silk organza.',
        pricePkr: 145000,
        category: 'Bridal',
        fabric: 'Silk Organza',
        embroidery: 'Hand-Knotted Zardozi & Dabka',
        sizes: const ['XS', 'S', 'M'],
        colors: const [
          ProductColorOption(name: 'Deep Burgundy', hexValue: 0xFF633C40),
          ProductColorOption(name: 'Muted Taupe', hexValue: 0xFFA88B78),
        ],
        stock: 2,
        imageUrls: const [],
        isFeatured: true,
        status: ProductStatus.published,
        availability: ProductAvailability.madeToOrder,
        soldCount: 42,
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Product(
        id: 'prod_noor',
        name: 'Noor Organza Pishwas',
        description:
            'Voluminous ankle-length organza pishwas draped with gold-spun gota kinari and silk inner lining.',
        pricePkr: 78500,
        category: 'Luxury Formal',
        fabric: 'Silk Organza',
        embroidery: 'Antique Tilla & Gota Kinari',
        sizes: const ['S', 'M', 'L'],
        colors: const [
          ProductColorOption(name: 'Champagne Beige', hexValue: 0xFFE9DED2),
          ProductColorOption(name: 'Warm Ivory', hexValue: 0xFFF8F4EE),
        ],
        stock: 5,
        imageUrls: const [],
        isFeatured: false,
        status: ProductStatus.published,
        availability: ProductAvailability.inStock,
        soldCount: 54,
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Product(
        id: 'prod_sana',
        name: 'Sana Pearl Raw Silk',
        description:
            'Refined three-piece raw silk edit with subtle pearl-scattered neckline and tailored cigarette trousers.',
        pricePkr: 54000,
        category: 'Luxury Pret',
        fabric: 'Pure Raw Silk',
        embroidery: 'Hand-tacked Pearl Neckline',
        sizes: const ['XS', 'S', 'M', 'L'],
        colors: const [
          ProductColorOption(name: 'Muted Taupe', hexValue: 0xFFA88B78),
          ProductColorOption(name: 'Espresso Charcoal', hexValue: 0xFF282522),
        ],
        stock: 11,
        imageUrls: const [],
        isFeatured: false,
        status: ProductStatus.published,
        availability: ProductAvailability.inStock,
        soldCount: 29,
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now,
      ),
      Product(
        id: 'prod_amina',
        name: 'Amina Chikankari Edit',
        description:
            'Airy combed lawn tunic embroidered with classic ivory chikankari motifs and hand-crocheted lace trim.',
        pricePkr: 24500,
        category: 'Casual',
        fabric: 'Combed Lawn',
        embroidery: 'Shadow Chikankari & Crochet Trim',
        sizes: const ['XS', 'S', 'M', 'L', 'XL'],
        colors: const [
          ProductColorOption(name: 'Warm Ivory', hexValue: 0xFFF8F4EE),
        ],
        stock: 14,
        imageUrls: const [],
        isFeatured: false,
        status: ProductStatus.published,
        availability: ProductAvailability.inStock,
        soldCount: 37,
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now,
      ),
    ]);

    _orders.addAll([
      AuraOrder(
        id: 'ord_8841',
        orderNumber: '#AW-2026-8841',
        customerId: 'cust_zainab',
        customerName: 'Zainab Tariq',
        customerPhone: '+92 300 4128910',
        customerEmail: 'zainab@atelier.pk',
        deliveryAddress: 'House 14-B, Street 7, Gulberg III',
        city: 'Lahore',
        postalCode: '54660',
        deliveryMethod: DeliveryMethod.standard,
        deliveryFee: 1500,
        totalPkr: 112000,
        items: const [
          OrderItem(
            productId: 'prod_burgundy',
            productName: 'Royal Burgundy Embroidered Suit',
            size: 'M',
            colorName: 'Deep Burgundy',
            quantity: 1,
            unitPricePkr: 62000,
          ),
          OrderItem(
            productId: 'prod_meher',
            productName: 'Meher Ivory Silk Kurta',
            size: 'S',
            colorName: 'Warm Ivory',
            quantity: 1,
            unitPricePkr: 48500,
          ),
        ],
        status: OrderStatus.inStitching,
        assignedTailorId: 'tailor_imran',
        assignedTailorName: 'Ustad Imran',
        tailorNotes: 'Zardozi sleeve edging completed; finishing silk lining.',
        timeline: [
          OrderTimelineEvent(
            title: 'Order Placed',
            subtitle: 'Cash on Delivery confirmed in Atelier',
            timestamp: now.subtract(const Duration(days: 2, hours: 4)),
          ),
          OrderTimelineEvent(
            title: 'Order Confirmed',
            subtitle: 'Assigned to Master Couturier Ustad Imran',
            timestamp: now.subtract(const Duration(days: 2, hours: 2)),
          ),
          OrderTimelineEvent(
            title: 'In Stitching',
            subtitle: 'Artisans are completing zardozi finishing & steam press.',
            timestamp: now.subtract(const Duration(hours: 10)),
          ),
        ],
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        updatedAt: now.subtract(const Duration(hours: 10)),
      ),
      AuraOrder(
        id: 'ord_8840',
        orderNumber: '#AW-2026-8840',
        customerId: 'cust_zainab',
        customerName: 'Zainab Tariq',
        customerPhone: '+92 300 4128910',
        customerEmail: 'zainab@atelier.pk',
        deliveryAddress: 'House 14-B, Street 7, Gulberg III',
        city: 'Lahore',
        postalCode: '54660',
        deliveryMethod: DeliveryMethod.express,
        deliveryFee: 3200,
        totalPkr: 148200,
        items: const [
          OrderItem(
            productId: 'prod_zoya',
            productName: 'Zoya Bridal Lehenga',
            size: 'S',
            colorName: 'Deep Burgundy',
            quantity: 1,
            unitPricePkr: 145000,
          ),
        ],
        status: OrderStatus.pending,
        timeline: [
          OrderTimelineEvent(
            title: 'Order Placed',
            subtitle: 'Awaiting Atelier confirmation',
            timestamp: now.subtract(const Duration(hours: 5)),
          ),
        ],
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
    ]);

    _customRequests.addAll([
      CustomRequest(
        id: 'req_409',
        requestCode: '#BS-409',
        customerId: 'cust_zainab',
        customerName: 'Zainab Tariq',
        customerPhone: '+92 300 4128910',
        outfitType: '3-Piece Suit',
        fabric: 'Pure Raw Silk',
        neckline: 'Sweetheart',
        sleeveStyle: 'Bell Flared',
        embroidery: 'Zardozi Gold',
        colorName: 'Deep Burgundy',
        colorHex: 0xFF633C40,
        measurements: const BodyMeasurements(
          bust: 36.0,
          waist: 29.0,
          hips: 39.5,
          shoulder: 14.5,
          sleeveLength: 22.0,
          shirtLength: 42.0,
          trouserLength: 39.0,
        ),
        instructions:
            'Finish the organza dupatta with antique champagne kiran edging, and attach breathable pure silk lining under the shirt.',
        stage: StitchingStage.newRequest,
        assignedTailorId: 'tailor_imran',
        assignedTailorName: 'Ustad Imran',
        dueDate: now.add(const Duration(days: 5)),
        createdAt: now.subtract(const Duration(hours: 12)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
      CustomRequest(
        id: 'req_408',
        requestCode: '#BS-408',
        customerId: 'cust_zainab',
        customerName: 'Zainab Tariq',
        customerPhone: '+92 300 4128910',
        outfitType: 'Lehenga',
        fabric: 'Micro Velvet',
        neckline: 'V-Plunge',
        sleeveStyle: 'Churidar',
        embroidery: 'Dabka & Pearl',
        colorName: 'Deep Burgundy',
        colorHex: 0xFF633C40,
        measurements: const BodyMeasurements(
          bust: 34.0,
          waist: 27.0,
          hips: 38.0,
          shoulder: 14.0,
          sleeveLength: 21.5,
          shirtLength: 16.0,
          trouserLength: 43.0,
        ),
        instructions:
            'Reinforce double can-can skirt lining and add concealed side zipper.',
        stage: StitchingStage.inProgress,
        assignedTailorId: 'tailor_imran',
        assignedTailorName: 'Ustad Imran',
        tailorNotes: 'Bodice pattern cut; starting pearl hand-setting.',
        dueDate: now.add(const Duration(days: 8)),
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
    ]);

    _syncAssignments();

    _notifications.addAll([
      NotificationItem(
        id: 'notif_1',
        recipientUid: 'cust_zainab',
        title: 'Your piece is in the Atelier',
        body: 'Order #AW-2026-8841 is now in stitching with Ustad Imran.',
        type: 'order',
        targetId: 'ord_8841',
        createdAt: now.subtract(const Duration(hours: 10)),
      ),
      NotificationItem(
        id: 'notif_2',
        recipientUid: 'tailor_imran',
        title: 'New Bespoke Request Assigned',
        body: 'Zainab Tariq — #BS-409 (3-Piece Silk Suit) awaits acceptance.',
        type: 'customRequest',
        targetId: 'req_409',
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
    ]);
  }

  void _syncAssignments() {
    _tailorAssignments.clear();
    for (final o in _orders) {
      if (o.assignedTailorId != null && o.assignedTailorId!.isNotEmpty) {
        _tailorAssignments.add(
          TailorAssignment(
            id: 'assign_${o.id}',
            targetType: 'order',
            targetId: o.id,
            targetCode: o.orderNumber,
            tailorId: o.assignedTailorId!,
            tailorName: o.assignedTailorName ?? 'Master Tailor',
            customerName: o.customerName,
            summary: o.items.map((e) => e.productName).join(', '),
            stage: o.status.label,
            notes: o.tailorNotes,
            dueDate: o.createdAt.add(const Duration(days: 5)),
            updatedAt: o.updatedAt,
          ),
        );
      }
    }
    for (final r in _customRequests) {
      if (r.assignedTailorId != null && r.assignedTailorId!.isNotEmpty) {
        _tailorAssignments.add(
          TailorAssignment(
            id: 'assign_${r.id}',
            targetType: 'customRequest',
            targetId: r.id,
            targetCode: r.requestCode,
            tailorId: r.assignedTailorId!,
            tailorName: r.assignedTailorName ?? 'Master Tailor',
            customerName: r.customerName,
            summary: '${r.outfitType} • ${r.fabric}',
            stage: r.stage.label,
            notes: r.tailorNotes,
            dueDate: r.dueDate,
            updatedAt: r.updatedAt,
          ),
        );
      }
    }
  }

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalized = email.trim().toLowerCase();
    final expected = _credentials[normalized];
    if (expected == null || expected != password) {
      throw Exception('Invalid email or password.');
    }
    final user = _users.firstWhere(
      (u) => u.email.toLowerCase() == normalized,
      orElse: () => throw Exception('Account profile not found.'),
    );
    _currentUser = user;
    return user;
  }

  @override
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
    String? uid,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final normalized = email.trim().toLowerCase();
    if (_credentials.containsKey(normalized)) {
      throw Exception('An account with this email already exists.');
    }
    final user = AppUser(
      uid: uid ?? 'cust_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalized,
      phone: phone.trim(),
      role: UserRole.customer,
      createdAt: DateTime.now(),
    );
    _credentials[normalized] = password;
    _users.add(user);
    _currentUser = user;
    return user;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

  @override
  Future<void> updateProfile({
    required String name,
    required String phone,
    bool? notificationsEnabled,
  }) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(
      name: name.trim(),
      phone: phone.trim(),
      notificationsEnabled: notificationsEnabled ?? user.notificationsEnabled,
    );
    _replaceUser(updated);
    _currentUser = updated;
  }

  @override
  Future<void> updateMeasurements(BodyMeasurements measurements) async {
    final user = _currentUser;
    if (user == null) return;
    final updated = user.copyWith(measurements: measurements);
    _replaceUser(updated);
    _currentUser = updated;
  }

  @override
  Future<void> addSavedAddress(SavedAddress address) async {
    final user = _currentUser;
    if (user == null) return;
    final list = List<SavedAddress>.from(user.savedAddresses);
    if (address.isDefault) {
      for (var i = 0; i < list.length; i++) {
        list[i] = list[i].copyWith(isDefault: false);
      }
    }
    list.add(address);
    final updated = user.copyWith(savedAddresses: list);
    _replaceUser(updated);
    _currentUser = updated;
  }

  @override
  Future<void> removeSavedAddress(String addressId) async {
    final user = _currentUser;
    if (user == null) return;
    final list = user.savedAddresses.where((a) => a.id != addressId).toList();
    final updated = user.copyWith(savedAddresses: list);
    _replaceUser(updated);
    _currentUser = updated;
  }

  @override
  Future<void> toggleWishlist(String productId) async {
    final user = _currentUser;
    if (user == null) return;
    final list = List<String>.from(user.wishlistProductIds);
    if (list.contains(productId)) {
      list.remove(productId);
    } else {
      list.add(productId);
    }
    final updated = user.copyWith(wishlistProductIds: list);
    _replaceUser(updated);
    _currentUser = updated;
  }

  void _replaceUser(AppUser updated) {
    final idx = _users.indexWhere((u) => u.uid == updated.uid);
    if (idx != -1) _users[idx] = updated;
  }

  @override
  Future<void> saveProduct(Product product, {bool isNew = false}) async {
    if (isNew) {
      _products.insert(0, product);
    } else {
      final idx = _products.indexWhere((p) => p.id == product.id);
      if (idx != -1) {
        _products[idx] = product;
      } else {
        _products.insert(0, product);
      }
    }
  }

  @override
  Future<void> deleteProduct(String productId) async {
    _products.removeWhere((p) => p.id == productId);
  }

  @override
  Future<void> adjustProductStock(String productId, int delta) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final current = _products[idx];
    final nextStock = (current.stock + delta).clamp(0, 9999);
    final nextStatus = nextStock == 0
        ? ProductStatus.soldOut
        : (current.status == ProductStatus.soldOut
            ? ProductStatus.published
            : current.status);
    _products[idx] = current.copyWith(
      stock: nextStock,
      status: nextStatus,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> toggleProductStatus(String productId) async {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final current = _products[idx];
    final next = current.status == ProductStatus.published
        ? ProductStatus.draft
        : ProductStatus.published;
    _products[idx] = current.copyWith(
      status: next,
      updatedAt: DateTime.now(),
    );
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
   final user = _currentUser;

    if (items.isEmpty) throw Exception('Your shopping bag is empty.');

    for (final bagItem in items) {
      final pIdx = _products.indexWhere((p) => p.id == bagItem.product.id);
      if (pIdx == -1 || _products[pIdx].stock < bagItem.quantity) {
        throw Exception('${bagItem.product.name} does not have enough stock.');
      }
    }

    for (final bagItem in items) {
      final pIdx = _products.indexWhere((p) => p.id == bagItem.product.id);
      final p = _products[pIdx];
      final remaining = p.stock - bagItem.quantity;
      _products[pIdx] = p.copyWith(
        stock: remaining,
        soldCount: p.soldCount + bagItem.quantity,
        status: remaining == 0 ? ProductStatus.soldOut : p.status,
        updatedAt: DateTime.now(),
      );
    }

    final now = DateTime.now();
    final seq = 8842 + _orders.length;
    final subtotal = items.fold<double>(0, (s, item) => s + item.lineTotal);
    final total = (subtotal - discountAmount + deliveryMethod.feePkr)
        .clamp(0.0, double.infinity);

    final order = AuraOrder(
      id: 'ord_${now.millisecondsSinceEpoch}',
      orderNumber: '#AW-2026-$seq',
            customerId: user?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}',

      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      customerEmail: customerEmail.trim(),
      deliveryAddress: deliveryAddress.trim(),
      city: city.trim(),
      postalCode: postalCode.trim(),
      deliveryMethod: deliveryMethod,
      deliveryFee: deliveryMethod.feePkr,
      discountAmount: discountAmount,
      totalPkr: total,
      items: items
          .map(
            (i) => OrderItem(
              productId: i.product.id,
              productName: i.product.name,
              imageUrl:
                  i.product.imageUrls.isNotEmpty ? i.product.imageUrls.first : '',
              size: i.size,
              colorName: i.colorName,
              quantity: i.quantity,
              unitPricePkr: i.product.pricePkr,
            ),
          )
          .toList(),
      status: OrderStatus.newOrder,
      timeline: [
        OrderTimelineEvent(
          title: 'Order Placed',
          subtitle: 'Cash on Delivery order received by Atelier.',
          timestamp: now,
        ),
      ],
      createdAt: now,
      updatedAt: now,
    );

    _orders.insert(0, order);
    _notifications.insert(
      0,
      NotificationItem(
        id: 'notif_${now.millisecondsSinceEpoch}',
        recipientUid: 'admin_ayesha',
        title: 'New Couture Order ${order.orderNumber}',
        body: '${order.customerName} placed an order worth PKR ${order.totalPkr.toStringAsFixed(0)}.',
        type: 'order',
        targetId: order.id,
        createdAt: now,
      ),
    );
    return order;
  }

  @override
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final current = _orders[idx];
    final now = DateTime.now();
    final updatedTimeline = List<OrderTimelineEvent>.from(current.timeline)
      ..add(
        OrderTimelineEvent(
          title: status.label,
          subtitle: 'Updated by Atelier Admin',
          timestamp: now,
        ),
      );
    _orders[idx] = current.copyWith(
      status: status,
      timeline: updatedTimeline,
      updatedAt: now,
    );
    _syncAssignments();
  }

  @override
  Future<void> assignTailorToOrder({
    required String orderId,
    required String tailorId,
    required String tailorName,
  }) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final current = _orders[idx];
    final now = DateTime.now();
    final nextStatus = current.status == OrderStatus.newOrder ||
            current.status == OrderStatus.pending
        ? OrderStatus.confirmed
        : current.status;
    final updatedTimeline = List<OrderTimelineEvent>.from(current.timeline)
      ..add(
        OrderTimelineEvent(
          title: 'Assigned to $tailorName',
          subtitle: 'Scheduled for bespoke atelier review.',
          timestamp: now,
        ),
      );
    _orders[idx] = current.copyWith(
      assignedTailorId: tailorId,
      assignedTailorName: tailorName,
      status: nextStatus,
      timeline: updatedTimeline,
      updatedAt: now,
    );
    _syncAssignments();
  }

  @override
  Future<void> updateOrderTailorProgress({
    required String orderId,
    required OrderStatus status,
    required String workNotes,
  }) async {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final current = _orders[idx];
    final now = DateTime.now();
    final updatedTimeline = List<OrderTimelineEvent>.from(current.timeline)
      ..add(
        OrderTimelineEvent(
          title: status.label,
          subtitle: workNotes.trim().isNotEmpty
              ? workNotes.trim()
              : 'Updated by ${current.assignedTailorName ?? 'Tailor'}',
          timestamp: now,
        ),
      );
    _orders[idx] = current.copyWith(
      status: status,
      tailorNotes: workNotes.trim(),
      timeline: updatedTimeline,
      updatedAt: now,
    );
    _syncAssignments();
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
    final user = _currentUser;
    if (user == null) throw Exception('Please sign in to submit a request.');

    final now = DateTime.now();
    final seq = 410 + _customRequests.length;
    final req = CustomRequest(
      id: 'req_${now.millisecondsSinceEpoch}',
      requestCode: '#BS-$seq',
      customerId: user.uid,
      customerName: user.name,
      customerPhone: user.phone.isEmpty ? '+92 300 0000000' : user.phone,
      outfitType: outfitType,
      fabric: fabric,
      neckline: neckline,
      sleeveStyle: sleeveStyle,
      embroidery: embroidery,
      colorName: colorName,
      colorHex: colorHex,
      measurements: measurements,
      referenceImageUrl: referenceImageUrl,
      instructions: instructions.trim(),
      stage: StitchingStage.newRequest,
      dueDate: now.add(const Duration(days: 7)),
      createdAt: now,
      updatedAt: now,
    );
    _customRequests.insert(0, req);
    return req;
  }

  @override
  Future<void> assignTailorToCustomRequest({
    required String requestId,
    required String tailorId,
    required String tailorName,
  }) async {
    final idx = _customRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    _customRequests[idx] = _customRequests[idx].copyWith(
      assignedTailorId: tailorId,
      assignedTailorName: tailorName,
      updatedAt: DateTime.now(),
    );
    _syncAssignments();
  }

  @override
  Future<void> updateCustomRequestStage({
    required String requestId,
    required StitchingStage stage,
    String? tailorNotes,
  }) async {
    final idx = _customRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return;
    final current = _customRequests[idx];
    _customRequests[idx] = current.copyWith(
      stage: stage,
      tailorNotes: tailorNotes ?? current.tailorNotes,
      updatedAt: DateTime.now(),
    );
    _syncAssignments();
  }

  @override
  Future<void> updateUserRole(String uid, UserRole newRole) async {
    final idx = _users.indexWhere((u) => u.uid == uid);
    if (idx == -1) return;
    _users[idx] = _users[idx].copyWith(role: newRole);
  }

  @override
  Future<void> markNotificationRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
  }
}