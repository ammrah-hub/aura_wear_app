import '../models/app_user.dart';
import '../models/bag_item.dart';
import '../models/custom_request.dart';
import '../models/order.dart';
import '../models/product.dart';

/// Backend-agnostic repository contract implemented by the Stage-2 local store
/// and replaced by Cloud Firestore + Firebase Auth in Stage 3.
abstract class AuraRepository {
  AppUser? get currentUser;
  List<Product> get products;
  List<CategoryModel> get categories;
  List<AuraOrder> get orders;
  List<CustomRequest> get customRequests;
  List<TailorAssignment> get tailorAssignments;
  List<NotificationItem> get notifications;
  List<AppUser> get users;

  Future<AppUser> signIn({required String email, required String password});

  /// Always registers a customer role (`UserRole.customer`).
  Future<AppUser> signUpCustomer({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  Future<void> sendPasswordReset(String email);
  Future<void> signOut();

  Future<void> updateProfile({
    required String name,
    required String phone,
    bool? notificationsEnabled,
  });

  Future<void> updateMeasurements(BodyMeasurements measurements);
  Future<void> addSavedAddress(SavedAddress address);
  Future<void> removeSavedAddress(String addressId);
  Future<void> toggleWishlist(String productId);

  Future<void> saveProduct(Product product, {bool isNew = false});
  Future<void> deleteProduct(String productId);
  Future<void> adjustProductStock(String productId, int delta);
  Future<void> toggleProductStatus(String productId);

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
  });

  Future<void> updateOrderStatus(String orderId, OrderStatus status);
  Future<void> assignTailorToOrder({
    required String orderId,
    required String tailorId,
    required String tailorName,
  });
  Future<void> updateOrderTailorProgress({
    required String orderId,
    required OrderStatus status,
    required String workNotes,
  });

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
  });

  Future<void> assignTailorToCustomRequest({
    required String requestId,
    required String tailorId,
    required String tailorName,
  });

  Future<void> updateCustomRequestStage({
    required String requestId,
    required StitchingStage stage,
    String? tailorNotes,
  });

  Future<void> updateUserRole(String uid, UserRole newRole);
  Future<void> markNotificationRead(String notificationId);
}
