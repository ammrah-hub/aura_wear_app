import 'package:aura_wear/data/models/app_user.dart';
import 'package:aura_wear/data/models/custom_request.dart';
import 'package:aura_wear/data/models/order.dart';
import 'package:aura_wear/data/models/product.dart';
import 'package:aura_wear/data/repositories/local_stage2_repository.dart';
import 'package:aura_wear/main.dart';
import 'package:aura_wear/view_models/aura_app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AuraAppState Role Separation & End-to-End Flows', () {
    test('Sign up always creates customer role and isolates Admin/Tailor', () async {
      final repo = LocalStage2Repository();
      final state = AuraAppState(repository: repo);

      final ok = await state.signUpCustomer(
        name: 'Hira Mansoor',
        email: 'hira@example.com',
        phone: '+92 300 1234567',
        password: 'password123',
      );

      expect(ok, isTrue);
      expect(state.currentRole, UserRole.customer);
      expect(state.currentUser?.email, 'hira@example.com');
    });

    test('Admin product creation appears in Customer Shop and COD order decrements stock', () async {
      final repo = LocalStage2Repository();
      final state = AuraAppState(repository: repo);

      // Admin adds product
      await state.signIn('admin@aurawear.pk', 'admin1234');
      expect(state.currentRole, UserRole.admin);

      final now = DateTime.now();
      final newProd = Product(
        id: 'prod_test_silk',
        name: 'Gulnaar Silk Gown',
        description: 'Hand-embellished raw silk evening gown.',
        pricePkr: 95000,
        category: 'Luxury Formal',
        fabric: 'Pure Raw Silk',
        embroidery: 'Zardozi',
        sizes: const ['M', 'L'],
        colors: const [ProductColorOption(name: 'Deep Burgundy', hexValue: 0xFF633C40)],
        stock: 4,
        imageUrls: const [],
        createdAt: now,
        updatedAt: now,
      );
      await state.saveProduct(newProd, isNew: true);
      await state.signOut();

      // Customer sees new product and places COD order
      await state.signIn('zainab@atelier.pk', 'aura1234');
      expect(state.currentRole, UserRole.customer);
      expect(state.customerProducts.any((p) => p.id == 'prod_test_silk'), isTrue);

      state.addToBag(newProd, size: 'M', quantity: 1);
      final order = await state.placeOrder(
        customerName: 'Zainab Tariq',
        customerPhone: '+92 300 4128910',
        customerEmail: 'zainab@atelier.pk',
        deliveryAddress: 'House 14-B, Gulberg III',
        city: 'Lahore',
        postalCode: '54660',
        deliveryMethod: DeliveryMethod.standard,
      );
      expect(order.status, OrderStatus.newOrder);
      expect(
        state.allProducts.firstWhere((p) => p.id == 'prod_test_silk').stock,
        3,
      );
      await state.signOut();

      // Admin assigns tailor to new order
      await state.signIn('admin@aurawear.pk', 'admin1234');
      await state.assignTailorToOrder(
        orderId: order.id,
        tailorId: 'tailor_imran',
        tailorName: 'Ustad Imran',
      );
      await state.signOut();

      // Tailor sees assigned order and updates progress
      await state.signIn('imran@aurawear.pk', 'tailor1234');
      expect(state.currentRole, UserRole.tailor);
      expect(state.tailorAssignedOrders.any((o) => o.id == order.id), isTrue);

      await state.updateOrderTailorProgress(
        orderId: order.id,
        status: OrderStatus.ready,
        workNotes: 'Zardozi hem and lining finished.',
      );
      await state.signOut();

      // Customer sees updated status and notes
      await state.signIn('zainab@atelier.pk', 'aura1234');
      final updatedOrder =
          state.customerOrders.firstWhere((o) => o.id == order.id);
      expect(updatedOrder.status, OrderStatus.ready);
      expect(updatedOrder.tailorNotes, 'Zardozi hem and lining finished.');
    });

    test('Custom stitching request flows from Customer -> Admin -> Tailor', () async {
      final repo = LocalStage2Repository();
      final state = AuraAppState(repository: repo);

      await state.signIn('zainab@atelier.pk', 'aura1234');
      final req = await state.submitCustomRequest(
        outfitType: '3-Piece Suit',
        fabric: 'Pure Raw Silk',
        neckline: 'Sweetheart',
        sleeveStyle: 'Bell Flared',
        embroidery: 'Zardozi Gold',
        colorName: 'Deep Burgundy',
        colorHex: 0xFF633C40,
        measurements: const BodyMeasurements(),
        referenceImageUrl: '',
        instructions: 'Antique kiran edging.',
      );
      await state.signOut();

      await state.signIn('admin@aurawear.pk', 'admin1234');
      await state.assignTailorToCustomRequest(
        requestId: req.id,
        tailorId: 'tailor_farhan',
        tailorName: 'Master Farhan',
      );
      await state.signOut();

      await state.signIn('farhan@aurawear.pk', 'tailor1234');
      expect(state.tailorAssignedRequests.any((r) => r.id == req.id), isTrue);
      await state.updateCustomRequestStage(
        requestId: req.id,
        stage: StitchingStage.completed,
        tailorNotes: 'Ready for client trial.',
      );
      expect(
        state.tailorAssignedRequests
            .firstWhere((r) => r.id == req.id)
            .stage,
        StitchingStage.completed,
      );
    });
  });

  group('Widget Tests — Role-Based Navigation & Isolation', () {
    testWidgets('Unauthenticated user sees Sign In screen without Admin/Tailor controls', (tester) async {
      await tester.pumpWidget(AuraWearApp(repository: LocalStage2Repository()));
      await tester.pumpAndSettle();

      expect(find.text('AURA WEAR'), findsOneWidget);
      expect(find.text('SIGN IN'), findsOneWidget);
      expect(find.text('Create Account'), findsOneWidget);
      expect(find.text('Admin demo'), findsNothing);
      expect(find.text('Tailor demo'), findsNothing);
    });

    testWidgets('Customer login lands on CustomerShell and never exposes Admin Dashboard', (tester) async {
      await tester.pumpWidget(AuraWearApp(repository: LocalStage2Repository()));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'zainab@atelier.pk',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'aura1234',
      );
      await tester.tap(find.text('SIGN IN'));
      await tester.pumpAndSettle();

      expect(find.text('EXPLORE COLLECTION'), findsOneWidget);
      expect(find.text('Atelier Admin'), findsNothing);
      expect(find.text('Tailor Atelier'), findsNothing);
    });
  });
}
